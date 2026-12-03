import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_agent_mobile/features/notifications/data/repo_impl/mock_notifications_repo.dart';
import 'package:test_agent_mobile/features/notifications/data/welcome_notification.dart';

void main() {
  late SharedPreferences prefs;
  late MockNotificationsRepo repo;
  late List<RemoteMessage> tray;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    repo = MockNotificationsRepo();
    tray = [];
  });

  WelcomeNotification welcome() => WelcomeNotification(
    prefs: prefs,
    repo: repo,
    showInTray: (m) async => tray.add(m),
  );

  Future<int> welcomes() async => (await repo.getAll())
      .where((n) => n.title == WelcomeNotification.title)
      .length;

  test('first sign-in: bell entry and tray notification', () async {
    expect(await welcome().maybeSend('Sara@Example.com'), isTrue);
    expect(await welcomes(), 1);
    expect(tray.single.notification?.title, WelcomeNotification.title);
  });

  test('only once per account (case and spaces ignored)', () async {
    await welcome().maybeSend('sara@example.com');
    expect(await welcome().maybeSend(' SARA@example.com '), isFalse);
    expect(await welcomes(), 1);
    expect(tray, hasLength(1));
  });

  test('another account is welcomed too', () async {
    await welcome().maybeSend('sara@example.com');
    expect(await welcome().maybeSend('omar@example.com'), isTrue);
    expect(await welcomes(), 2);
  });

  test('the email itself is not stored', () async {
    await welcome().maybeSend('sara@example.com');
    expect(prefs.getKeys().any((k) => k.contains('sara')), isFalse);
  });

  test('a tray failure still keeps the bell entry', () async {
    final w = WelcomeNotification(
      prefs: prefs,
      repo: repo,
      showInTray: (_) async => throw Exception('no permission'),
    );
    expect(await w.maybeSend('sara@example.com'), isTrue);
    expect(await welcomes(), 1);
  });
}
