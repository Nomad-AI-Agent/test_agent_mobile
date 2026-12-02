import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/helpers/run_formatters.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/widgets/success_ring.dart';

/// Hero card: success-rate ring with a short summary next to it.
class SuccessRateCard extends StatelessWidget {
  final String successRate;
  final int totalRuns;

  const SuccessRateCard({
    super.key,
    required this.successRate,
    required this.totalRuns,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fraction = RunFormatters.rateFraction(successRate) ?? 0;

    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: c.outlineVariant),
      ),
      child: Row(
        children: [
          SuccessRing(fraction: fraction, label: successRate),
          SizedBox(width: 18.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SUCCESS RATE',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.4,
                    color: c.textMuted,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  _headline(fraction),
                  style: TextStyle(
                    fontFamily: 'Newsreader',
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: c.onSurface,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Across $totalRuns test execution${totalRuns == 1 ? '' : 's'}',
                  style: TextStyle(fontSize: 13.sp, color: c.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _headline(double f) {
    if (totalRuns == 0) return 'No runs yet';
    if (f >= 0.9) return 'Looking healthy';
    if (f >= 0.7) return 'Mostly passing';
    if (f >= 0.5) return 'Needs attention';
    return 'Many failures';
  }
}
