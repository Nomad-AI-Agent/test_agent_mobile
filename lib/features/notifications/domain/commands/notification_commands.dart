import 'package:test_agent_mobile/core/data/command/app_command.dart';
import 'package:test_agent_mobile/features/notifications/domain/entity/app_notification.dart';
import 'package:test_agent_mobile/features/notifications/domain/repo/notifications_repo.dart';

/// Accepts or declines a project invitation.
class RespondToInvitationCommand extends AppCommand<void> {
  const RespondToInvitationCommand(
    this._repo,
    this.invitation, {
    required this.accept,
  });

  final NotificationsRepo _repo;
  final AppNotification invitation;
  final bool accept;

  /// Key of the accept / decline command for [invitation].
  static String keyFor(AppNotification invitation, {required bool accept}) =>
      '${accept ? 'accept' : 'decline'}_invitation:${invitation.id}';

  @override
  String get key => keyFor(invitation, accept: accept);

  @override
  String get failureMessage =>
      "Couldn't answer the invitation. Please try again.";

  @override
  String get successMessage {
    final project = invitation.projectName;
    return accept
        ? (project == null ? 'Invitation accepted' : 'You joined $project')
        : 'Invitation declined';
  }

  @override
  Future<void> execute() =>
      _repo.respondToInvitation(invitation, accept: accept);
}

/// Marks every notification as read; Undo marks exactly the ones that were
/// unread as unread again.
class MarkAllReadCommand extends UndoableCommand<void> {
  MarkAllReadCommand(this._repo, {this.onChanged});

  final NotificationsRepo _repo;

  /// Called after the change and after Undo (e.g. to reload the list).
  final Future<void> Function()? onChanged;
  Set<String> _wasUnread = const {};

  static const keyValue = 'mark_all_notifications_read';

  @override
  String get key => keyValue;

  @override
  String get failureMessage => "Couldn't mark notifications as read.";

  /// Read state is stored on the device.
  @override
  bool get requiresNetwork => false;

  @override
  String get successMessage => _wasUnread.length == 1
      ? 'Marked 1 notification as read'
      : 'Marked ${_wasUnread.length} notifications as read';

  @override
  Future<void> execute() async {
    _wasUnread = {
      for (final n in await _repo.getAll())
        if (!n.read) n.id,
    };
    await _repo.markAllRead();
    await onChanged?.call();
  }

  @override
  Future<void> undo() async {
    await _repo.markUnread(_wasUnread);
    await onChanged?.call();
  }
}
