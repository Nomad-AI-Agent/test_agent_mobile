import 'package:test_agent_mobile/core/run/domain/entity/runs_result.dart';

abstract class RunRepo {
  /// One page of runs, newest first. [limit] null = all runs.
  Future<RunsResult> getRuns({int? limit, int offset = 0});
  Future<RunsResult> getRunsByProjectId(String projectId);
}
