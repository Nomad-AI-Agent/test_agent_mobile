import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// The agent's final analysis of the run.
class RunSummaryCard extends StatelessWidget {
  final String summary;

  const RunSummaryCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: c.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_outlined, size: 16.sp, color: c.primary),
              SizedBox(width: 6.w),
              Text(
                context.tr(LocaleKeys.runDetails_summaryTitle),
                style: TextStyle(
                  fontFamily: 'Newsreader',
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: c.onSurface,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          SelectableText(
            summary,
            style: TextStyle(
              fontSize: 14.sp,
              height: 1.55,
              color: c.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
