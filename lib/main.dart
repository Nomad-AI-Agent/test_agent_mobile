import 'dart:async';
import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_agent_mobile/app/app.dart';
import 'package:test_agent_mobile/app/app_overrides.dart';
import 'package:test_agent_mobile/app/app_locales.dart';
import 'package:test_agent_mobile/core/network/api_urls.dart';
import 'package:test_agent_mobile/app/finished_runs_watcher.dart';
import 'package:test_agent_mobile/app/notification_taps.dart';
import 'package:test_agent_mobile/app/push_session_sync.dart';
import 'package:test_agent_mobile/app/welcome_on_first_sign_in.dart';
import 'package:test_agent_mobile/features/notifications/data/push/local_notification_service.dart';
import 'package:test_agent_mobile/features/notifications/data/push/push_notification_service.dart';
import 'package:test_agent_mobile/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ApiUrls.checkReleaseConfig();
  await EasyLocalization.ensureInitialized();
  final sharedPreferences = await SharedPreferences.getInstance();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Local notifications first: push messages are shown through them.
  await LocalNotificationService.init();

  // One provider container for the app, so code outside widgets (the
  // notification-tap handler) can use the same providers.
  final container = ProviderContainer(
    overrides: appOverrides(sharedPreferences: sharedPreferences),
  );

  // Must listen before push setup, which reports a cold-start tap.
  handleNotificationTaps(container);
  syncPushWithSession(container);
  watchFinishedRuns(container);
  welcomeOnFirstSignIn(container);

  // Push setup asks for permission and talks to Firebase, so it runs in the
  // background instead of delaying the first frame; a failure (offline,
  // permission denied) must not stop the app from starting.
  unawaited(
    PushNotificationService.init().catchError(
      (Object e) => log('Push notification setup failed: $e'),
    ),
  );

  runApp(
    EasyLocalization(
      supportedLocales: AppLocales.supported,
      fallbackLocale: AppLocales.english,
      path: AppLocales.path,
      useOnlyLangCode: true,
      // Real plural rules: Arabic needs its few/many forms (3–10, 11–99).
      ignorePluralRules: false,
      child: UncontrolledProviderScope(
        container: container,
        child: const NomadApp(),
      ),
    ),
  );
}
