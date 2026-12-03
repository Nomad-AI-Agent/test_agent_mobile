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
}
