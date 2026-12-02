import 'package:test_agent_mobile/shared/runs/data/data_sources/run_control_data_source.dart';
import 'package:test_agent_mobile/shared/runs/data/data_sources/run_stream_data_source.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/data/fetch_strategy.dart';
import 'package:test_agent_mobile/shared/runs/data/data_sources/run_local_data_source.dart';
import 'package:test_agent_mobile/shared/runs/data/data_sources/run_remote_data_source.dart';
import 'package:test_agent_mobile/shared/runs/domain/use_cases/get_runs_use_case.dart';
import 'package:test_agent_mobile/shared/runs/domain/use_cases/get_project_runs_use_case.dart';
import 'package:test_agent_mobile/core/auth/token_store.dart';
import 'package:test_agent_mobile/core/storage/database_provider.dart';
import 'package:test_agent_mobile/core/network/network_providers.dart';
import 'package:test_agent_mobile/shared/runs/data/data_sources/runs_api.dart';
import 'package:test_agent_mobile/shared/runs/data/repo_impl/run_repo_impl.dart';
import 'package:test_agent_mobile/shared/runs/domain/repo/run_repo.dart';

final runsApiProvider = Provider<RunsApi>(
  (ref) => RunsApi(ref.watch(dioProvider)),
);

final runRemoteDataSourceProvider = Provider<RunRemoteDataSource>((ref) {
  return RunRemoteDataSourceImpl(apiService: ref.watch(runsApiProvider));
});

final runLocalDataSourceProvider = Provider<RunLocalDataSource>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return RunLocalDataSourceImpl(dao: db.runsDao);
});

final runRepoProvider = Provider<RunRepo>((ref) {
  return RunRepoImpl(
    strategy: ref.watch(networkFirstStrategyProvider),
    local: ref.watch(runLocalDataSourceProvider),
    remote: ref.watch(runRemoteDataSourceProvider),
    control: ref.watch(runControlDataSourceProvider),
    stream: ref.watch(runStreamDataSourceProvider),
  );
});

final getRunsByProjectIdProvider = Provider<GetProjectRunsUseCase>((ref) {
  return GetProjectRunsUseCase(runRepo: ref.watch(runRepoProvider));
});

final getRunsUseCaseProvider = Provider<GetRunsUseCase>((ref) {
  return GetRunsUseCase(runRepo: ref.watch(runRepoProvider));
});

final runControlDataSourceProvider = Provider<RunControlDataSource>((ref) {
  return RunControlDataSource(api: ref.watch(runsApiProvider));
});

final runStreamDataSourceProvider = Provider<RunStreamDataSource>((ref) {
  return RunStreamDataSource(tokenStore: ref.watch(tokenStoreProvider));
});
