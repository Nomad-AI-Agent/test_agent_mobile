import 'package:test_agent_mobile/core/run/data/models/runs/latest_run_model.dart';

/// Run counts for one project, counted like the website does.
class ProjectRunStats {
  final int total;
  final int passed;
  final int failed;
  final int inProgress;

  const ProjectRunStats({
    required this.total,
    required this.passed,
    required this.failed,
    required this.inProgress,
  });

  factory ProjectRunStats.fromRuns(List<LatestRunModel> runs) {
    var passed = 0, failed = 0, inProgress = 0;
    for (final run in runs) {
      if (run.canceled == true) continue;
      switch (run.overallStatus.toLowerCase()) {
        case 'pass':
          passed++;
        case 'fail':
          failed++;
        case 'pending' || 'running':
          inProgress++;
      }
    }
    return ProjectRunStats(
      total: runs.length,
      passed: passed,
      failed: failed,
      inProgress: inProgress,
    );
  }

  /// passed / (passed + failed), or null when nothing finished yet.
  double? get passRate {
    final finished = passed + failed;
    return finished == 0 ? null : passed / finished;
  }
}
