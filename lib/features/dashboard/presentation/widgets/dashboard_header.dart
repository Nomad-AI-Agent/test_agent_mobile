import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/notifications/presentation/widgets/notification_bell.dart';

/// Date label, time-of-day greeting and theme toggle.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  String _greetingKey(int hour) {
    if (hour < 12) return LocaleKeys.dashboard_greeting_morning;
    if (hour < 18) return LocaleKeys.dashboard_greeting_afternoon;
    return LocaleKeys.dashboard_greeting_evening;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final now = DateTime.now();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat(
                  'EEEE, d MMM',
                  context.locale.toString(),
                ).format(now).toUpperCase(),
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.6,
                  color: c.textMuted,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                context.tr(_greetingKey(now.hour)),
                style: TextStyle(
                  fontFamily: 'Newsreader',
                  fontSize: 30.sp,
                  height: 1.1,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.5,
                  color: c.onSurface,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                context.tr(LocaleKeys.dashboard_subtitle),
                style: TextStyle(fontSize: 14.sp, color: c.textSecondary),
              ),
            ],
          ),
        ),
        const NotificationBell(),
      ],
    );
  }
}
