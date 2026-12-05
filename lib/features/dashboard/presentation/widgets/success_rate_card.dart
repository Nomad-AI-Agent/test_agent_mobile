import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/shared/runs/presentation/helpers/run_formatters.dart';
import 'package:test_agent_mobile/core/design/widgets/success_ring.dart';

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
                  context.tr(LocaleKeys.dashboard_successRate),
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.4,
                    color: c.textMuted,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  context.tr(_headlineKey(fraction)),
                  style: TextStyle(
                    fontFamily: 'Newsreader',
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: c.onSurface,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  context.plural(LocaleKeys.dashboard_acrossRuns, totalRuns),
                  style: TextStyle(fontSize: 13.sp, color: c.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _headlineKey(double f) {
    if (totalRuns == 0) return LocaleKeys.dashboard_verdict_noRuns;
    if (f >= 0.9) return LocaleKeys.dashboard_verdict_healthy;
    if (f >= 0.7) return LocaleKeys.dashboard_verdict_mostlyPassing;
    if (f >= 0.5) return LocaleKeys.dashboard_verdict_needsAttention;
    return LocaleKeys.dashboard_verdict_manyFailures;
  }
}
