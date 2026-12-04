import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:test_agent_mobile/features/notifications/data/notification_text.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:test_agent_mobile/features/notifications/domain/entity/app_notification.dart';

/// Expected `data` keys (see README "Notifications"):
/// * `type`: `run_finished` | `invitation` | anything else (general)
/// * `notification_id` (recommended): the server's id for this notification
/// * run_finished: `run_id`; run_input: `run_id`, `prompt`, `input_type`,
///   `target` (sent data-only, so the app can add Reply / Skip); invitation: `invitation_id`, `project_name`,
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
        // One per run: a newer question replaces the older one.
        (type == NotificationType.runInput && runId != null
            ? 'run_input:$runId'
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
          data['title'] as String? ??
          (type == NotificationType.runInput
              ? trOrEnglish(
                  LocaleKeys.notifications_runInput_title,
                  'Nomad needs your input',
                )
              : null) ??
          (type == NotificationType.invitation
              ? trOrEnglish(
                  LocaleKeys.notifications_invitation_title,
                  'Project invitation',
                )
              : 'Nomad'),
      body:
          notification?.body ??
          data['body'] as String? ??
          (type == NotificationType.runInput
              ? data['prompt'] as String?
              : null) ??
          (type == NotificationType.invitation && projectName != null
              ? trOrEnglish(
                  LocaleKeys.notifications_invitation_body,
                  '{inviter} invited you to {project}',
                  namedArgs: {
                    'inviter':
                        inviterName ??
                        trOrEnglish(
                          LocaleKeys.notifications_invitation_someone,
                          'Someone',
                        ),
                    'project': projectName,
                  },
                )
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
