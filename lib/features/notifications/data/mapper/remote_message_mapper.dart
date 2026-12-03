import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:test_agent_mobile/features/notifications/domain/entity/app_notification.dart';

/// Expected `data` keys (see README "Notifications"):
/// * `type`: `run_finished` | `invitation` | anything else (general)
/// * `notification_id` (recommended): the server's id for this notification
/// * run_finished: `run_id`; invitation: `invitation_id`, `project_name`,
///   `inviter_name`; optional `link`: in-app path to open on tap
extension RemoteMessageToNotification on RemoteMessage {
  /// One id per real-world event, so the same event sent twice (a retry,
  /// two servers) is recognised as a duplicate even with a different
  /// message id: the server's `notification_id`, else the run / invitation
  /// it's about, else Firebase's message id.
  String get stableNotificationId {
    String? value(String key) {
      final v = data[key];
      return v is String && v.isNotEmpty ? v : null;
    }

    final type = NotificationType.parse(value('type'));
    final runId = value('run_id');
    final invitationId = value('invitation_id');
    return value('notification_id') ??
        (type == NotificationType.runFinished && runId != null
            ? 'run_finished:$runId'
            : null) ??
        (type == NotificationType.invitation && invitationId != null
            ? 'invitation:$invitationId'
            : null) ??
        messageId ??
        '${DateTime.now().microsecondsSinceEpoch}-${notification?.title}';
  }

  AppNotification toAppNotification() {
    final type = NotificationType.parse(data['type'] as String?);
    final projectName = data['project_name'] as String?;
    final inviterName = data['inviter_name'] as String?;
    return AppNotification(
      id: stableNotificationId,
      type: type,
      title:
          notification?.title ??
          (type == NotificationType.invitation
              ? 'Project invitation'
              : 'Nomad'),
      body:
          notification?.body ??
          (type == NotificationType.invitation && projectName != null
              ? '${inviterName ?? 'Someone'} invited you to $projectName'
              : ''),
      createdAt: sentTime ?? DateTime.now(),
      runId: data['run_id'] as String?,
      link: data['link'] as String?,
      invitationId: data['invitation_id'] as String?,
      projectName: projectName,
      inviterName: inviterName,
      invitationStatus: type == NotificationType.invitation
          ? InvitationStatus.pending
          : null,
    );
  }
}
