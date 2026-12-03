import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/widgets/command_feedback.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/shared/routes.dart';
import 'package:test_agent_mobile/features/notifications/presentation/logic/notifications_providers.dart';
import 'package:test_agent_mobile/features/notifications/presentation/logic/open_notification.dart';
import 'package:test_agent_mobile/features/notifications/presentation/widgets/notification_tile.dart';
import 'package:test_agent_mobile/features/notifications/presentation/widgets/notifications_empty.dart';

/// Opens the bell's drop-down card just below [anchor].
Future<void> showNotificationsPopover(BuildContext context, Rect anchor) {
  final screen = MediaQuery.sizeOf(context);
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close notifications',
    barrierColor: Colors.black.withValues(alpha: 0.25),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (_, _, _) => Stack(
      children: [
        Positioned(
          top: anchor.bottom + 8,
          right: screen.width - anchor.right,
          child: const NotificationsPopover(),
        ),
      ],
    ),
    transitionBuilder: (_, animation, _, child) => FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        alignment: Alignment.topRight,
        scale: Tween(begin: 0.95, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        ),
        child: child,
      ),
    ),
  );
}

/// The latest 3 notifications, "Mark all read", and "See all".
class NotificationsPopover extends ConsumerWidget {
  const NotificationsPopover({super.key});

  static const previewCount = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final items = ref.watch(notificationsProvider).value ?? const [];
    final unread = ref.watch(unreadNotificationsCountProvider);
    final latest = items.take(previewCount).toList();

    return Material(
      color: Colors.transparent,
      child: Container(
        width: 290.w,
        decoration: BoxDecoration(
          color: c.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: c.outlineVariant),
          boxShadow: [
            BoxShadow(
              color: c.shadow,
              blurRadius: 30,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(14.w, 8.h, 4.w, 0),
              child: Row(
                children: [
                  Text(
                    'Notifications',
                    style: TextStyle(
                      fontFamily: 'Newsreader',
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: c.onSurface,
                    ),
                  ),
                  const Spacer(),
                  if (unread > 0)
                    TextButton(
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final result = await ref
                            .read(notificationsProvider.notifier)
                            .markAllRead();
                        showCommandResult(messenger, ref, result);
                      },
                      child: Text(
                        'Mark all read',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (latest.isEmpty)
              const NotificationsEmpty(compact: true)
            else
              for (final n in latest)
                NotificationTile(
                  notification: n,
                  compact: true,
                  onTap: () {
                    Navigator.pop(context);
                    openNotification(context, ref, n);
                  },
                ),
            Divider(height: 1, color: c.outlineVariant),
            InkWell(
              onTap: () {
                Navigator.pop(context);
                context.pushNamed(Routes.notifications);
              },
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(22.r),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      items.length > previewCount
                          ? 'See all ${items.length} notifications'
                          : 'See all notifications',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 16.sp,
                      color: c.textPrimary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
