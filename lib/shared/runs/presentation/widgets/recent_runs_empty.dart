import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

class RecentRunsEmpty extends StatelessWidget {
  const RecentRunsEmpty({super.key});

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
          Icon(Icons.radar_rounded, size: 32.sp, color: c.textMuted),
          SizedBox(height: 12.h),
          Text(
            context.tr(LocaleKeys.shared_runs_emptyTitle),
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            context.tr(LocaleKeys.shared_runs_emptyMessage),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.sp, color: c.textMuted),
          ),
        ],
      ),
    );
  }
}
