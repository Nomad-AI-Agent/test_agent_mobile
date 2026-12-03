import 'package:test_agent_mobile/core/storage/app_database.dart';
import 'package:test_agent_mobile/core/storage/daos/runs_dao.dart';
import 'package:test_agent_mobile/shared/runs/data/mapper/run_mapper.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';

abstract class RunLocalDataSource {
  Future<List<LatestRunModel>> getPage({int? limit, int offset = 0});
  Future<List<LatestRunModel>> getByProject(String projectId);
  Future<LatestRunModel?> getById(String id);
  Future<void> cacheRuns(List<LatestRunModel> runs);
}

class RunLocalDataSourceImpl implements RunLocalDataSource {
  final RunsDao dao;

  RunLocalDataSourceImpl({required this.dao});

  @override
  Future<List<LatestRunModel>> getPage({int? limit, int offset = 0}) async {
    final rows = await dao.getPage(limit: limit, offset: offset);
    return _toModels(rows);
  }

  @override
  Future<LatestRunModel?> getById(String id) async {
    final row = await dao.getById(id);
    if (row == null) return null;
    return (await _toModels([row])).single;
  }

  @override
  Future<List<LatestRunModel>> getByProject(String projectId) async {
    final rows = await dao.getByProject(projectId);
    return _toModels(rows);
  }

  /// 3 queries for any number of runs (runs, then all their targets and
  /// steps), instead of 2 extra queries per run.
  Future<List<LatestRunModel>> _toModels(List<Run> rows) async {
    final ids = [for (final r in rows) r.id];
    final targets = <String, List<RunTarget>>{};
    for (final t in await dao.getTargetsForRuns(ids)) {
      (targets[t.runId] ??= []).add(t);
    }
    final steps = <String, List<RunStep>>{};
    for (final s in await dao.getStepsForRuns(ids)) {
      (steps[s.runId] ??= []).add(s);
    }
    return [
      for (final row in rows)
        row.toModel(
          targetRows: targets[row.id] ?? const [],
          stepRows: steps[row.id] ?? const [],
        ),
    ];
  }

  @override
  Future<void> cacheRuns(List<LatestRunModel> runsList) async {
    for (final run in runsList) {
      await dao.upsertRunWithDetails(
        run: run.toRunsCompanion(),
        targets: run.toTargetCompanions(),
        steps: run.toStepCompanions(),
      );
    }
  }
}
