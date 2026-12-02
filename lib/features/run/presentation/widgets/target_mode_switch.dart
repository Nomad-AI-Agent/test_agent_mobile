import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Segmented control: "Single URL" | "Multiple roles".
class TargetModeSwitch extends StatelessWidget {
  final bool multiRole;
  final ValueChanged<bool> onChanged;

  const TargetModeSwitch({
    super.key,
    required this.multiRole,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    Widget segment(String label, IconData icon, bool value) {
      final active = multiRole == value;
      return Expanded(
        child: GestureDetector(
          onTap: () {
            if (active) return;
            HapticFeedback.selectionClick();
            onChanged(value);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(vertical: 10.h),
            decoration: BoxDecoration(
              color: active ? c.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(99.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16.sp,
                  color: active ? c.surface : c.textMuted,
                ),
                SizedBox(width: 6.w),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: active ? c.surface : c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(99.r),
        border: Border.all(color: c.outlineVariant, width: 1.5),
      ),
      child: Row(
        children: [
          segment('Single URL', Icons.link_rounded, false),
          segment('Multiple roles', Icons.group_outlined, true),
        ],
      ),
    );
  }
}
