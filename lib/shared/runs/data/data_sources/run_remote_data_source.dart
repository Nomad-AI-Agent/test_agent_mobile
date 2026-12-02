import 'package:test_agent_mobile/core/network/errors/api_error_handler.dart';
import 'package:test_agent_mobile/core/network/api_result.dart';
import 'package:test_agent_mobile/shared/runs/data/data_sources/runs_api.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';

abstract class RunRemoteDataSource {
  /// Newest first. [limit] null = all runs.
  Future<ApiResult<List<LatestRunModel>>> getRuns({int? limit, int? offset});
  Future<ApiResult<List<LatestRunModel>>> getRunsByProject(String projectId);
}

class RunRemoteDataSourceImpl extends RunRemoteDataSource {
  final RunsApi apiService;

  RunRemoteDataSourceImpl({required this.apiService});

  @override
  Future<ApiResult<List<LatestRunModel>>> getRuns({int? limit, int? offset}) =>
      _guard(() => apiService.getRuns(limit: limit, offset: offset));

  @override
  Future<ApiResult<List<LatestRunModel>>> getRunsByProject(String projectId) =>
      _guard(() => apiService.getRuns(projectId: projectId));

  Future<ApiResult<T>> _guard<T>(Future<T> Function() request) async {
    try {
      return ApiResult.success(await request());
    } catch (e) {
      return ApiResult.error(ApiErrorHandler.handle(e));
    }
  }
}
