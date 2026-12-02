import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:test_agent_mobile/core/network/api_const.dart';
import 'package:test_agent_mobile/features/dashboard/data/models/dashboard_status_model.dart';

part 'dashboard_api.g.dart';

/// Dashboard endpoints.
// No baseUrl here: it comes from Dio at runtime (see dioProvider), so the
// generated client never bakes in a server address.
@RestApi()
abstract class DashboardApi {
  factory DashboardApi(Dio dio, {String baseUrl}) = _DashboardApi;

  @GET(ApiConst.dashboardStatus)
  Future<DashboardStatusModel> getDashboardStatus();
}
