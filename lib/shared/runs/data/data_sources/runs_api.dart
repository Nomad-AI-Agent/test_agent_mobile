import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:test_agent_mobile/core/network/api_const.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/create_run_response_model.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';

part 'runs_api.g.dart';

/// Run endpoints (shared by several features, so it lives in core).
// No baseUrl here: it comes from Dio at runtime (see dioProvider), so the
// generated client never bakes in a server address.
@RestApi()
abstract class RunsApi {
  factory RunsApi(Dio dio, {String baseUrl}) = _RunsApi;

  @GET(ApiConst.runs)
  Future<List<LatestRunModel>> getRuns({
    @Query('project_id') String? projectId,
    @Query('limit') int? limit,
    @Query('offset') int? offset,
  });

  @POST(ApiConst.runs)
  Future<CreateRunResponseModel> createRun(@Body() Map<String, dynamic> body);

  @GET(ApiConst.runById)
  Future<LatestRunModel> getRun(@Path('id') String id);

  @POST(ApiConst.runCancel)
  Future<void> cancelRun(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @POST(ApiConst.runPause)
  Future<void> pauseRun(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @POST(ApiConst.runResume)
  Future<void> resumeRun(@Path('id') String id);

  /// Answers the agent's pending input request (empty value = skip).
  @POST(ApiConst.runInput)
  Future<void> submitInput(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );
}
