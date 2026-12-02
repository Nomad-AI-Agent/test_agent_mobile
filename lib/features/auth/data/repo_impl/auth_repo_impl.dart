// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'package:test_agent_mobile/core/auth/token_store.dart';
import 'package:test_agent_mobile/features/auth/data/datasource/auth_data_source.dart';
import 'package:test_agent_mobile/features/auth/data/models/login/login_request_model.dart';
import 'package:test_agent_mobile/features/auth/data/models/login/login_response_model.dart';
import 'package:test_agent_mobile/features/auth/data/models/register/register_request_model.dart';
import 'package:test_agent_mobile/features/auth/domain/repo/auth_repo.dart';

class AuthRepoImpl extends AuthRepo {
  final AuthDataSource authDataSource;
  final TokenStore tokenStore;

  AuthRepoImpl({required this.authDataSource, required this.tokenStore});

  @override
  Future<LoginResponseModel> login(LoginRequestModel body) async {
    final response = await authDataSource.login(body);
    await tokenStore.save(response.accessToken);
    return response;
  }

  @override
  Future<void> register(RegisterRequestModel body) async {
    return await authDataSource.register(body);
  }
}
