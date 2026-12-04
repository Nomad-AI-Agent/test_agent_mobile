import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_agent_mobile/features/notifications/data/datasources/notifications_local_data_source.dart';
import 'package:test_agent_mobile/features/notifications/data/mapper/remote_message_mapper.dart';
import 'package:test_agent_mobile/features/notifications/data/push/local_notification_service.dart';
import 'package:test_agent_mobile/features/notifications/data/push/run_input_notification.dart';
import 'package:test_agent_mobile/features/notifications/domain/entity/app_notification.dart';
import 'package:test_agent_mobile/firebase_options.dart';

class PushNotificationService {
  static FirebaseMessaging messaging = FirebaseMessaging.instance;

  static StreamSubscription<String>? _registration;

  /// Fires after a push message was saved (the bell reloads its list).
  static final StreamController<void> _received = StreamController.broadcast();
  static Stream<void> get received => _received.stream;

  /// Fires with the run id of a `run_finished` push received while the app
  /// is open, so screens showing runs can reload.
  static final StreamController<String> _runFinished =
      StreamController.broadcast();
  static Stream<String> get runFinished => _runFinished.stream;

  /// Fires with the notification the user tapped to open the app.
  static final StreamController<AppNotification> _opened =
      StreamController.broadcast();
  static Stream<AppNotification> get opened => _opened.stream;

  static bool _started = false;

  /// Order matters: everything that handles taps and messages is attached
  /// first, so a slow or failing permission / registration step (offline,
  /// Play Services, unanswered permission dialog) can't make the app miss
  /// the notification it was opened from. Each step is guarded on its own.
  static Future<void> init() async {
    if (_started) return; // listeners must only be attached once
    _started = true;

    // 1. Listeners (synchronous, can't fail on the network).
    FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);

    // Android doesn't display push notifications while the app is open, so
    // save and show them ourselves (with the Nomad sound).
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      log(message.notification?.title ?? 'push message');
      final runId = message.data['run_id'];
      if (message.data['type'] == 'run_finished' && runId is String) {
        _runFinished.add(runId);
      }
      await _save(message);
      if (RunInputNotification.isFor(message)) {
        // With Reply / Skip, so it can be answered without opening the run.
        await RunInputNotification.show(message);
      } else if (message.notification != null) {
        await LocalNotificationService.showBasicNotification(message);
      }
    });

    // Opened from a system notification while the app was in the background.
    FirebaseMessaging.onMessageOpenedApp.listen(
      (message) => _opened.add(message.toAppNotification()),
    );
    // Opened from a notification the app showed itself.
    LocalNotificationService.streamController.stream.listen(_openFromLocal);

    // 2. Was the app launched (from closed) by tapping a notification?
    await _guard('initial message', () async {
      final initial = await messaging.getInitialMessage();
      if (initial != null) _opened.add(initial.toAppNotification());
    });
    await _guard('local launch', () async {
      final launch = await LocalNotificationService.launchResponse();
      if (launch != null) _openFromLocal(launch);
    });

    // 3. Registration last: it may wait on the network. (The permission is
    // asked later, at a moment that makes sense: see maybeAskForNotifications.)
    // Listen before registering: onRegistered delivers this app instance's
    // Firebase Installation ID (FID) once registration completes, and again
    // whenever it changes (it replaces getToken() + onTokenRefresh).
    _registration ??= messaging.onRegistered.listen(sendToken);
    await _guard('registration', messaging.register);

    messaging
        .unsubscribeFromTopic('all')
        .then(
          (_) => log('unsubscribed from topic'),
          onError: (Object e) => log('Unsubscribe failed: $e'),
        );
  }

  /// Signed out / session ended: stop push delivery to this device for the
  /// old account and clear its notifications from the tray.
  static Future<void> unregisterDevice() async {
    await _guard('clear tray', LocalNotificationService.cancelAll);
    await _guard('unregister', messaging.unregister);
  }

  /// Signed in: register this device again (onRegistered reports the new
  /// installation ID through [sendToken]).
  static Future<void> registerDevice() =>
      _guard('re-register', messaging.register);

  /// Runs one setup step; a failure is logged and the next step still runs.
  static Future<void> _guard(String step, Future<void> Function() run) async {
    try {
      await run();
    } catch (e) {
      log('Push setup step "$step" failed: $e');
    }
  }

  static void _openFromLocal(NotificationResponse response) {
    final notification = notificationFromPayload(response.payload);
    if (notification != null) _opened.add(notification);
  }

  /// Rebuilds the tapped notification from a local notification's payload.
  static AppNotification? notificationFromPayload(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final data = Map<String, dynamic>.from(jsonDecode(payload) as Map);
      return RemoteMessage(
        messageId: data.remove('message_id') as String?,
        data: data,
      ).toAppNotification();
    } catch (_) {
      return null;
    }
  }

  /// Keeps the message in the notifications list.
  static Future<void> _save(RemoteMessage message) async {
    final prefs = await SharedPreferences.getInstance();
    // Via the inbox like background messages; the list merges it on the
    // reload that [received] triggers.
    await NotificationsLocalDataSource(
      prefs,
    ).addToInbox(message.toAppNotification());
    _received.add(null);
  }

  @pragma('vm:entry-point')
  static Future<void> handleBackgroundMessage(RemoteMessage message) async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    final prefs = await SharedPreferences.getInstance();
    // In the inbox, so this isolate never races the app over the shared list.
    await NotificationsLocalDataSource(
      prefs,
    ).addToInbox(message.toAppNotification());
    // A data-only run_input push (no `notification` block): show it
    // ourselves with Reply / Skip. (With a `notification` block the system
    // shows it, without the reply box.)
    if (RunInputNotification.isFor(message) && message.notification == null) {
      await LocalNotificationService.init();
      await RunInputNotification.show(message);
    }
  }

  static void sendToken(String installationId) {
    // Debug builds only: lets you copy it to send a test message from the
    // Firebase console (Messaging → Send test message). Never in release:
    // anyone with this ID and server access can push to this device.
    if (kDebugMode) debugPrint('FCM token: $installationId');
    //you have 2 options
    //1- send the ID to the server to save it and send notifications later
    //2- use firebase as a server and send notifications from the console
  }
}
