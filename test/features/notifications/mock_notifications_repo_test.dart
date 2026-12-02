import 'package:flutter_test/flutter_test.dart';
import 'package:test_agent_mobile/features/notifications/data/repo_impl/mock_notifications_repo.dart';
import 'package:test_agent_mobile/features/notifications/domain/entity/app_notification.dart';

void main() {
  test('samples cover every state, newest first', () async {
    final items = await MockNotificationsRepo().getAll();

    expect(items.length, greaterThanOrEqualTo(3));
    for (var i = 1; i < items.length; i++) {
      expect(items[i - 1].createdAt.isAfter(items[i].createdAt), isTrue);
    }
    expect(items.any((n) => n.isPendingInvitation), isTrue);
    expect(
      items.any((n) => n.invitationStatus == InvitationStatus.accepted),
      isTrue,
    );
    expect(
      items.any((n) => n.invitationStatus == InvitationStatus.declined),
      isTrue,
    );
    expect(items.any((n) => !n.read), isTrue);
    expect(items.any((n) => n.read), isTrue);
  });

  test('accepting a pending invitation succeeds', () async {
    final repo = MockNotificationsRepo();
    final pending = (await repo.getAll()).firstWhere(
      (n) => n.isPendingInvitation,
    );

    await repo.respondToInvitation(pending, accept: true);

    final updated = (await repo.getAll()).firstWhere((n) => n.id == pending.id);
    expect(updated.invitationStatus, InvitationStatus.accepted);
    expect(updated.read, isTrue);
  });
}
