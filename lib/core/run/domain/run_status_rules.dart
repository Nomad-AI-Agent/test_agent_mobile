import 'package:test_agent_mobile/core/run/data/models/runs/latest_run_model.dart';

/// Run status rules, mirroring the website's isRunActive / shouldStreamRun.
abstract final class RunStatusRules {
  static const _activeStatuses = {
    'pending',
    'running',
    'pause_requested',
    'resuming',
    'resumed',
  };

  static String statusOf(LatestRunModel run) => run.overallStatus.toLowerCase();

  /// Still executing (or about to) — controls and live stream apply.
  static bool isActive(LatestRunModel run) {
    if (run.canceled == true) return false;
    final status = statusOf(run);
    if (run.paused == true && status != 'resuming') return false;
    return _activeStatuses.contains(status);
  }

  static bool shouldStream(LatestRunModel run) => isActive(run);

  /// Short-lived states the website polls every 1.5 s.
  static bool needsPolling(LatestRunModel run) =>
      {'pause_requested', 'resuming'}.contains(statusOf(run));
}
