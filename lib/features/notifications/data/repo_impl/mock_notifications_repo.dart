import 'package:test_agent_mobile/features/notifications/domain/entity/app_notification.dart';
import 'package:test_agent_mobile/features/notifications/domain/repo/notifications_repo.dart';

/// In-memory sample notifications for designing and demoing the bell and the
/// Notifications screen without a backend. Enabled by default in debug builds
/// (see `useMockNotifications`); never used in release builds.
class MockNotificationsRepo implements NotificationsRepo {
  MockNotificationsRepo({DateTime? now})
    : _items = _samples(now ?? DateTime.now());

  final List<AppNotification> _items;

  /// Simulated network time for Accept / Decline.
  static const _latency = Duration(milliseconds: 700);

  @override
  Future<List<AppNotification>> getAll() async {
    final sorted = [..._items]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  @override
  Future<void> add(AppNotification notification) async {
    _items
      ..removeWhere((n) => n.id == notification.id)
      ..add(notification);
  }

  @override
  Future<void> markRead(String id) async =>
      _update(id, (n) => n.copyWith(read: true));

  @override
  Future<void> markAllRead() async {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(read: true);
    }
  }

  @override
  Future<void> markUnread(Set<String> ids) async {
    for (var i = 0; i < _items.length; i++) {
      if (ids.contains(_items[i].id)) {
        _items[i] = _items[i].copyWith(read: false);
      }
    }
  }

  @override
  Future<void> respondToInvitation(
    AppNotification invitation, {
    required bool accept,
  }) async {
    await Future<void>.delayed(_latency);
    _update(
      invitation.id,
      (n) => n.copyWith(
        read: true,
        invitationStatus: accept
            ? InvitationStatus.accepted
            : InvitationStatus.declined,
      ),
    );
  }

  void _update(String id, AppNotification Function(AppNotification) change) {
    final i = _items.indexWhere((n) => n.id == id);
    if (i != -1) _items[i] = change(_items[i]);
  }

  static List<AppNotification> _samples(DateTime now) => [
    AppNotification(
      id: 'mock-1',
      type: NotificationType.invitation,
      title: 'Project invitation',
      body: 'Sara Ahmed invited you to Checkout Revamp.',
      createdAt: now.subtract(const Duration(minutes: 2)),
      invitationId: 'mock-inv-1',
      projectName: 'Checkout Revamp',
      inviterName: 'Sara Ahmed',
      invitationStatus: InvitationStatus.pending,
    ),
    AppNotification(
      id: 'mock-2',
      type: NotificationType.runFinished,
      title: 'Run passed',
      body: 'Login & sign-up · 12 steps passed in 1m 08s.',
      createdAt: now.subtract(const Duration(minutes: 18)),
    ),
    AppNotification(
      id: 'mock-3',
      type: NotificationType.runFinished,
      title: 'Run failed',
      body:
          'Search results · failed at step 4: "No results" message not shown.',
      createdAt: now.subtract(const Duration(hours: 1, minutes: 5)),
    ),
    AppNotification(
      id: 'mock-4',
      type: NotificationType.invitation,
      title: 'Project invitation',
      body: 'Omar Khaled invited you to Admin Dashboard.',
      createdAt: now.subtract(const Duration(hours: 3)),
      invitationId: 'mock-inv-2',
      projectName: 'Admin Dashboard',
      inviterName: 'Omar Khaled',
      invitationStatus: InvitationStatus.pending,
    ),
    AppNotification(
      id: 'mock-5',
      type: NotificationType.runFinished,
      title: 'Run passed',
      body: 'Checkout flow · 9 steps passed in 2m 14s.',
      createdAt: now.subtract(const Duration(days: 1, hours: 2)),
      read: true,
    ),
    AppNotification(
      id: 'mock-6',
      type: NotificationType.general,
      title: 'New: pause and resume runs',
      body:
          'You can now pause a live run and pick it up later from the same step.',
      createdAt: now.subtract(const Duration(days: 2)),
      read: true,
    ),
    AppNotification(
      id: 'mock-7',
      type: NotificationType.invitation,
      title: 'Project invitation',
      body: 'Lina Hassan invited you to Mobile Onboarding.',
      createdAt: now.subtract(const Duration(days: 3)),
      invitationId: 'mock-inv-3',
      projectName: 'Mobile Onboarding',
      inviterName: 'Lina Hassan',
      invitationStatus: InvitationStatus.accepted,
      read: true,
    ),
    AppNotification(
      id: 'mock-8',
      type: NotificationType.invitation,
      title: 'Project invitation',
      body: 'Youssef Ali invited you to Legacy Billing.',
      createdAt: now.subtract(const Duration(days: 5)),
      invitationId: 'mock-inv-4',
      projectName: 'Legacy Billing',
      inviterName: 'Youssef Ali',
      invitationStatus: InvitationStatus.declined,
      read: true,
    ),
  ];
}
