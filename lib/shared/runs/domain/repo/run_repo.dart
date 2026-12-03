import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';
import 'package:test_agent_mobile/shared/runs/domain/entity/runs_result.dart';

/// Facade over everything about runs: listing (with offline cache), loading,
/// starting, controlling and following a run live. Presentation code depends
/// only on this interface.
abstract class RunRepo {
  /// One page of runs, newest first. [limit] null = all runs.
  Future<RunsResult> getRuns({int? limit, int offset = 0});
  Future<RunsResult> getRunsByProjectId(String projectId);

  /// One run, fresh from the server.
  Future<LatestRunModel> getRun(String id);

  /// Starts a run (either [url] or [targets]); returns its id.
  Future<String> createRun({
    required String story,
    String? url,
    List<({String url, String? role})> targets = const [],
    String? projectId,
  });

  Future<void> pauseRun(String id);
  Future<void> resumeRun(String id);
  Future<void> cancelRun(String id);

  /// Answers the agent's pending input request. An empty [value] tells the
  /// agent to skip it and carry on.
  Future<void> submitRunInput(String id, String value);

  /// Live events (`step`, `paused`, `finished`, …). Cancel to disconnect.
  Stream<Map<String, dynamic>> runEvents(String id);
}
