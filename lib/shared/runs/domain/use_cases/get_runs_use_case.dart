import 'package:test_agent_mobile/shared/runs/domain/entity/runs_result.dart';
import 'package:test_agent_mobile/shared/runs/domain/repo/run_repo.dart';

class GetRunsUseCase {
  final RunRepo runRepo;

  GetRunsUseCase({required this.runRepo});

  /// Newest first. [limit] null = all runs.
  Future<RunsResult> execute({int? limit, int offset = 0}) =>
      runRepo.getRuns(limit: limit, offset: offset);
}
