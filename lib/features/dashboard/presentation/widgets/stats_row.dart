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
            label: 'Total runs',
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: StatTile(
            icon: Icons.schedule_rounded,
            value: '$runsLast24h',
            label: 'Last 24h',
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: StatTile(
            icon: Icons.timer_outlined,
            value: avgDuration,
            label: 'Avg duration',
          ),
        ),
      ],
    );
  }
}
