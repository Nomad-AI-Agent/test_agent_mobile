import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test_agent_mobile/app/pending_deep_link.dart';
import 'package:test_agent_mobile/features/notifications/data/mapper/remote_message_mapper.dart';
import 'package:test_agent_mobile/features/notifications/data/push/local_notification_service.dart';
import 'package:test_agent_mobile/features/notifications/data/push/push_notification_service.dart';
import 'package:test_agent_mobile/features/notifications/domain/notification_deep_link.dart';

void main() {
  RemoteMessage push(Map<String, String> data) =>
      RemoteMessage(messageId: 'm1', data: data);

  test('a finished run opens that run', () {
    final n = push({
      'type': 'run_finished',
      'run_id': 'abc-123',
    }).toAppNotification();
    expect(deepLinkFor(n), '/run/abc-123');
  });

  test('an explicit link wins', () {
    final n = push({
      'type': 'run_finished',
      'run_id': 'abc',
      'link': '/projectDetails/p1',
    }).toAppNotification();
    expect(deepLinkFor(n), '/projectDetails/p1');
  });

  test('anything else opens the notifications list', () {
    expect(
      deepLinkFor(push({'type': 'invitation'}).toAppNotification()),
      '/notifications',
    );
    expect(
      deepLinkFor(push({'type': 'run_finished'}).toAppNotification()),
      '/notifications',
    );
    expect(
      deepLinkFor(push({'link': 'https://evil.example'}).toAppNotification()),
      '/notifications',
    );
  });

  test('a shown notification carries the run back when tapped', () {
    final message = push({'type': 'run_finished', 'run_id': 'abc-123'});
    final payload = LocalNotificationService.encodePayload(message);

    final tapped = PushNotificationService.notificationFromPayload(payload)!;

    // Same id as the stored notification, so it can be marked read.
    expect(tapped.id, 'run_finished:abc-123');
    expect(deepLinkFor(tapped), '/run/abc-123');
  });

  test('a broken payload is ignored', () {
    expect(PushNotificationService.notificationFromPayload('not json'), isNull);
    expect(PushNotificationService.notificationFromPayload(null), isNull);
  });

  test('only known destinations are accepted as links', () {
    String linkTo(String link) => deepLinkFor(
      push({'type': 'general', 'link': link}).toAppNotification(),
    );
    expect(linkTo('/run/abc'), '/run/abc');
    expect(linkTo('/run/abc?ref=push'), '/run/abc');
    expect(linkTo('/projectDetails/p1'), '/projectDetails/p1');
    expect(linkTo('/notifications'), '/notifications');
    // Not allowed → falls back to the notifications list.
    expect(linkTo('/splash'), '/notifications');
    expect(linkTo('/login'), '/notifications');
    expect(linkTo('/run'), '/notifications');
    expect(linkTo('/run/a/b'), '/notifications');
    expect(linkTo('/does-not-exist'), '/notifications');
  });

  test('a bad link still lets a finished run open', () {
    final n = push({
      'type': 'run_finished',
      'run_id': 'abc',
      'link': '/splash',
    }).toAppNotification();
    expect(deepLinkFor(n), '/run/abc');
  });

  group('PendingDeepLink', () {
    test('the latest tap replaces an older one', () {
      final pending = PendingDeepLink()
        ..set(target: '/run/old', notificationId: 'n1')
        ..set(target: '/run/new', notificationId: 'n2');
      expect(pending.value?.target, '/run/new');
      expect(pending.value?.notificationId, 'n2');
    });

    test('take hands it over once', () {
      final pending = PendingDeepLink()
        ..set(target: '/run/x', notificationId: 'n1');
      expect(pending.take()?.target, '/run/x');
      expect(pending.value, isNull);
      expect(pending.take(), isNull);
    });

    test('expiry right after opening brings the link back', () {
      var now = DateTime(2026, 12, 3, 10);
      final pending = PendingDeepLink(clock: () => now)
        ..set(target: '/run/x', notificationId: 'n1');
      pending.take(); // opened, then the run screen got a 401
      now = now.add(const Duration(seconds: 5));
      pending.onExpired();
      expect(pending.value?.target, '/run/x');
    });

    test('expiry long after opening does not', () {
      var now = DateTime(2026, 12, 3, 10);
      final pending = PendingDeepLink(clock: () => now)
        ..set(target: '/run/x', notificationId: 'n1');
      pending.take();
      now = now.add(const Duration(minutes: 10));
      pending.onExpired();
      expect(pending.value, isNull);
    });

    test('sign-out forgets even a recently opened link', () {
      final pending = PendingDeepLink()
        ..set(target: '/run/x', notificationId: 'n1');
      pending.take();
      pending.clear(); // signed out
      pending.onExpired();
      expect(pending.value, isNull);
    });

    test('clear drops it', () {
      final pending = PendingDeepLink()
        ..set(target: '/run/x', notificationId: 'n1')
        ..clear();
      expect(pending.value, isNull);
    });

    test('waits on splash, onboarding and sign-in screens', () {
      for (final path in ['/splash', '/onboarding', '/login', '/register']) {
        expect(PendingDeepLink.canOpenFrom(path), isFalse, reason: path);
      }
      expect(PendingDeepLink.canOpenFrom('/navigation'), isTrue);
      expect(PendingDeepLink.canOpenFrom('/run/abc'), isTrue);
    });
  });
}
