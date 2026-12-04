import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/core/design/widgets/success_ring.dart';
import 'package:test_agent_mobile/features/project_details/domain/entity/project_run_stats.dart';
import 'package:test_agent_mobile/features/project_details/presentation/widgets/project_stat_chip.dart';

/// Pass-rate ring with a verdict, then Total / Passed / Failed / In progress.
class ProjectHealthCard extends StatelessWidget {
  final ProjectRunStats stats;

  const ProjectHealthCard({super.key, required this.stats});

  String _verdictKey(double? rate) {
    if (stats.total == 0) return LocaleKeys.projectDetails_verdict_noRuns;
    if (rate == null) return LocaleKeys.projectDetails_verdict_waiting;
    if (rate >= 0.9) return LocaleKeys.projectDetails_verdict_healthy;
    if (rate >= 0.7) return LocaleKeys.projectDetails_verdict_mostlyPassing;
    if (rate >= 0.5) return LocaleKeys.projectDetails_verdict_needsAttention;
    return LocaleKeys.projectDetails_verdict_manyFailures;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rate = stats.passRate;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: c.outlineVariant),
      ),
      child: Column(
        children: [
          Row(
            children: [
              SuccessRing(
                fraction: rate ?? 0,
                label: rate == null ? '–' : '${(rate * 100).round()}%',
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(LocaleKeys.projectDetails_passRate),
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.4,
                        color: c.textMuted,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      context.tr(_verdictKey(rate)),
                      style: TextStyle(
                        fontFamily: 'Newsreader',
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w600,
                        color: c.onSurface,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      context.tr(LocaleKeys.projectDetails_passRateCaption),
                      style: TextStyle(fontSize: 12.sp, color: c.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          Row(
            children: [
              ProjectStatChip(
                label: context.tr(LocaleKeys.projectDetails_stats_total),
                value: stats.total,
              ),
              SizedBox(width: 8.w),
              ProjectStatChip(
                label: context.tr(LocaleKeys.projectDetails_stats_passed),
                value: stats.passed,
                dot: c.pass,
              ),
              SizedBox(width: 8.w),
              ProjectStatChip(
                label: context.tr(LocaleKeys.projectDetails_stats_failed),
                value: stats.failed,
                dot: c.fail,
              ),
              SizedBox(width: 8.w),
              ProjectStatChip(
                label: context.tr(LocaleKeys.projectDetails_stats_running),
                value: stats.inProgress,
                dot: c.warn,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
