import 'package:flutter_test/flutter_test.dart';
import 'package:test_agent_mobile/features/run/presentation/logic/run_form_notifier.dart';

void main() {
  test('accepts real web addresses', () {
    for (final url in [
      'https://your-app.com',
      'http://staging.example.co.uk/login?next=/home',
      'https://localhost',
      'http://localhost:3000/path',
      'https://192.168.1.10:8080',
    ]) {
      expect(RunFormNotifier.isValidWebUrl(url), isTrue, reason: url);
    }
  });

  test('rejects typos and non-web addresses', () {
    for (final url in [
      'https://abc',
      'https://my app.com',
      'ftp://example.com',
      'https://',
      'https://example..com',
      'example.com', // no scheme (the form adds https:// before checking)
    ]) {
      expect(RunFormNotifier.isValidWebUrl(url), isFalse, reason: url);
    }
  });

  test('only public addresses: the agent runs on our servers', () {
    for (final url in [
      'https://your-app.com',
      'https://8.8.8.8',
      'https://172.32.0.1', // just outside the private 172.16/12 range
    ]) {
      expect(RunFormNotifier.isPublicUrl(url), isTrue, reason: url);
    }
    for (final url in [
      'http://localhost:3000',
      'http://app.localhost',
      'http://printer.local',
      'http://127.0.0.1',
      'http://10.0.0.5',
      'http://172.16.4.2',
      'http://192.168.1.10:8080',
      'http://169.254.1.1',
      'http://100.64.0.1',
    ]) {
      expect(RunFormNotifier.isPublicUrl(url), isFalse, reason: url);
    }
  });
}
