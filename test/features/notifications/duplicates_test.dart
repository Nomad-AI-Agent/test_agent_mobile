import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_agent_mobile/app/pending_deep_link.dart';
import 'package:test_agent_mobile/features/notifications/data/datasources/notifications_local_data_source.dart';
import 'package:test_agent_mobile/features/notifications/data/mapper/remote_message_mapper.dart';
import 'package:test_agent_mobile/features/notifications/data/push/local_notification_service.dart';
import 'package:test_agent_mobile/features/notifications/domain/entity/app_notification.dart';

RemoteMessage push(String messageId, Map<String, String> data) =>
    RemoteMessage(messageId: messageId, data: data);

Future<NotificationsLocalDataSource> store() async {
  SharedPreferences.setMockInitialValues({});
  return NotificationsLocalDataSource(await SharedPreferences.getInstance());
}

void main() {
  group('same event sent twice (different message ids)', () {
    test('a run result gets one id', () {
      final a = push('m1', {'type': 'run_finished', 'run_id': 'r1'});
      final b = push('m2', {'type': 'run_finished', 'run_id': 'r1'});
      expect(a.stableNotificationId, b.stableNotificationId);
    });

    test("the server's notification_id wins", () {
      final a = push('m1', {
        'notification_id': 'n-9',
        'type': 'run_finished',
        'run_id': 'r1',
      });
      expect(a.stableNotificationId, 'n-9');
    });

    test('different runs stay different', () {
      final a = push('m1', {'type': 'run_finished', 'run_id': 'r1'});
      final b = push('m2', {'type': 'run_finished', 'run_id': 'r2'});
      expect(a.stableNotificationId, isNot(b.stableNotificationId));
    });

    test('general messages without ids fall back to the message id', () {
      expect(push('m1', {}).stableNotificationId, 'm1');
    });

    test('it gets the same tray slot, so it replaces instead of stacking', () {
      final a = push('m1', {'type': 'run_finished', 'run_id': 'r1'});
      final b = push('m2', {'type': 'run_finished', 'run_id': 'r1'});
      expect(
        LocalNotificationService.trayIdFor(a.stableNotificationId),
        LocalNotificationService.trayIdFor(b.stableNotificationId),
      );
      // A valid Android notification id (positive 32-bit int).
      final id = LocalNotificationService.trayIdFor('anything');
      expect(id, inInclusiveRange(0, 0x7fffffff));
    });
  });

  group('store', () {
    test('a repeated push is stored once', () async {
      final s = await store();
      final first = push('m1', {'type': 'run_finished', 'run_id': 'r1'});
      final again = push('m2', {'type': 'run_finished', 'run_id': 'r1'});
      await s.addToInbox(first.toAppNotification());
      await s.addToInbox(again.toAppNotification());
      await s.add(again.toAppNotification());
      expect((await s.getAll()).length, 1);
    });

    test('a repeated invitation does not reset the answer', () async {
      final s = await store();
      final message = push('m1', {'type': 'invitation', 'invitation_id': 'i1'});
      await s.add(message.toAppNotification());
      await s.update(
        (items) => [
          for (final n in items)
            n.copyWith(read: true, invitationStatus: InvitationStatus.accepted),
        ],
      );

      await s.add(
        push('m2', {
          'type': 'invitation',
          'invitation_id': 'i1',
        }).toAppNotification(),
      );

      final saved = (await s.getAll()).single;
      expect(saved.invitationStatus, InvitationStatus.accepted);
      expect(saved.read, isTrue);
    });
  });

  group('taps', () {
    test('the same notification tapped again right away is ignored', () {
      var now = DateTime(2026, 12, 3, 10);
      final pending = PendingDeepLink(clock: () => now);
      expect(pending.set(target: '/run/r1', notificationId: 'n1'), isTrue);
      pending.take(); // opened
      now = now.add(const Duration(seconds: 2));
      expect(pending.set(target: '/run/r1', notificationId: 'n1'), isFalse);
      expect(pending.value, isNull);
    });

    test('it opens again later, and other notifications are not blocked', () {
      var now = DateTime(2026, 12, 3, 10);
      final pending = PendingDeepLink(clock: () => now);
      pending.set(target: '/run/r1', notificationId: 'n1');
      pending.take();
      expect(pending.set(target: '/run/r2', notificationId: 'n2'), isTrue);
      pending.take();
      now = now.add(const Duration(minutes: 1));
      expect(pending.set(target: '/run/r2', notificationId: 'n2'), isTrue);
    });
  });
}
