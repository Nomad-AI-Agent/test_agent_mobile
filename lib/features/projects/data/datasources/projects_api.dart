import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:test_agent_mobile/core/network/api_const.dart';
import 'package:test_agent_mobile/features/projects/data/models/project_model.dart';

part 'projects_api.g.dart';

/// Project endpoints.
// No baseUrl here: it comes from Dio at runtime (see dioProvider), so the
// generated client never bakes in a server address.
@RestApi()
abstract class ProjectsApi {
  factory ProjectsApi(Dio dio, {String baseUrl}) = _ProjectsApi;

  @GET(ApiConst.projects)
  Future<List<ProjectModel>> getProjects();

  @POST(ApiConst.projects)
  Future<void> createProject(@Body() Map<String, dynamic> body);

  @GET(ApiConst.projectById)
  Future<ProjectModel> getProject(@Path('id') String id);

  @DELETE(ApiConst.projectById)
  Future<void> deleteProject(@Path('id') String id);
}
