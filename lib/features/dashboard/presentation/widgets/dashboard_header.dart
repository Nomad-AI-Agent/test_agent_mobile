import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/core/design/widgets/sign_out_button.dart';
import 'package:test_agent_mobile/core/design/widgets/theme_toggle_button.dart';

/// Date label, time-of-day greeting and theme toggle.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  static const _weekdays = [
    'MONDAY',
    'TUESDAY',
    'WEDNESDAY',
    'THURSDAY',
    'FRIDAY',
    'SATURDAY',
    'SUNDAY',
  ];
  static const _months = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];

  String _greeting(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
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
                '${_weekdays[now.weekday - 1]}, ${now.day} ${_months[now.month - 1]}',
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.6,
                  color: c.textMuted,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                '${_greeting(now.hour)},\nTester.',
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
                'Here is how your test runs are doing.',
                style: TextStyle(fontSize: 14.sp, color: c.textSecondary),
              ),
            ],
          ),
        ),
        const ThemeToggleButton(),
        SizedBox(width: 8.w),
        const SignOutButton(),
      ],
    );
  }
}
