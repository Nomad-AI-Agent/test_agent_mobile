import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:test_agent_mobile/features/notifications/data/mapper/remote_message_mapper.dart';
import 'package:test_agent_mobile/features/notifications/data/push/run_input_notification.dart';

class LocalNotificationService {
  static FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// Taps on notifications the app showed (broadcast: several listeners).
  static StreamController<NotificationResponse> streamController =
      StreamController.broadcast();

  /// Plain client for notification images: they're usually on another host,
  /// so the app's API client (base URL + auth token) must not be used here.
  static final Dio _imageDio = Dio(
    BaseOptions(
      responseType: ResponseType.bytes,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  /// A tap or an action, with the app running.
  static void onTap(NotificationResponse response) {
    if (RunInputNotification.isAnswer(response)) {
      // Replied from the notification: send it, don't open anything.
      RunInputNotification.answer(response).ignore();
      return;
    }
    streamController.add(response);
  }

  /// An action chosen while the app was closed / asleep: runs in a separate
  /// isolate the plugin starts, with no app or providers around.
  @pragma('vm:entry-point')
  static Future<void> onBackgroundResponse(
    NotificationResponse response,
  ) async {
    if (!RunInputNotification.isAnswer(response)) return;
    await init(); // this isolate's plugin instance
    await RunInputNotification.answer(response);
  }

  /// White-on-transparent status-bar icon
  /// (android/app/src/main/res/drawable-*/ic_stat_nomad.png).
  static const statusBarIcon = 'ic_stat_nomad';

  static const _sound = RawResourceAndroidNotificationSound(
    'nomad_notification',
  );

  /// One channel per notification type, so people can mute one kind (e.g.
  /// invitations) in the phone's settings without losing the others. All use
  /// the Nomad chime. Android fixes a channel's sound when it's first
  /// created, so changing the sound later needs new channel ids.
  static const runsChannel = AndroidNotificationChannel(
    'nomad_runs', // default for Firebase too (AndroidManifest.xml)
    'Run results',
    description: 'When a test run you started finishes',
    importance: Importance.max,
    playSound: true,
    sound: _sound,
  );
  static const invitationsChannel = AndroidNotificationChannel(
    'nomad_invitations',
    'Invitations',
    description: 'When someone invites you to a project',
    importance: Importance.high,
    playSound: true,
    sound: _sound,
  );
  static const generalChannel = AndroidNotificationChannel(
    'nomad_general',
    'Other',
    description: 'Product news and other messages from Nomad',
    importance: Importance.defaultImportance,
    playSound: true,
    sound: _sound,
  );

  /// The channel for a push message, from its `type` data field.
  static AndroidNotificationChannel channelFor(RemoteMessage message) =>
      switch (message.data['type']) {
        'run_finished' || 'run_input' => runsChannel,
        'invitation' => invitationsChannel,
        _ => generalChannel,
      };

  static Future init() async {
    final settings = InitializationSettings(
      android: const AndroidInitializationSettings('@drawable/ic_stat_nomad'),
      iOS: DarwinInitializationSettings(
        notificationCategories: RunInputNotification.darwinCategories,
      ),
    );
    await flutterLocalNotificationsPlugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: onTap,
      onDidReceiveBackgroundNotificationResponse: onBackgroundResponse,
    );
    // Create the channels up front: Firebase also posts background push
    // messages to them (by `channel_id`, default nomad_runs), so they get the
    // same sound and can be managed in the phone's settings.
    final android = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    for (final channel in [runsChannel, invitationsChannel, generalChannel]) {
      await android?.createNotificationChannel(channel);
    }
  }

  /// Stable 31-bit tray id for a notification id (FNV-1a; unlike
  /// String.hashCode it's the same on every app launch).
  static int trayIdFor(String notificationId) {
    var hash = 0x811c9dc5;
    for (final unit in notificationId.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash & 0x7fffffff;
  }

  /// Removes every Nomad notification from the tray.
  static Future<void> cancelAll() =>
      flutterLocalNotificationsPlugin.cancelAll();

  /// The push data a tapped notification needs, as its payload.
  static String encodePayload(RemoteMessage message) => jsonEncode({
    ...message.data,
    if (message.messageId != null) 'message_id': message.messageId,
  });

  /// The notification that launched the app from a closed state, if any.
  static Future<NotificationResponse?> launchResponse() async {
    final details = await flutterLocalNotificationsPlugin
        .getNotificationAppLaunchDetails();
    return details?.didNotificationLaunchApp == true
        ? details!.notificationResponse
        : null;
  }

  /// Downloads the notification image; null when there's none or it fails.
  static Future<Uint8List?> _downloadImage(String? url) async {
    if (url == null || url.isEmpty) return null;
    try {
      final response = await _imageDio.get<List<int>>(url);
      final data = response.data;
      return data == null ? null : Uint8List.fromList(data);
    } catch (_) {
      return null; // still show the notification, just without the picture
    }
  }

  static Future<void> showBasicNotification(RemoteMessage message) async {
    final image = await _downloadImage(message.notification?.android?.imageUrl);
    final BigPictureStyleInformation? bigPictureStyleInformation = image == null
        ? null
        : BigPictureStyleInformation(
            ByteArrayAndroidBitmap(image),
            largeIcon: ByteArrayAndroidBitmap(image),
          );
    final channel = channelFor(message);
    AndroidNotificationDetails android = AndroidNotificationDetails(
      channel.id,
      channel.name,
      channelDescription: channel.description,
      importance: channel.importance,
      priority: channel.importance == Importance.max
          ? Priority.high
          : Priority.defaultPriority,
      icon: statusBarIcon,
      styleInformation: bigPictureStyleInformation,
      playSound: true,
      sound: channel.sound,
    );

    NotificationDetails details = NotificationDetails(android: android);
    await flutterLocalNotificationsPlugin.show(
      // One tray id per event: a new event gets its own notification, while
      // the same event sent again replaces it instead of stacking.
      id: trayIdFor(message.stableNotificationId),
      title: message.notification?.title,
      body: message.notification?.body,
      notificationDetails: details,
      // Carried back on tap, so the app knows what to open (e.g. the run).
      payload: encodePayload(message),
    );
  }
}
