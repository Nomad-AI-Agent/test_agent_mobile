import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/app/router/app_route.dart';
import 'package:test_agent_mobile/core/auth/token_store.dart';
import 'package:test_agent_mobile/core/network/connectivity/connectivity_provider.dart';
import 'package:test_agent_mobile/features/notifications/data/mapper/remote_message_mapper.dart';
import 'package:test_agent_mobile/features/notifications/data/push/local_notification_service.dart';
import 'package:test_agent_mobile/features/notifications/presentation/logic/notifications_providers.dart';
import 'package:test_agent_mobile/shared/routes.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';
import 'package:test_agent_mobile/shared/runs/data/watched_runs_store.dart';
import 'package:test_agent_mobile/shared/runs/domain/entity/run_status.dart';
import 'package:test_agent_mobile/shared/runs/domain/finished_runs_checker.dart';
import 'package:test_agent_mobile/shared/runs/presentation/run_provider.dart';

/// "Your run finished while you were offline": checks the user's watched
/// runs when the app starts, when the connection comes back, and when the
/// app returns to the foreground, and notifies about finished ones (bell +
/// tray notification that opens the result).
void watchFinishedRuns(ProviderContainer container) {
  final checker = FinishedRunsChecker(
    repo: container.read(runRepoProvider),
    watched: container.read(watchedRunsStoreProvider),
    isOnline: () => container.read(connectivityServiceProvider).isConnected,
    onFinished: (run) => _notifyFinished(container, run),
  );

  Future<void> check() async {
    if (!await TokenStore.instance.hasToken()) return; // signed out
    await checker.check();
  }

  container.listen(connectivityStreamProvider, (previous, next) {
    if (previous?.value == false && next.value == true) check();
  });
  // Lives as long as the app.
  AppLifecycleListener(onResume: check);
  check();
}

Future<void> _notifyFinished(
  ProviderContainer container,
  LatestRunModel run,
) async {
  // Already on that run's screen: they can see the result.
  final path = AppRoute.router.routerDelegate.currentConfiguration.uri.path;
  if (path == '${Routes.runDetails}/${run.id}') return;

  final title = switch (run.effectiveStatus) {
    RunStatus.pass => 'Run passed',
    RunStatus.fail => 'Run failed',
    RunStatus.canceled => 'Run canceled',
    _ => 'Run finished',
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

  await container
      .read(notificationsRepoProvider)
      .add(message.toAppNotification());
  await container.read(notificationsProvider.notifier).reload();
  await LocalNotificationService.showBasicNotification(message);
}
