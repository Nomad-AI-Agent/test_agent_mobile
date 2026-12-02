import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

class ProjectRunsEmpty extends StatelessWidget {
  const ProjectRunsEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 28.h, horizontal: 24.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: c.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(
            Icons.play_circle_outline_rounded,
            size: 32.sp,
            color: c.textMuted,
          ),
          SizedBox(height: 10.h),
          Text(
            'No runs in this project yet',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'Start one with the button above.',
            style: TextStyle(fontSize: 13.sp, color: c.textMuted),
          ),
        ],
      ),
    );
  }
}
