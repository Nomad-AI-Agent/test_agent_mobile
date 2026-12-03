import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/auth/session_provider.dart';
import 'package:test_agent_mobile/core/auth/token_store.dart';
import 'package:test_agent_mobile/core/network/api_const.dart';
import 'package:test_agent_mobile/core/network/auth_interceptor.dart';
import 'package:test_agent_mobile/core/network/safe_log_interceptor.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConst.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  dio.interceptors.add(
    AuthInterceptor(
      tokenStore: ref.watch(tokenStoreProvider),
      onSessionExpired: () => ref.read(sessionProvider.notifier).expired(),
    ),
  );

  // Request logging only in debug builds, and even then with passwords,
  // tokens, one-time codes and the Authorization header masked.
  if (kDebugMode) dio.interceptors.add(SafeLogInterceptor());

  return dio;
});
