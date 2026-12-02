import 'package:test_agent_mobile/core/network/errors/api_error_handler.dart';
import 'package:test_agent_mobile/core/network/api_result.dart';
import 'package:test_agent_mobile/features/dashboard/data/data_source/dashboard_api.dart';
import 'package:test_agent_mobile/features/dashboard/data/models/dashboard_status_model.dart';

abstract class DashboardRemoteDataSource {
  Future<ApiResult<DashboardStatusModel>> getDashboardStatus();
}

class DashboardRemoteDataSourceImpl extends DashboardRemoteDataSource {
  final DashboardApi apiService;

  DashboardRemoteDataSourceImpl({required this.apiService});

  @override
  Future<ApiResult<DashboardStatusModel>> getDashboardStatus() async {
    try {
      final response = await apiService.getDashboardStatus();
      return ApiResult.success(response);
    } catch (e) {
      return ApiResult.error(ApiErrorHandler.handle(e));
    }
  }
}
