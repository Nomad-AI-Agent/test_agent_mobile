import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';

/// Every status a run (or a step) can have, with the server's wire values.
/// All status rules live here, so adding a status means changing one place.
enum RunStatus {
  pending('pending'),
  running('running'),
  pauseRequested('pause_requested'),
  paused('paused'),
  resuming('resuming'),
  resumed('resumed'),
  pass('pass'),
  fail('fail'),
  canceled('canceled'),
  unknown('');

  const RunStatus(this.wire);

  /// Value used by the API.
  final String wire;

  static RunStatus parse(String? raw) {
    final value = raw?.trim().toLowerCase();
    for (final s in values) {
      if (s.wire == value && s != unknown) return s;
    }
    return unknown;
  }

  bool get isFinished => this == pass || this == fail || this == canceled;

  /// Still executing (or about to): live stream + controls apply.
  bool get isActive => const {
    pending,
    running,
    pauseRequested,
    resuming,
    resumed,
  }.contains(this);

  /// Short-lived states the website polls for (every 1.5 s).
  bool get needsPolling => this == pauseRequested || this == resuming;
}

extension RunModelStatus on LatestRunModel {
  /// Status from `overall_status`, adjusted by the `canceled` / `paused` flags.
  RunStatus get effectiveStatus {
    if (canceled == true) return RunStatus.canceled;
    final status = RunStatus.parse(overallStatus);
    if (paused == true && status != RunStatus.resuming) return RunStatus.paused;
    return status;
  }

  bool get isActive => effectiveStatus.isActive;

  bool get shouldStream => isActive;

  bool get needsPolling => effectiveStatus.needsPolling;
}
