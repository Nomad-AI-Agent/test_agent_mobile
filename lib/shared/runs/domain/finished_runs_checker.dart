import 'package:test_agent_mobile/core/network/errors/api_exception.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';
import 'package:test_agent_mobile/shared/runs/data/watched_runs_store.dart';
import 'package:test_agent_mobile/shared/runs/domain/entity/run_status.dart';
import 'package:test_agent_mobile/shared/runs/domain/repo/run_repo.dart';

/// Checks the runs the user started / watched and reports the ones that
/// finished while they were offline or away. Knows nothing about how that's
/// shown (the app decides: notification, banner…).
class FinishedRunsChecker {
  FinishedRunsChecker({
    required this.repo,
    required this.watched,
    required this.isOnline,
    required this.onFinished,
    this.onNeedsInput,
  });

  final RunRepo repo;
  final WatchedRunsStore watched;
  final Future<bool> Function() isOnline;
  final Future<void> Function(LatestRunModel run) onFinished;

  /// A watched run is paused waiting for the user's answer. Called once per
  /// question (per app session), not on every check.
  final Future<void> Function(LatestRunModel run)? onNeedsInput;

  final _askedAbout = <String>{};

  bool _checking = false;

  Future<void> check() async {
    if (_checking || watched.ids.isEmpty) return;
    _checking = true;
    try {
      if (!await isOnline()) return; // nothing new can be learned offline
      for (final id in watched.ids) {
        try {
          final run = await repo.getRun(id);
          if (run.effectiveStatus.isFinished) {
            watched.unwatch(id);
            await onFinished(run);
          } else if (run.waitingForInput == true &&
              run.inputRequest != null &&
              onNeedsInput != null) {
            final question =
                '$id|${run.inputRequest!.prompt}|'
                '${run.inputRequest!.target}';
            if (_askedAbout.add(question)) await onNeedsInput!(run);
          }
        } on ApiException catch (e) {
          // Deleted / not this account's: stop watching. Other errors
          // (network, server): try again next time.
          if (e.error.statusCode == 404 || e.error.statusCode == 403) {
            watched.unwatch(id);
          }
        }
      }
    } finally {
      _checking = false;
    }
  }
}
