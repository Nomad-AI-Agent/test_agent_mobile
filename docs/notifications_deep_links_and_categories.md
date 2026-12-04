# Notifications: deep links and categories

How a notification decides **where it opens** (deep links) and **how it is shown**
(notification type, Android channel, iOS category and action buttons).

- [1. Overview](#1-overview)
- [2. Setup](#2-setup)
- [3. Categories](#3-categories)
- [4. Deep links](#4-deep-links)
- [5. Usage: what to send](#5-usage-what-to-send)
- [6. Flows step by step](#6-flows-step-by-step)
- [7. Edge cases handled](#7-edge-cases-handled)
- [8. Adding something new](#8-adding-something-new)
- [9. Tests](#9-tests)
- [10. File map](#10-file-map)

---

## 1. Overview

```text
Push (FCM) / local notification
        │  data: { type, run_id, link, notification_id, ... }
        ▼
  type ──► NotificationType  (bell list: icon, filter, title fallback)
       ──► Android channel   (sound, importance, user can mute it)
       ──► iOS category      (action buttons: Reply / Skip)
        │
   user taps / chooses an action
        │
        ├─ action Reply / Skip ──► RunInputNotification.answer()  (no screen opens)
        │
        └─ tap ──► PushNotificationService.opened (AppNotification)
                     ──► deepLinkFor(notification)   → '/run/abc'
                     ──► PendingDeepLink.set()      (waits if on splash/login)
                     ──► router.push(target)        + mark as read
```

---

## 2. Setup

### 2.1 Android: `android/app/src/main/AndroidManifest.xml`

```xml
<!-- Pushes shown by Firebase itself (app in background) use these. -->
<meta-data
    android:name="com.google.firebase.messaging.default_notification_channel_id"
    android:value="nomad_runs" />
<meta-data
    android:name="com.google.firebase.messaging.default_notification_icon"
    android:resource="@drawable/ic_stat_nomad" />
<meta-data
    android:name="com.google.firebase.messaging.default_notification_color"
    android:resource="@color/nomad_notification" />

<!-- Required for notification action buttons (Reply / Skip). Without it the
     buttons do nothing. -->
<receiver
    android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ActionBroadcastReceiver" />
```

The custom sound lives in `android/app/src/main/res/raw/nomad_notification.*`.

### 2.2 iOS: `ios/Runner/AppDelegate.swift`

```swift
import Flutter
import UIKit
import flutter_local_notifications

func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
  // Lets a notification's Reply / Skip run (with plugins) while the app is closed.
  FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { (registry) in
    GeneratedPluginRegistrant.register(with: registry)
  }
  GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
}
```

iOS also needs Push Notifications + Background Modes (Remote notifications) enabled in
Xcode, and the APNs key uploaded to Firebase. This part is not done yet.

### 2.3 Startup order: `lib/main.dart`

Order matters: everything that handles taps is attached **before** push setup reports
the notification that launched the app.

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sharedPreferences = await SharedPreferences.getInstance();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 1. Local notifications first: channels + iOS categories, tap callbacks.
  await LocalNotificationService.init();

  final container = ProviderContainer(
    overrides: appOverrides(sharedPreferences: sharedPreferences),
  );

  // 2. Deep link handling must listen before push setup.
  handleNotificationTaps(container);
  syncPushWithSession(container);
  watchFinishedRuns(container);

  // 3. Push setup (may wait on network/permission) runs in the background.
  unawaited(PushNotificationService.init().catchError(...));

  runApp(UncontrolledProviderScope(container: container, child: const NomadApp()));
}
```

### 2.4 Local notifications init: `local_notification_service.dart`

```dart
static Future init() async {
  final settings = InitializationSettings(
    android: const AndroidInitializationSettings('@drawable/ic_stat_nomad'),
    iOS: DarwinInitializationSettings(
      // iOS action buttons must be registered before they're used.
      notificationCategories: RunInputNotification.darwinCategories,
    ),
  );
  await flutterLocalNotificationsPlugin.initialize(
    settings: settings,
    onDidReceiveNotificationResponse: onTap,                   // app running
    onDidReceiveBackgroundNotificationResponse: onBackgroundResponse, // app closed
  );
  // Create the Android channels up front (Firebase uses them too).
  final android = flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  for (final channel in [runsChannel, invitationsChannel, generalChannel]) {
    await android?.createNotificationChannel(channel);
  }
}
```

### 2.5 Push listeners: `push_notification_service.dart`

```dart
static Future<void> init() async {
  if (_started) return; // listeners only once
  _started = true;

  FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);

  // App open: Android doesn't show pushes itself, so we do.
  FirebaseMessaging.onMessage.listen((message) async {
    await _save(message);
    if (RunInputNotification.isFor(message)) {
      await RunInputNotification.show(message);              // with Reply / Skip
    } else if (message.notification != null) {
      await LocalNotificationService.showBasicNotification(message);
    }
  });

  // Tapped a system notification while the app was in the background.
  FirebaseMessaging.onMessageOpenedApp.listen(
    (message) => _opened.add(message.toAppNotification()),
  );
  // Tapped a notification the app showed itself.
  LocalNotificationService.streamController.stream.listen(_openFromLocal);

  // App launched from closed by a tap (Firebase or local notification).
  await _guard('initial message', () async {
    final initial = await messaging.getInitialMessage();
    if (initial != null) _opened.add(initial.toAppNotification());
  });
  await _guard('local launch', () async {
    final launch = await LocalNotificationService.launchResponse();
    if (launch != null) _openFromLocal(launch);
  });

  // Registration last (may wait on the network).
  _registration ??= messaging.onRegistered.listen(sendToken);
  await _guard('registration', messaging.register);
}
```

---
n
## 3. Categories

A notification's `type` field decides three things.

| `type` | `NotificationType` (bell) | Android channel | iOS category | Buttons |
|---|---|---|---|---|
| `run_finished` | `runFinished` (bolt icon) | `nomad_runs` | none | none (tap opens the run) |
| `run_input` | `runInput` (keyboard icon) | `nomad_runs` | `run_input` | Reply, Skip (or "Answer in app" for passwords) |
| `invitation` | `invitation` (group icon) | `nomad_invitations` | none | Accept / Decline in the bell list |
| anything else | `general` | `nomad_general` | none | none |

### 3.1 Notification type (bell list): `app_notification.dart`

```dart
enum NotificationType {
  runFinished('run_finished'),
  runInput('run_input'),
  invitation('invitation'),
  general('general');

  const NotificationType(this.wire);
  final String wire;

  /// Unknown types become `general`, so a new server type never crashes the app.
  static NotificationType parse(String? raw) => values.firstWhere(
    (t) => t.wire == raw,
    orElse: () => NotificationType.general,
  );
}
```

Icon per type: `notification_type_icon.dart`

```dart
final (IconData icon, Color fg, Color bg) = switch (type) {
  NotificationType.runFinished => (Icons.bolt_rounded, c.pass, c.passDim),
  NotificationType.runInput => (Icons.keyboard_alt_outlined, c.warn, c.warnDim),
  NotificationType.invitation => (Icons.group_add_rounded, c.warn, c.warnDim),
  NotificationType.general => (Icons.notifications_none_rounded, c.textPrimary, c.surfaceContainerHighest),
};
```

### 3.2 Android channels: `local_notification_service.dart`

One channel per kind, so the user can mute one (e.g. invitations) in phone settings
without losing the others. Android fixes a channel's sound when it's first created:
changing the sound later needs a new channel id.

```dart
static const runsChannel = AndroidNotificationChannel(
  'nomad_runs', 'Run results',
  description: 'When a test run you started finishes',
  importance: Importance.max, playSound: true, sound: _sound,
);
static const invitationsChannel = AndroidNotificationChannel(
  'nomad_invitations', 'Invitations',
  description: 'When someone invites you to a project',
  importance: Importance.high, playSound: true, sound: _sound,
);
static const generalChannel = AndroidNotificationChannel(
  'nomad_general', 'Other',
  description: 'Product news and other messages from Nomad',
  importance: Importance.defaultImportance, playSound: true, sound: _sound,
);

/// The channel for a push message, from its `type` data field.
static AndroidNotificationChannel channelFor(RemoteMessage message) =>
    switch (message.data['type']) {
      'run_finished' || 'run_input' => runsChannel,
      'invitation' => invitationsChannel,
      _ => generalChannel,
    };
```

### 3.3 iOS category and action buttons: `run_input_notification.dart`

```dart
static const replyAction = 'reply';
static const skipAction = 'skip';
static const openAction = 'open';
static const iosCategory = 'run_input';

static final darwinCategories = [
  DarwinNotificationCategory(
    iosCategory,
    actions: [
      DarwinNotificationAction.text(
        replyAction, 'Reply',
        buttonTitle: 'Send',
        placeholder: 'Your answer',
      ),
      DarwinNotificationAction.plain(skipAction, 'Skip'),
    ],
  ),
];
```

Android has no categories: the buttons go on each notification (inside `show()`):

```dart
actions: secret
    ? const [
        // Passwords / PINs: no reply box (typed text is visible there).
        AndroidNotificationAction(openAction, 'Answer in app', showsUserInterface: true),
      ]
    : [
        AndroidNotificationAction(
          replyAction, 'Reply',
          inputs: [AndroidNotificationActionInput(label: 'Your answer')],
          cancelNotification: false, // we replace it with the outcome
        ),
        const AndroidNotificationAction(skipAction, 'Skip', cancelNotification: false),
      ],
```

iOS uses the category instead:

```dart
final ios = DarwinNotificationDetails(
  categoryIdentifier: secret ? null : iosCategory,
  presentSound: !silent,
);
```

### 3.4 Where a button press goes

```dart
/// A tap or an action, with the app running.
static void onTap(NotificationResponse response) {
  if (RunInputNotification.isAnswer(response)) {
    // Replied from the notification: send it, don't open anything.
    RunInputNotification.answer(response).ignore();
    return;
  }
  streamController.add(response); // a normal tap → deep link
}

/// An action chosen while the app was closed: runs in a separate isolate.
@pragma('vm:entry-point')
static Future<void> onBackgroundResponse(NotificationResponse response) async {
  if (!RunInputNotification.isAnswer(response)) return;
  await init(); // this isolate's plugin instance
  await RunInputNotification.answer(response);
}
```

---

## 4. Deep links

### 4.1 Allowed destinations and choosing one: `notification_deep_link.dart`

A push can only open known screens. Anything else falls back to the Notifications
screen, so a bad or hostile `link` can't send the user to login/splash or a missing page.

```dart
final List<RegExp> _allowedLinks = [
  RegExp('^${RegExp.escape(Routes.runDetails)}/[^/]+\$'),      // /run/{id}
  RegExp('^${RegExp.escape(Routes.projectDetails)}/[^/]+\$'),  // /projectDetails/{id}
  RegExp('^${RegExp.escape(Routes.notifications)}\$'),         // /notifications
];

bool isAllowedDeepLink(String path) => _allowedLinks.any((r) => r.hasMatch(path));

/// The in-app location a tapped notification opens:
/// * an explicit `link` from the server, if it's an allowed destination;
/// * a finished run, or one waiting for an answer → that run (`/run/{id}`);
/// * anything else → the Notifications screen.
String deepLinkFor(AppNotification notification) {
  final link = notification.link?.trim();
  if (link != null) {
    final path = Uri.tryParse(link)?.path;
    if (path != null && isAllowedDeepLink(path)) return path;
  }

  final runId = notification.runId;
  if ((notification.type == NotificationType.runFinished ||
          notification.type == NotificationType.runInput) &&
      runId != null &&
      runId.isNotEmpty) {
    return '${Routes.runDetails}/${Uri.encodeComponent(runId)}';
  }
  return Routes.notifications;
}
```

### 4.2 Carrying the data through a local notification

When the app shows a notification itself, the push `data` is stored as the payload and
rebuilt on tap:

```dart
// local_notification_service.dart
static String encodePayload(RemoteMessage message) => jsonEncode({
  ...message.data,
  if (message.messageId != null) 'message_id': message.messageId,
});

// push_notification_service.dart
static AppNotification? notificationFromPayload(String? payload) {
  if (payload == null || payload.isEmpty) return null;
  try {
    final data = Map<String, dynamic>.from(jsonDecode(payload) as Map);
    return RemoteMessage(messageId: data.remove('message_id') as String?, data: data)
        .toAppNotification();
  } catch (_) {
    return null; // a broken payload is ignored
  }
}
```

### 4.3 Waiting until the user is in the app: `pending_deep_link.dart`

Only one link waits at a time (the latest tap wins).

```dart
typedef DeepLink = ({String target, String notificationId});

class PendingDeepLink {
  static const restoreWindow = Duration(minutes: 2);
  static const duplicateTapWindow = Duration(seconds: 30);

  /// Queues a tapped notification's link. Returns false (and ignores it)
  /// when it's the notification that was just opened.
  bool set({required String target, required String notificationId}) { ... }

  /// Takes the pending link to open it now, remembering it for [onExpired].
  DeepLink? take() { ... }

  /// Signed out: forget everything.
  void clear() { ... }

  /// Session expired: bring back the link opened just before (≤ 2 min).
  void onExpired() { ... }

  /// Screens where a deep link must wait (the user isn't in the app yet).
  static const _notReady = {
    Routes.splashScreen,
    Routes.onboardingScreen,
    Routes.loginScreen,
    Routes.registerScreen,
  };

  static bool canOpenFrom(String currentPath) => !_notReady.contains(currentPath);
}
```

### 4.4 Opening it: `lib/app/notification_taps.dart`

```dart
void handleNotificationTaps(ProviderContainer container) {
  final pending = PendingDeepLink();
  final router = AppRoute.router;

  void tryOpen() {
    if (pending.value == null) return;
    final path = router.routerDelegate.currentConfiguration.uri.path;
    if (!PendingDeepLink.canOpenFrom(path)) return; // wait for a later route
    final link = pending.take()!;
    container.read(notificationsProvider.notifier).markRead(link.notificationId).ignore();
    if (path != link.target) router.push(link.target); // Back returns to the app
  }

  // Retry on every route change (e.g. after splash → dashboard, or after login).
  router.routerDelegate.addListener(tryOpen);

  PushNotificationService.opened.listen((notification) {
    final queued = pending.set(
      target: deepLinkFor(notification),
      notificationId: notification.id,
    );
    if (queued) tryOpen();
  });

  container.listen(sessionProvider, (previous, next) {
    switch (next.ended) {
      case SessionEnd.signedOut:
        pending.clear();      // the next login may be someone else
      case SessionEnd.expired:
        pending.onExpired();  // reopen after signing back in
      case null:
        break;
    }
  });
}
```

### 4.5 When the destination is gone

`/run/{id}` and `/projectDetails/{id}` show `UnavailableView` ("This run isn't
available") for 404/403 instead of an error, e.g. a run deleted after the push was sent:

```dart
if (session == null && UnavailableView.matches(async.error)) {
  body = const UnavailableView(title: "This run isn't available");
}
```

---

## 5. Usage: what to send

### 5.1 Data fields

| Field | Used for |
|---|---|
| `type` | Category: bell type, channel, iOS buttons |
| `notification_id` | Duplicate detection and tray id (same event = same id) |
| `link` | Deep link (must be an allowed destination) |
| `run_id` | Run deep link fallback; `run_input` reply target |
| `prompt`, `input_type`, `target` | `run_input` question text and keyboard choice |
| `invitation_id`, `project_name`, `inviter_name` | Invitation entry with Accept / Decline |

### 5.2 Examples

Finished run (opens the report):

```json
{ "type": "run_finished", "run_id": "abc", "link": "/run/abc", "notification_id": "run_finished:abc" }
```

Run needs input (Reply / Skip; Android **data-only**, iOS `aps.category = "run_input"`):

```json
{ "type": "run_input", "run_id": "abc", "prompt": "Enter the OTP", "input_type": "text",
  "target": "OTP field", "link": "/run/abc", "notification_id": "run_input:abc" }
```

Open a project:

```json
{ "type": "general", "link": "/projectDetails/p1", "notification_id": "news:42" }
```

### 5.3 Showing one from inside the app

```dart
// Plain notification on the right channel:
await LocalNotificationService.showBasicNotification(message);

// "Needs your input" with Reply / Skip:
await RunInputNotification.show(message);

// Remove a run's question from the tray:
await RunInputNotification.dismiss(runId);
```

---

## 6. Flows step by step

| App state | What shows the notification | How the tap arrives |
|---|---|---|
| **Open** | `onMessage` → `showBasicNotification` / `RunInputNotification.show` | `onTap` → `streamController` → `_openFromLocal` |
| **Background** | Firebase (if it has a `notification` block) or `handleBackgroundMessage` (data-only `run_input`) | `onMessageOpenedApp`, or `onTap` for local ones |
| **Closed** | Same as background | `getInitialMessage()` or `launchResponse()` during `init()` |
| **Reply / Skip pressed** | n/a | `onTap` (app running) or `onBackgroundResponse` (closed) → `RunInputNotification.answer()` |

Cold start from a tap:

1. `main()` attaches `handleNotificationTaps` (route listener + `opened` listener).
2. `PushNotificationService.init()` finds the launch tap and emits it on `opened`.
3. `deepLinkFor()` returns `/run/abc`; `PendingDeepLink.set()` stores it.
4. The app is still on `/splash`, so `tryOpen()` waits.
5. Splash goes to `/navigation`; the route listener runs `tryOpen()` again.
6. The link is taken, marked read, and `/run/abc` is pushed on top of the dashboard.

---

## 7. Edge cases handled

| Case | Handled by |
|---|---|
| Tap during splash / onboarding / login | `PendingDeepLink.canOpenFrom` waits for a later route |
| Several taps before the app is ready | Only the latest one is kept |
| The same launch tap reported twice | Ignored within 30 s (`duplicateTapWindow`) |
| Session expires on the opened screen | Link restored within 2 min and reopened after sign-in |
| Sign out | Pending link dropped; tray cleared; device unregistered |
| Unknown / malicious `link` | Not in the allow-list → Notifications screen |
| Unknown `type` | Becomes `general` (no crash) |
| Run or project deleted | `UnavailableView` instead of an error |
| Already on that screen | Not pushed twice (`path != link.target`) |
| Same event sent twice | Merged by `notification_id` / `run_id` / `invitation_id`; same tray id replaces |
| Question answered elsewhere | Reply gets 400 → "Already answered" |

---

## 8. Adding something new

**A new destination** (e.g. `/settings`):

1. Add the route in `app_route.dart` and the name in `shared/routes.dart`.
2. Add a `RegExp` to `_allowedLinks` in `notification_deep_link.dart`.
3. Add a case to `deep_link_test.dart`.

**A new type** (e.g. `project_shared`):

1. Add it to `NotificationType` (and an icon in `notification_type_icon.dart`; the switch
   won't compile until you do).
2. Map it to a channel in `LocalNotificationService.channelFor`. For a new channel,
   add the constant and include it in the `init()` loop.
3. If it should open something by default, add it to `deepLinkFor`.
4. If it has buttons: Android actions on the notification, and on iOS a new
   `DarwinNotificationCategory` added in `init()`; handle the action id in `onTap` and
   `onBackgroundResponse`.

---

## 9. Tests

| File | Covers |
|---|---|
| `test/features/notifications/deep_link_test.dart` | Run link, explicit link, allow-list, broken payload, PendingDeepLink (latest wins, take once, expiry restore, sign-out, waiting screens) |
| `test/features/notifications/duplicates_test.dart` | Same event merged by id |
| `test/features/notifications/run_input_notification_test.dart` | Reply / Skip sending and outcomes, which responses are answers, `run_input` mapping and its deep link |

---

## 10. File map

| Layer | File |
|---|---|
| Native | `android/app/src/main/AndroidManifest.xml`, `ios/Runner/AppDelegate.swift` |
| Startup | `lib/main.dart` |
| App wiring | `lib/app/notification_taps.dart`, `lib/app/pending_deep_link.dart`, `lib/app/finished_runs_watcher.dart` |
| Push and tray | `lib/features/notifications/data/push/push_notification_service.dart`, `local_notification_service.dart`, `run_input_notification.dart` |
| Mapping | `lib/features/notifications/data/mapper/remote_message_mapper.dart` |
| Domain | `lib/features/notifications/domain/entity/app_notification.dart`, `notification_deep_link.dart` |
| UI | `lib/features/notifications/presentation/widgets/notification_type_icon.dart`, `core/design/widgets/unavailable_view.dart` |
| Routes | `lib/shared/routes.dart`, `lib/app/router/app_route.dart` |
