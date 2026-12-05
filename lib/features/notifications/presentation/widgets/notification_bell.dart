import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/notifications/presentation/logic/notifications_providers.dart';
import 'package:test_agent_mobile/features/notifications/presentation/widgets/notification_badge.dart';
import 'package:test_agent_mobile/features/notifications/presentation/widgets/notifications_popover.dart';

/// Bell with an unread badge; tap to see the latest notifications.
class NotificationBell extends ConsumerWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final unread = ref.watch(unreadNotificationsCountProvider);

    return Tooltip(
      message: unread == 0
          ? context.tr(LocaleKeys.notifications_title)
          : context.plural(LocaleKeys.notifications_bell_unread, unread),
      child: InkWell(
        borderRadius: BorderRadius.circular(6.r),
        onTap: () {
          final box = context.findRenderObject()! as RenderBox;
          final origin = box.localToGlobal(Offset.zero);
          showNotificationsPopover(context, origin & box.size);
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: EdgeInsets.all(6.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6.r),
                border: Border.all(color: c.outlineVariant, width: 1.5),
              ),
              child: Icon(
                unread > 0
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_none_rounded,
                size: 18.sp,
                color: c.textSecondary,
              ),
            ),
            PositionedDirectional(
              top: -7.h,
              end: -7.w,
              child: NotificationBadge(count: unread),
            ),
          ],
        ),
      ),
    );
  }
}
