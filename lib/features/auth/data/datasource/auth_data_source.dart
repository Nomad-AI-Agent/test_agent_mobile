import 'package:test_agent_mobile/core/network/errors/api_error_handler.dart';
import 'package:test_agent_mobile/core/network/errors/api_exception.dart';
import 'package:test_agent_mobile/features/auth/data/datasource/auth_api.dart';
import 'package:test_agent_mobile/features/auth/data/models/login/login_request_model.dart';
import 'package:test_agent_mobile/features/auth/data/models/login/login_response_model.dart';
import 'package:test_agent_mobile/features/auth/data/models/register/register_request_model.dart';

abstract class AuthDataSource {
  Future<LoginResponseModel> login(LoginRequestModel body);
  Future<void> register(RegisterRequestModel body);
}

class AuthDataSourceImpl implements AuthDataSource {
  final AuthApi apiService;

  AuthDataSourceImpl({required this.apiService});

  @override
  Future<LoginResponseModel> login(LoginRequestModel body) =>
      _guard(() => apiService.login(body.toJson()));

  @override
  Future<void> register(RegisterRequestModel body) =>
      _guard(() => apiService.register(body.toJson()));

  /// Turns network/server failures into an [ApiException] whose message is
  /// the server's own reason (e.g. "Email already registered").
  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } catch (e) {
      throw ApiException(ApiErrorHandler.handle(e));
    }
  }
}
