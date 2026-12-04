import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/app/router/app_route.dart';
import 'package:test_agent_mobile/core/auth/token_store.dart';
import 'package:test_agent_mobile/core/network/connectivity/connectivity_provider.dart';
import 'package:test_agent_mobile/features/notifications/data/mapper/remote_message_mapper.dart';
import 'package:test_agent_mobile/features/notifications/data/push/local_notification_service.dart';
import 'package:test_agent_mobile/features/notifications/data/push/run_input_notification.dart';
import 'package:test_agent_mobile/features/notifications/presentation/logic/notifications_providers.dart';
import 'package:test_agent_mobile/shared/routes.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';
import 'package:test_agent_mobile/shared/runs/data/watched_runs_store.dart';
import 'package:test_agent_mobile/shared/runs/domain/entity/run_status.dart';
import 'package:test_agent_mobile/shared/runs/domain/finished_runs_checker.dart';
import 'package:test_agent_mobile/shared/runs/presentation/run_provider.dart';
import 'package:test_agent_mobile/shared/runs/presentation/runs_revision_provider.dart';
import 'package:test_agent_mobile/features/notifications/data/push/push_notification_service.dart';

/// "Your run finished while you were offline": checks the user's watched
/// runs when the app starts, when the connection comes back, and when the
/// app returns to the foreground, and notifies about finished ones (bell +
/// tray notification that opens the result).
const _foregroundCheckEvery = Duration(seconds: 30);

void watchFinishedRuns(ProviderContainer container) {
  final checker = FinishedRunsChecker(
    repo: container.read(runRepoProvider),
    watched: container.read(watchedRunsStoreProvider),
    isOnline: () => container.read(connectivityServiceProvider).isConnected,
    onFinished: (run) {
      container.read(runsRevisionProvider.notifier).runFinished(run.id);
      return _notifyFinished(container, run);
    },
    onNeedsInput: (run) => _notifyNeedsInput(container, run),
  );

  Future<void> check() async {
    if (!await TokenStore.instance.hasToken()) return; // signed out
    await checker.check();
  }

  // The backend's push says a run finished: refresh the run screens now
  // rather than at the next check.
  PushNotificationService.runFinished.listen(
    (runId) => container.read(runsRevisionProvider.notifier).runFinished(runId),
  );

  container.listen(connectivityStreamProvider, (previous, next) {
    if (previous?.value == false && next.value == true) check();
  });
  // No "needs your input" notification for the run on screen (the answer
  // card is there), and opening a run clears its question from the tray.
  RunInputNotification.isShowingRun = _isOnRunScreen;
  final router = AppRoute.router.routerDelegate;
  router.addListener(() {
    final path = router.currentConfiguration.uri.path;
    const prefix = '${Routes.runDetails}/';
    if (path.startsWith(prefix)) {
      RunInputNotification.dismiss(path.substring(prefix.length)).ignore();
    }
  });

  // Lives as long as the app.
  AppLifecycleListener(onResume: check);
  // While the app is open on another screen, a run may stop to ask the
  // user something; look every so often (only in the foreground).
  Timer.periodic(_foregroundCheckEvery, (_) {
    if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      check();
    }
  });
  check();
}

bool _isOnRunScreen(String runId) =>
    AppRoute.router.routerDelegate.currentConfiguration.uri.path ==
    '${Routes.runDetails}/$runId';

Future<void> _post(
  ProviderContainer container,
  RemoteMessage message, {
  Future<void> Function(RemoteMessage) show =
      LocalNotificationService.showBasicNotification,
}) async {
  await container
      .read(notificationsRepoProvider)
      .add(message.toAppNotification());
  await container.read(notificationsProvider.notifier).reload();
  await show(message);
}

/// "Nomad needs your input": the run is paused on a question the user must
/// answer on the run screen. Tapping opens it.
Future<void> _notifyNeedsInput(
  ProviderContainer container,
  LatestRunModel run,
) async {
  if (_isOnRunScreen(run.id)) return; // the answer card is in front of them
  final request = run.inputRequest!;
  final message = RemoteMessage(
    data: {
      'type': RunInputNotification.type,
      'run_id': run.id,
      'link': '${Routes.runDetails}/${run.id}',
      'prompt': request.prompt,
      'input_type': request.inputType,
      'target': ?request.target,
    },
    sentTime: DateTime.now(),
  );
  await _post(container, message, show: RunInputNotification.show);
}

Future<void> _notifyFinished(
  ProviderContainer container,
  LatestRunModel run,
) async {
  // Already on that run's screen: they can see the result.
  if (_isOnRunScreen(run.id)) return;

  final title = switch (run.effectiveStatus) {
    RunStatus.pass => LocaleKeys.app_runFinished_passed.tr(),
    RunStatus.fail => LocaleKeys.app_runFinished_failed.tr(),
    RunStatus.canceled => LocaleKeys.app_runFinished_canceled.tr(),
    _ => LocaleKeys.app_runFinished_finished.tr(),
  };
  final story = run.story.trim();
  // Same shape (and id) as the backend's run_finished push, so the two
  // never show up twice.
  final message = RemoteMessage(
    data: {'type': 'run_finished', 'run_id': run.id},
    notification: RemoteNotification(
      title: title,
      body: story.length > 90 ? '${story.substring(0, 87)}…' : story,
    ),
    sentTime: DateTime.now(),
  );

  await _post(container, message);
}
