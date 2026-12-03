import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test_agent_mobile/core/network/safe_log_interceptor.dart';
import 'package:test_agent_mobile/core/security/sensitive_text.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/run_input_request_model.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/run_step_model.dart';

const mask = SensitiveText.mask;

void main() {
  group('detection', () {
    test('passwords, PINs and card data are secrets', () {
      for (final t in [
        'Enter your password',
        'input[type="password"]',
        'Your PIN',
        'CVV',
        'Card number',
        'API key',
      ]) {
        expect(SensitiveText.isSecret(t), isTrue, reason: t);
      }
      expect(SensitiveText.isSecret('Search for shoes'), isFalse);
      expect(SensitiveText.isSecret('spinning wheel'), isFalse);
    });

    test('one-time codes', () {
      for (final t in [
        'Enter the OTP',
        'One-time code',
        'Verification code sent by SMS',
        '2FA code',
        'Two-factor authentication',
      ]) {
        expect(SensitiveText.isOneTimeCode(t), isTrue, reason: t);
      }
      expect(SensitiveText.isOneTimeCode('Promo code'), isFalse);
      expect(SensitiveText.isOneTimeCode('Zip code'), isFalse);
    });
  });

  group('steps', () {
    RunStepModel step(Map<String, dynamic> json) => RunStepModel.fromJson(json);

    test('a typed password is masked, also inside the description', () {
      final s = step({
        'action': 'type',
        'target': '#password',
        'description': "Typed 'hunter2' into the password field",
        'value': 'hunter2',
      });
      expect(s.value, mask);
      expect(s.description, "Typed '$mask' into the password field");
    });

    test('a typed OTP is masked', () {
      final s = step({
        'action': 'type',
        'description': 'Enter the verification code',
        'value': 482913,
      });
      expect(s.value, mask);
    });

    test('ordinary values are kept', () {
      final s = step({
        'action': 'type',
        'target': '#search',
        'description': 'Search for shoes',
        'value': 'shoes',
      });
      expect(s.value, 'shoes');
    });
  });

  group('input questions', () {
    RunInputRequestModel ask(String prompt) =>
        RunInputRequestModel(prompt: prompt);

    test('OTP gets the code keyboard, password stays secret', () {
      expect(ask('Enter the OTP sent to your phone').isOneTimeCode, isTrue);
      expect(ask('Enter the OTP sent to your phone').isSecret, isFalse);
      expect(ask('Enter your password').isSecret, isTrue);
      expect(ask('Enter your password').isOneTimeCode, isFalse);
      expect(ask('Search term').isSensitive, isFalse);
    });
  });

  group('debug log', () {
    late List<String> lines;
    late Dio dio;

    setUp(() {
      lines = [];
      dio = Dio(BaseOptions(baseUrl: 'https://api.test/api'))
        ..interceptors.add(SafeLogInterceptor(printer: lines.add))
        ..httpClientAdapter = _Echo();
    });

    test('login: no password, no token, no Authorization', () async {
      await dio.post<void>(
        '/auth/login',
        data: {'login': 'a@b.c', 'password': 'hunter2'},
        options: Options(headers: {'Authorization': 'Bearer secret-token'}),
      );
      final all = lines.join('\n');
      expect(all, isNot(contains('hunter2')));
      expect(all, isNot(contains('secret-token')));
    });

    test('answers to the agent are never printed', () async {
      await dio.post<void>('/runs/r1/input', data: {'value': '482913'});
      expect(lines.join('\n'), isNot(contains('482913')));
    });
  });
}

/// Answers every request with its own body plus a token.
class _Echo implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    '{"access_token":"secret-token","token_type":"bearer"}',
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}
