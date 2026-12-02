import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:test_agent_mobile/core/network/api_const.dart';
import 'package:test_agent_mobile/features/auth/data/models/login/login_response_model.dart';

part 'auth_api.g.dart';

/// Auth endpoints.
// No baseUrl here: it comes from Dio at runtime (see dioProvider), so the
// generated client never bakes in a server address.
@RestApi()
abstract class AuthApi {
  factory AuthApi(Dio dio, {String baseUrl}) = _AuthApi;

  @POST(ApiConst.login)
  Future<LoginResponseModel> login(@Body() Map<String, dynamic> body);

  @POST(ApiConst.register)
  Future<void> register(@Body() Map<String, dynamic> body);
}
