import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:test_agent_mobile/core/security/sensitive_text.dart';

/// Debug-only request log that never prints credentials: no Authorization
/// header, and passwords, tokens, one-time codes and answers to the agent's
/// questions are masked in bodies.
class SafeLogInterceptor extends Interceptor {
  SafeLogInterceptor({void Function(String line)? printer})
    : _print = printer ?? ((line) => log(line, name: 'http'));

  final void Function(String line) _print;

  /// Bodies of these requests are never printed (they *are* the secret).
  static final _secretBodyPaths = RegExp(r'/runs/[^/]+/input$|/auth/');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final body = _secretBodyPaths.hasMatch(options.path)
        ? (options.data == null ? null : '<hidden>')
        : SensitiveText.redact(options.data);
    _print(
      '--> ${options.method} ${options.uri}'
      '${body == null ? '' : '\n$body'}',
    );
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final data = response.data;
    _print(
      '<-- ${response.statusCode} ${response.requestOptions.uri}'
      '${data is ResponseBody || data == null ? '' : '\n${SensitiveText.redact(data)}'}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _print(
      '<-- ${err.response?.statusCode ?? err.type.name} '
      '${err.requestOptions.uri}\n${SensitiveText.redact(err.response?.data)}',
    );
    handler.next(err);
  }
}
