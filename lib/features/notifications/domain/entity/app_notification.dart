/// What a notification is about.
enum NotificationType {
  runFinished('run_finished'),
  runInput('run_input'),
  invitation('invitation'),
  general('general');

  const NotificationType(this.wire);
  final String wire;

  static NotificationType parse(String? raw) => values.firstWhere(
    (t) => t.wire == raw,
    orElse: () => NotificationType.general,
  );
}

enum InvitationStatus {
  pending,
  accepted,
  declined;

  static InvitationStatus parse(String? raw) => values.firstWhere(
    (s) => s.name == raw,
    orElse: () => InvitationStatus.pending,
  );
}

/// One notification in the bell / notifications screen.
class AppNotification {
  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;

  /// run_finished: the run to open.
  final String? runId;

  /// Optional in-app path to open on tap (e.g. `/run/abc`), sent by the server.
  final String? link;

  /// invitation: what was offered and whether it was answered.
  final String? invitationId;
  final String? projectName;
  final String? inviterName;
  final InvitationStatus? invitationStatus;

  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.read = false,
    this.runId,
    this.link,
    this.invitationId,
    this.projectName,
    this.inviterName,
    this.invitationStatus,
  });

  bool get isPendingInvitation =>
      type == NotificationType.invitation &&
      invitationStatus == InvitationStatus.pending;

  AppNotification copyWith({bool? read, InvitationStatus? invitationStatus}) =>
      AppNotification(
        id: id,
        type: type,
        title: title,
        body: body,
        createdAt: createdAt,
        read: read ?? this.read,
        runId: runId,
        link: link,
        invitationId: invitationId,
        projectName: projectName,
        inviterName: inviterName,
        invitationStatus: invitationStatus ?? this.invitationStatus,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.wire,
    'title': title,
    'body': body,
    'created_at': createdAt.toIso8601String(),
    'read': read,
    'run_id': runId,
    'link': link,
    'invitation_id': invitationId,
    'project_name': projectName,
    'inviter_name': inviterName,
    'invitation_status': invitationStatus?.name,
  };

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final type = NotificationType.parse(json['type'] as String?);
    return AppNotification(
      id: json['id'] as String,
      type: type,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      read: json['read'] as bool? ?? false,
      runId: json['run_id'] as String?,
      link: json['link'] as String?,
      invitationId: json['invitation_id'] as String?,
      projectName: json['project_name'] as String?,
      inviterName: json['inviter_name'] as String?,
      invitationStatus: type == NotificationType.invitation
          ? InvitationStatus.parse(json['invitation_status'] as String?)
          : null,
    );
  }
}
