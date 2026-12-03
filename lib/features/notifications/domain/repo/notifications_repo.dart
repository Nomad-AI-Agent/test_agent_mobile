import 'package:test_agent_mobile/features/notifications/domain/entity/app_notification.dart';

/// Source of the user's notifications. Today it's the push messages this
/// device received; a server-backed implementation can replace it later
/// without touching the UI.
abstract class NotificationsRepo {
  /// Newest first.
  Future<List<AppNotification>> getAll();

  Future<void> add(AppNotification notification);

  Future<void> markRead(String id);

  Future<void> markAllRead();

  /// Marks these as unread again (undo of "mark all read").
  Future<void> markUnread(Set<String> ids);

  /// Accepts or declines an invitation on the server, then records the answer.
  Future<void> respondToInvitation(
    AppNotification invitation, {
    required bool accept,
  });
}
