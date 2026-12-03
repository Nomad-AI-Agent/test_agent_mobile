import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/notifications/domain/entity/app_notification.dart';

/// Rounded square with an icon for the notification's type.
class NotificationTypeIcon extends StatelessWidget {
  final NotificationType type;
  final double size;

  const NotificationTypeIcon({super.key, required this.type, this.size = 38});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (IconData icon, Color fg, Color bg) = switch (type) {
      NotificationType.runFinished => (Icons.bolt_rounded, c.pass, c.passDim),
      NotificationType.runInput => (
        Icons.keyboard_alt_outlined,
        c.warn,
        c.warnDim,
      ),
      NotificationType.invitation => (
        Icons.group_add_rounded,
        c.warn,
        c.warnDim,
      ),
      NotificationType.general => (
        Icons.notifications_none_rounded,
        c.textPrimary,
        c.surfaceContainerHighest,
      ),
    };
    return Container(
      width: size.w,
      height: size.w,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular((size * 0.32).r),
      ),
      child: Icon(icon, size: (size / 2).sp, color: fg),
    );
  }
}
