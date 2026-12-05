import 'package:flutter_test/flutter_test.dart';
import 'package:test_agent_mobile/core/network/api_const.dart';
import 'package:test_agent_mobile/core/network/api_urls.dart';

void main() {
  final root = ApiConst.serverRoot;

  test('ids are encoded, so they cannot change the path', () {
    expect(ApiUrls.runStream('r1'), '${ApiConst.baseUrl}/runs/r1/stream');
    expect(ApiUrls.video('a/../b'), '$root/video/a%2F..%2Fb');
  });

  test('screenshots: file names from our server', () {
    expect(
      ApiUrls.screenshot('r1', 'step 1.png'),
      '$root/screenshot/r1/step%201.png',
    );
    expect(ApiUrls.screenshot('r1', '../secret.png'), isNull);
    expect(ApiUrls.screenshot('r1', ''), isNull);
  });

  test('screenshots: full URLs only on our own server', () {
    final own = '$root/screenshot/r1/a.png';
    expect(ApiUrls.screenshot('r1', own), own);
    expect(ApiUrls.screenshot('r1', 'https://evil.example/a.png'), isNull);
    // Same host over plain http is not "our server".
    expect(
      ApiUrls.screenshot('r1', own.replaceFirst('https://', 'http://')),
      isNull,
    );
  });
}
