import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// "TODAY" / "YESTERDAY" / date heading between groups of runs.
class HistoryDayLabel extends StatelessWidget {
  final String label;

  const HistoryDayLabel({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.only(top: 8.h, bottom: 10.h),
      child: Row(
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
              color: c.textMuted,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(child: Divider(height: 1, color: c.outlineVariant)),
        ],
      ),
    );
  }
}
