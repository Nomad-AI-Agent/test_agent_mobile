import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Serif section heading with an optional count pill.
class SectionTitle extends StatelessWidget {
  final String title;
  final int? count;

  const SectionTitle({super.key, required this.title, this.count});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Newsreader',
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: c.onSurface,
          ),
        ),
        if (count != null) ...[
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: c.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(99.r),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: c.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
