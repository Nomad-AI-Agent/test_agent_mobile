import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Pill with an optional status dot, label and count.
class HistoryFilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool isActive;
  final Color? dotColor;
  final VoidCallback onTap;

  const HistoryFilterChip({
    super.key,
    required this.label,
    required this.count,
    required this.isActive,
    required this.onTap,
    this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = isActive ? c.surface : c.textSecondary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: isActive ? c.primary : c.surfaceContainerLow,
          borderRadius: BorderRadius.circular(99.r),
          border: Border.all(color: isActive ? c.primary : c.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dotColor != null) ...[
              Container(
                width: 7.w,
                height: 7.w,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 6.w),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
            SizedBox(width: 6.w),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: fg.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
