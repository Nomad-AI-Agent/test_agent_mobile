import 'package:dio/dio.dart';
import 'package:test_agent_mobile/core/auth/token_store.dart';

/// Adds the Bearer token to every request, and ends the session when the
/// server answers 401 to an authenticated request (expired / revoked token).
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.tokenStore, required this.onSessionExpired});

  final TokenStore tokenStore;
  final void Function() onSessionExpired;

  static const _authPaths = ['/auth/login', '/auth/register'];

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await tokenStore.read();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final isAuthCall = _authPaths.any(options.path.contains);
    final hadToken = options.headers.containsKey('Authorization');
    if (err.response?.statusCode == 401 && hadToken && !isAuthCall) {
      // Only the first 401 clears a token, so this fires once per session.
      if (await tokenStore.clear()) onSessionExpired();
    }
    handler.next(err);
  }
}
