import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/shared/runs/presentation/helpers/run_formatters.dart';
import 'package:test_agent_mobile/features/notifications/domain/entity/app_notification.dart';
import 'package:test_agent_mobile/features/notifications/presentation/widgets/invitation_actions.dart';
import 'package:test_agent_mobile/features/notifications/presentation/widgets/notification_type_icon.dart';

/// One notification: type icon, title, text, time and unread dot.
/// Invitations also show Accept / Decline (or the answer).
class NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback? onTap;

  /// Compact rows (bell pop-up) keep the text to one line.
  final bool compact;

  const NotificationTile({
    super.key,
    required this.notification,
    this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final n = notification;
    final isInvitation = n.type == NotificationType.invitation;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 12.w,
          vertical: (compact ? 8 : 12).h,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NotificationTypeIcon(type: n.type, size: compact ? 32 : 38),
            SizedBox(width: (compact ? 10 : 12).w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          n.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: (compact ? 13 : 14).sp,
                            fontWeight: n.read
                                ? FontWeight.w500
                                : FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        RunFormatters.timeAgo(n.createdAt),
                        style: TextStyle(fontSize: 11.sp, color: c.textMuted),
                      ),
                      if (!n.read) ...[
                        SizedBox(width: 6.w),
                        Container(
                          width: 7.w,
                          height: 7.w,
                          decoration: BoxDecoration(
                            color: c.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (n.body.isNotEmpty) ...[
                    SizedBox(height: 3.h),
                    Text(
                      n.body,
                      maxLines: compact ? 1 : 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: (compact ? 12 : 13).sp,
                        height: 1.4,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                  if (isInvitation) ...[
                    SizedBox(height: (compact ? 7 : 10).h),
                    InvitationActions(invitation: n, compact: compact),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
