import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:test_agent_mobile/features/notifications/data/notification_text.dart';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:test_agent_mobile/core/auth/token_store.dart';
import 'package:test_agent_mobile/core/network/api_const.dart';
import 'package:test_agent_mobile/features/notifications/data/push/local_notification_service.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/run_input_request_model.dart';

/// What happened to an answer sent from a notification.
enum InputReplyOutcome { sent, skipped, alreadyAnswered, signedOut, failed }

/// "Nomad needs your input" notifications that can be answered right from
/// the notification, like replying to a chat message: Reply opens a text
/// box in the notification, Skip lets the agent carry on without a value.
///
/// Answers may be sent while the app is closed (a background isolate the
/// notification plugin starts), so this talks to the API directly with the
/// saved token instead of going through the app's providers.
class RunInputNotification {
  static const type = 'run_input';
  static const replyAction = 'reply';
  static const skipAction = 'skip';
  static const openAction = 'open';

  /// iOS: the actions live on a category registered at startup.
  static const iosCategory = 'run_input';

  /// Built when the plugin is initialized, which happens before the app's
  /// translations load: these labels fall back to English.
  static final darwinCategories = [
    DarwinNotificationCategory(
      iosCategory,
      actions: [
        DarwinNotificationAction.text(
          replyAction,
          trOrEnglish(LocaleKeys.notifications_runInput_reply, 'Reply'),
          buttonTitle: trOrEnglish(
            LocaleKeys.notifications_runInput_send,
            'Send',
          ),
          placeholder: trOrEnglish(
            LocaleKeys.notifications_runInput_answerHint,
            'Your answer',
          ),
        ),
        DarwinNotificationAction.plain(
          skipAction,
          trOrEnglish(LocaleKeys.notifications_runInput_skip, 'Skip'),
        ),
      ],
    ),
  ];

  /// Set by the app: true when the user is already looking at that run (the
  /// answer card is on screen, so no notification is needed).
  static bool Function(String runId)? isShowingRun;

  static bool isFor(RemoteMessage message) => message.data['type'] == type;

  static bool isAnswer(NotificationResponse response) =>
      response.actionId == replyAction || response.actionId == skipAction;

  /// The tray id for a run's question (one per run: a newer question
  /// replaces the older one).
  static int trayIdForRun(String runId) =>
      LocalNotificationService.trayIdFor('$type:$runId');

  static RunInputRequestModel _requestFrom(Map<String, dynamic> data) =>
      RunInputRequestModel.fromJson({
        for (final key in ['prompt', 'input_type', 'target', 'description'])
          if (data[key] is String && (data[key] as String).isNotEmpty)
            key: data[key],
      });

  /// Shows the question with Reply / Skip. Secrets (passwords, PINs) get
  /// "Answer in app" instead: a notification's reply box shows what's typed
  /// and may keep it in the notification history.
  static Future<void> show(
    RemoteMessage message, {
    String? note,
    bool silent = false,
  }) async {
    final runId = message.data['run_id'];
    if (runId is! String || runId.isEmpty) return;
    if (isShowingRun?.call(runId) ?? false) return;

    final request = _requestFrom(message.data);
    final secret = request.isSecret;
    final title =
        message.notification?.title ??
        message.data['title'] as String? ??
        trOrEnglish(
          LocaleKeys.notifications_runInput_title,
          'Nomad needs your input',
        );
    final body = note ?? message.notification?.body ?? request.prompt;
    const channel = LocalNotificationService.runsChannel;

    final android = AndroidNotificationDetails(
      channel.id,
      channel.name,
      channelDescription: channel.description,
      importance: Importance.max,
      priority: Priority.high,
      icon: LocalNotificationService.statusBarIcon,
      sound: channel.sound,
      silent: silent,
      category: AndroidNotificationCategory.message,
      styleInformation: BigTextStyleInformation(body),
      actions: secret
          ? [
              AndroidNotificationAction(
                openAction,
                trOrEnglish(
                  LocaleKeys.notifications_runInput_answerInApp,
                  'Answer in app',
                ),
                showsUserInterface: true,
              ),
            ]
          : [
              AndroidNotificationAction(
                replyAction,
                trOrEnglish(LocaleKeys.notifications_runInput_reply, 'Reply'),
                inputs: [
                  AndroidNotificationActionInput(
                    label: request.isEmail
                        ? trOrEnglish(
                            LocaleKeys.notifications_runInput_emailHint,
                            'Email address',
                          )
                        : trOrEnglish(
                            LocaleKeys.notifications_runInput_answerHint,
                            'Your answer',
                          ),
                  ),
                ],
                // Keep it until we've updated it with the outcome; Android
                // shows a spinner on it meanwhile.
                cancelNotification: false,
              ),
              AndroidNotificationAction(
                skipAction,
                trOrEnglish(LocaleKeys.notifications_runInput_skip, 'Skip'),
                cancelNotification: false,
              ),
            ],
    );
    final ios = DarwinNotificationDetails(
      categoryIdentifier: secret ? null : iosCategory,
      presentSound: !silent,
    );

    await LocalNotificationService.flutterLocalNotificationsPlugin.show(
      id: trayIdForRun(runId),
      title: title,
      body: body,
      notificationDetails: NotificationDetails(android: android, iOS: ios),
      payload: LocalNotificationService.encodePayload(message),
    );
  }

  /// Removes the run's question from the tray (e.g. the user opened the
  /// run and can answer there).
  static Future<void> dismiss(String runId) => LocalNotificationService
      .flutterLocalNotificationsPlugin
      .cancel(id: trayIdForRun(runId));

  /// Sends the answer typed in the notification (or the skip) and replaces
  /// the notification with the outcome.
  static Future<InputReplyOutcome> answer(NotificationResponse response) async {
    final Map<String, dynamic> data;
    try {
      data = Map<String, dynamic>.from(jsonDecode(response.payload!) as Map);
    } catch (_) {
      return InputReplyOutcome.failed;
    }
    final runId = data['run_id'];
    if (runId is! String || runId.isEmpty) return InputReplyOutcome.failed;
    final message = RemoteMessage(
      messageId: data.remove('message_id') as String?,
      data: data,
    );

    final skip = response.actionId == skipAction;
    final value = skip ? '' : (response.input ?? '').trim();
    if (!skip && value.isEmpty) {
      // Sent an empty reply: ask again rather than skipping by accident.
      await show(message, silent: true);
      return InputReplyOutcome.failed;
    }

    final outcome = await send(runId, value);
    await _showOutcome(message, runId, outcome);
    return outcome;
  }

  /// POST /runs/{id}/input with the saved token.
  static Future<InputReplyOutcome> send(
    String runId,
    String value, {
    TokenStore? tokens,
    Dio? dio,
  }) async {
    final token = await (tokens ?? TokenStore.instance).read();
    if (token == null || token.isEmpty) return InputReplyOutcome.signedOut;
    final client =
        dio ??
        Dio(
          BaseOptions(
            baseUrl: ApiConst.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
          ),
        );
    try {
      await client.post<void>(
        ApiConst.runInput.replaceFirst('{id}', Uri.encodeComponent(runId)),
        data: {'value': value},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return value.isEmpty ? InputReplyOutcome.skipped : InputReplyOutcome.sent;
    } on DioException catch (e) {
      return switch (e.response?.statusCode) {
        400 => InputReplyOutcome.alreadyAnswered,
        401 => InputReplyOutcome.signedOut,
        _ => InputReplyOutcome.failed,
      };
    }
  }

  static Future<void> _showOutcome(
    RemoteMessage message,
    String runId,
    InputReplyOutcome outcome,
  ) async {
    if (outcome == InputReplyOutcome.failed) {
      // Keep the question (with Reply) so they can try again.
      await show(
        message,
        note: trOrEnglish(
          LocaleKeys.notifications_runInput_sendFailed,
          "Couldn't send your answer. Check your connection and try again.",
        ),
        silent: true,
      );
      return;
    }
    final (title, body) = switch (outcome) {
      InputReplyOutcome.sent => (
        trOrEnglish(LocaleKeys.notifications_runInput_sentTitle, 'Answer sent'),
        trOrEnglish(
          LocaleKeys.notifications_runInput_sentBody,
          'Nomad is carrying on with your test.',
        ),
      ),
      InputReplyOutcome.skipped => (
        trOrEnglish(LocaleKeys.notifications_runInput_skippedTitle, 'Skipped'),
        trOrEnglish(
          LocaleKeys.notifications_runInput_skippedBody,
          'Nomad is carrying on without it.',
        ),
      ),
      InputReplyOutcome.alreadyAnswered => (
        trOrEnglish(
          LocaleKeys.notifications_runInput_alreadyAnsweredTitle,
          'Already answered',
        ),
        trOrEnglish(
          LocaleKeys.notifications_runInput_alreadyAnsweredBody,
          "This question doesn't need an answer anymore.",
        ),
      ),
      _ => (
        trOrEnglish(
          LocaleKeys.notifications_runInput_signInTitle,
          'Sign in to answer',
        ),
        trOrEnglish(
          LocaleKeys.notifications_runInput_signInBody,
          'Open Nomad and sign in to reply.',
        ),
      ),
    };
    const channel = LocalNotificationService.runsChannel;
    await LocalNotificationService.flutterLocalNotificationsPlugin.show(
      id: trayIdForRun(runId),
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          icon: LocalNotificationService.statusBarIcon,
          silent: true,
          // A confirmation, not news: clear it after a few seconds.
          timeoutAfter: outcome == InputReplyOutcome.signedOut ? null : 4000,
        ),
        iOS: const DarwinNotificationDetails(presentSound: false),
      ),
      // Tapping still opens the run.
      payload: LocalNotificationService.encodePayload(message),
    );
  }
}
