import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

class NotificationsEmpty extends StatelessWidget {
  /// Defaults to "You're all caught up.".
  final String? message;
  final bool compact;

  const NotificationsEmpty({super.key, this.message, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: (compact ? 16 : 28).h,
        horizontal: 16.w,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.notifications_none_rounded,
            size: 30.sp,
            color: c.textMuted,
          ),
          SizedBox(height: 8.h),
          Text(
            message ?? context.tr(LocaleKeys.notifications_empty_allCaughtUp),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.sp, color: c.textMuted),
          ),
        ],
      ),
    );
  }
}
