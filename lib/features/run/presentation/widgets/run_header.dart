import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

class RunHeader extends StatelessWidget {
  const RunHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'NEW RUN',
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.6,
            color: c.textMuted,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          'Launch a\ntest run.',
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
          'Tell Nomad where to start and what to check. It explores the rest.',
          style: TextStyle(
            fontSize: 14.sp,
            height: 1.4,
            color: c.textSecondary,
          ),
        ),
      ],
    );
  }
}
