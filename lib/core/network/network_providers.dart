import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/auth/session_provider.dart';
import 'package:test_agent_mobile/core/auth/token_store.dart';
import 'package:test_agent_mobile/core/network/api_const.dart';
import 'package:test_agent_mobile/core/network/auth_interceptor.dart';
import 'package:test_agent_mobile/core/network/safe_log_interceptor.dart';

/// What protects every request to the server, on every client: the token
/// and session-expiry handling (and anything added later, e.g. certificate
/// pinning). Both [dioProvider] and [streamDioProvider] go through here.
void _secure(Dio dio, Ref ref) {
  dio.interceptors.add(
    AuthInterceptor(
      tokenStore: ref.watch(tokenStoreProvider),
      onSessionExpired: () => ref.read(sessionProvider.notifier).expired(),
    ),
  );
}

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConst.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
  _secure(dio, ref);

  // Request logging only in debug builds, and even then with passwords,
  // tokens, one-time codes and the Authorization header masked.
  if (kDebugMode) dio.interceptors.add(SafeLogInterceptor());

  return dio;
});

/// Client for long-lived streams (a run's live events): no receive timeout,
/// since the stream stays open for the whole run, and no body logging.
final streamDioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      responseType: ResponseType.stream,
    ),
  );
  _secure(dio, ref);
  return dio;
});
