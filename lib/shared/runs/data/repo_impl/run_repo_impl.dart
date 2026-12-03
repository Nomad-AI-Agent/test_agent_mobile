import 'package:test_agent_mobile/core/network/errors/api_exception.dart';
import 'package:test_agent_mobile/shared/runs/data/data_sources/run_control_data_source.dart';
import 'package:test_agent_mobile/shared/runs/data/data_sources/run_stream_data_source.dart';
import 'package:test_agent_mobile/core/data/fetch_strategy.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';
import 'package:test_agent_mobile/shared/runs/data/data_sources/run_local_data_source.dart';
import 'package:test_agent_mobile/shared/runs/data/data_sources/run_remote_data_source.dart';
import 'package:test_agent_mobile/shared/runs/domain/entity/runs_result.dart';
import 'package:test_agent_mobile/shared/runs/domain/repo/run_repo.dart';

class RunRepoImpl extends RunRepo {
  final FetchStrategy strategy;
  final RunLocalDataSource local;
  final RunRemoteDataSource remote;
  final RunControlDataSource control;
  final RunStreamDataSource stream;

  RunRepoImpl({
    required this.strategy,
    required this.local,
    required this.remote,
    required this.control,
    required this.stream,
  });

  @override
  Future<RunsResult> getRuns({int? limit, int offset = 0}) async {
    final result = await strategy.load(
      FetchSource(
        fetch: () => remote.getRuns(limit: limit, offset: offset),
        save: local.cacheRuns, // upserts, so pages accumulate in the cache
        readCache: () => local.getPage(limit: limit, offset: offset),
        // An empty first page offline means "nothing cached"; an empty later
        // page just means "no more".
        hasData: (runs) => offset > 0 || runs.isNotEmpty,
      ),
    );
    return _toResult(result);
  }

  @override
  Future<RunsResult> getRunsByProjectId(String projectId) async {
    final result = await strategy.load(
      FetchSource(
        fetch: () => remote.getRunsByProject(projectId),
        save: local.cacheRuns,
        readCache: () => local.getByProject(projectId),
        hasData: isNotEmptyList,
      ),
    );
    return _toResult(result);
  }

  /// Fresh from the server, and saved on the device. When the network is
  /// unavailable, the saved copy is returned instead (so a run can be opened
  /// offline). "Not found" / "not yours" (404 / 403) are never answered from
  /// the cache, so a deleted run shows as unavailable.
  @override
  Future<LatestRunModel> getRun(String id) async {
    try {
      final run = await control.getRun(id);
      await local.cacheRuns([run]);
      return run;
    } on ApiException catch (e) {
      if (e.error.isNetworkError) {
        final cached = await local.getById(id);
        if (cached != null) return cached;
      }
      rethrow;
    }
  }

  @override
  Future<String> createRun({
    required String story,
    String? url,
    List<({String url, String? role})> targets = const [],
    String? projectId,
  }) => control.createRun(
    story: story,
    url: url,
    targets: targets,
    projectId: projectId,
  );

  @override
  Future<void> pauseRun(String id) => control.pause(id);

  @override
  Future<void> resumeRun(String id) => control.resume(id);

  @override
  Future<void> cancelRun(String id) => control.cancel(id);

  @override
  Future<void> submitRunInput(String id, String value) =>
      control.submitInput(id, value);

  @override
  Stream<Map<String, dynamic>> runEvents(String id) => stream.events(id);

  RunsResult _toResult(CachedData<List<LatestRunModel>> result) => RunsResult(
    runs: result.data,
    source: result.fromCache ? RunsSource.cache : RunsSource.network,
  );
}
