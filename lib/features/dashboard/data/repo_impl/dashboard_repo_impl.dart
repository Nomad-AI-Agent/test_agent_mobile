import 'package:test_agent_mobile/core/data/fetch_strategy.dart';
import 'package:test_agent_mobile/features/dashboard/data/data_source/dashboard_local_data_source.dart';
import 'package:test_agent_mobile/features/dashboard/data/data_source/dashboard_remote_data_source.dart';
import 'package:test_agent_mobile/features/dashboard/domain/entity/dashboard_result.dart';
import 'package:test_agent_mobile/features/dashboard/domain/repo/dashboard_repo.dart';

class DashboardRepoImpl extends DashboardRepo {
  final FetchStrategy strategy;
  final DashboardLocalDataSource dashboardLocalDataSource;
  final DashboardRemoteDataSource dashboardRemoteDataSource;

  DashboardRepoImpl({
    required this.strategy,
    required this.dashboardLocalDataSource,
    required this.dashboardRemoteDataSource,
  });

  @override
  Future<DashboardResult> getDashboardStatus() async {
    final result = await strategy.load(
      FetchSource(
        fetch: dashboardRemoteDataSource.getDashboardStatus,
        save: dashboardLocalDataSource.cacheStatus,
        readCache: dashboardLocalDataSource.getCached,
      ),
    );
    return DashboardResult(
      status: result.data,
      source: result.fromCache
          ? DashboardSource.cache
          : DashboardSource.network,
    );
  }
}
