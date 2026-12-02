import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Shown when search/filters hide every run.
class HistoryNoMatches extends StatelessWidget {
  final VoidCallback onClearFilters;

  const HistoryNoMatches({super.key, required this.onClearFilters});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 32.h, horizontal: 24.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: c.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(Icons.search_off_rounded, size: 32.sp, color: c.textMuted),
          SizedBox(height: 12.h),
          Text(
            'No matching runs',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'Try another search or status filter.',
            style: TextStyle(fontSize: 13.sp, color: c.textMuted),
          ),
          SizedBox(height: 12.h),
          TextButton(
            onPressed: onClearFilters,
            child: Text(
              'Clear filters',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: c.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
