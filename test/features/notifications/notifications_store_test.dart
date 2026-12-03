import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_agent_mobile/features/notifications/data/datasources/notifications_local_data_source.dart';
import 'package:test_agent_mobile/features/notifications/domain/entity/app_notification.dart';

AppNotification note(String id, int minute) => AppNotification(
  id: id,
  type: NotificationType.general,
  title: id,
  body: '',
  createdAt: DateTime(2026, 12, 3, 10, minute),
);

Future<NotificationsLocalDataSource> store() async {
  SharedPreferences.setMockInitialValues({});
  return NotificationsLocalDataSource(await SharedPreferences.getInstance());
}

void main() {
  test('inbox messages are merged into the list, newest first', () async {
    final s = await store();
    await s.add(note('a', 1));
    await s.addToInbox(note('b', 3)); // e.g. from the background isolate
    await s.addToInbox(note('c', 2));

    final items = await s.getAll();
    expect(items.map((n) => n.id), ['b', 'c', 'a']);
    // Inbox keys are gone once merged.
    expect(
      s.prefs.getKeys().where(
        (k) => k.startsWith(NotificationsLocalDataSource.inboxPrefix),
      ),
      isEmpty,
    );
  });

  test('a message both in the list and the inbox appears once', () async {
    final s = await store();
    await s.add(note('a', 1));
    await s.addToInbox(note('a', 1));
    expect((await s.getAll()).length, 1);
  });

  test('concurrent writes in the app are not lost', () async {
    final s = await store();
    await Future.wait([for (var i = 0; i < 10; i++) s.add(note('n$i', i))]);
    expect((await s.getAll()).length, 10);
  });

  test('clear removes the list and any unmerged inbox entries', () async {
    final s = await store();
    await s.add(note('a', 1));
    await s.addToInbox(note('b', 2));
    await s.clear();
    expect(await s.getAll(), isEmpty);
  });
}
