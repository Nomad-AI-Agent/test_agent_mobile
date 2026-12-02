import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/illustrations/illustration_panel.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/illustrations/run_status_badge.dart';

class RunCard extends StatelessWidget {
  final String title;
  final String meta;
  final RunStatus status;
  final double progress;

  const RunCard({
    super.key,
    required this.title,
    required this.meta,
    required this.status,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final barColor = switch (status) {
      RunStatus.pass => c.pass,
      RunStatus.fail => c.fail,
      RunStatus.running => c.warn,
    };
    return IllustrationPanel(
      padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
              ),
              RunStatusBadge(status),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            meta,
            style: TextStyle(fontSize: 11.sp, color: c.textMuted),
          ),
          SizedBox(height: 10.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(99.r),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 3.h,
              color: barColor,
              backgroundColor: c.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}
