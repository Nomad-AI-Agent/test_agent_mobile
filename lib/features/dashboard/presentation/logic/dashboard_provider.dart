import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/local_storage/shared_prefs_provider.dart';
import 'package:test_agent_mobile/core/network/connectivity_provider.dart';
import 'package:test_agent_mobile/core/di/network_providers.dart';
import 'package:test_agent_mobile/features/dashboard/data/data_source/dashboard_api.dart';
import 'package:test_agent_mobile/features/dashboard/data/data_source/dashboard_local_data_source.dart';
import 'package:test_agent_mobile/features/dashboard/data/data_source/dashboard_remote_data_source.dart';
import 'package:test_agent_mobile/features/dashboard/data/repo_impl/dashboard_repo_impl.dart';
import 'package:test_agent_mobile/features/dashboard/domain/use_case/get_dashboard_status_use_case.dart';

final dashboardRemoteDataSourceProvider =
    Provider<DashboardRemoteDataSourceImpl>((ref) {
      return DashboardRemoteDataSourceImpl(
        apiService: DashboardApi(ref.watch(dioProvider)),
      );
    });

final dashboardLocalDataSourceProvider = Provider<DashboardLocalDataSource>((
  ref,
) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return DashboardLocalDataSourceImpl(prefs: prefs);
});

final dashboardRepoProvider = Provider<DashboardRepoImpl>((ref) {
  return DashboardRepoImpl(
    connectivity: ref.watch(connectivityServiceProvider),
    dashboardLocalDataSource: ref.watch(dashboardLocalDataSourceProvider),
    dashboardRemoteDataSource: ref.watch(dashboardRemoteDataSourceProvider),
  );
});

final getDashboardStatusUseCaseProvider = Provider<GetDashboardStatusUseCase>((
  ref,
) {
  final repo = ref.watch(dashboardRepoProvider);
  return GetDashboardStatusUseCase(dashboardRepo: repo);
});
