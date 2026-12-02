import 'package:test_agent_mobile/core/data/network_with_cache.dart';
import 'package:test_agent_mobile/core/run/data/models/runs/latest_run_model.dart';
import 'package:test_agent_mobile/core/run/data/data_sources/run_local_data_source.dart';
import 'package:test_agent_mobile/core/run/data/data_sources/run_remote_data_source.dart';
import 'package:test_agent_mobile/core/run/domain/entity/runs_result.dart';
import 'package:test_agent_mobile/core/run/domain/repo/run_repo.dart';
import 'package:test_agent_mobile/core/services/connectivity_service.dart';

class RunRepoImpl extends RunRepo {
  final ConnectivityService connectivity;
  final RunLocalDataSource local;
  final RunRemoteDataSource remote;

  RunRepoImpl({
    required this.connectivity,
    required this.local,
    required this.remote,
  });

  @override
  Future<RunsResult> getRuns({int? limit, int offset = 0}) async {
    final result = await networkWithCache(
      connectivity: connectivity,
      fetch: () => remote.getRuns(limit: limit, offset: offset),
      save: local.cacheRuns, // upserts, so pages accumulate in the cache
      readCache: () => local.getPage(limit: limit, offset: offset),
      // An empty first page offline means "nothing cached"; an empty later
      // page just means "no more".
      hasData: (runs) => offset > 0 || runs.isNotEmpty,
    );
    return _toResult(result);
  }

  @override
  Future<RunsResult> getRunsByProjectId(String projectId) async {
    final result = await networkWithCache(
      connectivity: connectivity,
      fetch: () => remote.getRunsByProject(projectId),
      save: local.cacheRuns,
      readCache: () => local.getByProject(projectId),
      hasData: isNotEmptyList,
    );
    return _toResult(result);
  }

  RunsResult _toResult(CachedData<List<LatestRunModel>> result) => RunsResult(
    runs: result.data,
    source: result.fromCache ? RunsSource.cache : RunsSource.network,
  );
}
