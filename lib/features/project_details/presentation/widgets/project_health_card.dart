import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/widgets/success_ring.dart';
import 'package:test_agent_mobile/features/project_details/domain/entity/project_run_stats.dart';
import 'package:test_agent_mobile/features/project_details/presentation/widgets/project_stat_chip.dart';

/// Pass-rate ring with a verdict, then Total / Passed / Failed / In progress.
class ProjectHealthCard extends StatelessWidget {
  final ProjectRunStats stats;

  const ProjectHealthCard({super.key, required this.stats});

  String _verdict(double? rate) {
    if (stats.total == 0) return 'No runs yet';
    if (rate == null) return 'Waiting for results';
    if (rate >= 0.9) return 'Looking healthy';
    if (rate >= 0.7) return 'Mostly passing';
    if (rate >= 0.5) return 'Needs attention';
    return 'Many failures';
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
                      'PASS RATE',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.4,
                        color: c.textMuted,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      _verdict(rate),
                      style: TextStyle(
                        fontFamily: 'Newsreader',
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w600,
                        color: c.onSurface,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Of finished runs in this project',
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
              ProjectStatChip(label: 'Total', value: stats.total),
              SizedBox(width: 8.w),
              ProjectStatChip(
                label: 'Passed',
                value: stats.passed,
                dot: c.pass,
              ),
              SizedBox(width: 8.w),
              ProjectStatChip(
                label: 'Failed',
                value: stats.failed,
                dot: c.fail,
              ),
              SizedBox(width: 8.w),
              ProjectStatChip(
                label: 'Running',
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
