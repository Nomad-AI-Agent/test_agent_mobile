import 'package:test_agent_mobile/core/network/errors/api_error_handler.dart';
import 'package:test_agent_mobile/core/network/errors/api_exception.dart';
import 'package:test_agent_mobile/features/notifications/data/datasources/invitations_api.dart';
import 'package:test_agent_mobile/features/notifications/data/datasources/notifications_local_data_source.dart';
import 'package:test_agent_mobile/features/notifications/domain/entity/app_notification.dart';
import 'package:test_agent_mobile/features/notifications/domain/repo/notifications_repo.dart';

class NotificationsRepoImpl implements NotificationsRepo {
  NotificationsRepoImpl({required this.local, required this.invitations});

  final NotificationsLocalDataSource local;
  final InvitationsApi invitations;

  @override
  Future<List<AppNotification>> getAll() => local.getAll();

  @override
  Future<void> add(AppNotification notification) => local.add(notification);

  @override
  Future<void> markRead(String id) =>
      _update((n) => n.id == id && !n.read ? n.copyWith(read: true) : n);

  @override
  Future<void> markAllRead() =>
      _update((n) => n.read ? n : n.copyWith(read: true));

  @override
  Future<void> markUnread(Set<String> ids) =>
      _update((n) => ids.contains(n.id) ? n.copyWith(read: false) : n);

  @override
  Future<void> respondToInvitation(
    AppNotification invitation, {
    required bool accept,
  }) async {
    final id = invitation.invitationId;
    if (id == null) {
      throw StateError('This invitation has no id to answer.');
    }
    try {
      accept ? await invitations.accept(id) : await invitations.decline(id);
    } catch (e) {
      throw ApiException(ApiErrorHandler.handle(e));
    }
    await _update(
      (n) => n.id == invitation.id
          ? n.copyWith(
              read: true,
              invitationStatus: accept
                  ? InvitationStatus.accepted
                  : InvitationStatus.declined,
            )
          : n,
    );
  }

  Future<void> _update(AppNotification Function(AppNotification) change) =>
      local.update((items) => [for (final n in items) change(n)]);
}
