import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/widgets/stat_tile.dart';

/// Three key metrics side by side.
class StatsRow extends StatelessWidget {
  final int totalRuns;
  final int runsLast24h;
  final String avgDuration;

  const StatsRow({
    super.key,
    required this.totalRuns,
    required this.runsLast24h,
    required this.avgDuration,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatTile(
            icon: Icons.bolt_rounded,
            value: '$totalRuns',
            label: context.tr(LocaleKeys.dashboard_stats_totalRuns),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: StatTile(
            icon: Icons.schedule_rounded,
            value: '$runsLast24h',
            label: context.tr(LocaleKeys.dashboard_stats_last24h),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: StatTile(
            icon: Icons.timer_outlined,
            value: avgDuration,
            label: context.tr(LocaleKeys.dashboard_stats_avgDuration),
          ),
        ),
      ],
    );
  }
}
