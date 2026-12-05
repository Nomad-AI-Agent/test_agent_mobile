import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

enum NotificationsFilter { all, unread, invitations }

/// All / Unread / Invitations chips.
class NotificationsFilterBar extends StatelessWidget {
  final NotificationsFilter selected;
  final ValueChanged<NotificationsFilter> onChanged;

  const NotificationsFilterBar({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    String label(NotificationsFilter f) => switch (f) {
      NotificationsFilter.all => context.tr(
        LocaleKeys.notifications_filter_all,
      ),
      NotificationsFilter.unread => context.tr(
        LocaleKeys.notifications_filter_unread,
      ),
      NotificationsFilter.invitations => context.tr(
        LocaleKeys.notifications_filter_invitations,
      ),
    };
    return Row(
      children: [
        for (final f in NotificationsFilter.values) ...[
          GestureDetector(
            onTap: () => onChanged(f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: f == selected ? c.primary : c.surfaceContainerLow,
                borderRadius: BorderRadius.circular(99.r),
                border: Border.all(
                  color: f == selected ? c.primary : c.outlineVariant,
                ),
              ),
              child: Text(
                label(f),
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: f == selected ? c.surface : c.textSecondary,
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
        ],
      ],
    );
  }
}
