import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/widgets/dashboard_skeleton.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/shared/routes.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/core/design/widgets/error_state_view.dart';
import 'package:test_agent_mobile/shared/runs/data/mapper/run_to_sequence_mapper.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/logic/dashboard_notifier.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/logic/latest_run_notifier.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:test_agent_mobile/shared/runs/presentation/widgets/recent_runs_empty.dart';
import 'package:test_agent_mobile/core/design/widgets/section_title.dart';
import 'package:test_agent_mobile/shared/runs/presentation/widgets/sequence_card.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/widgets/stats_row.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/widgets/success_rate_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  Future<void> _refresh(WidgetRef ref) => Future.wait([
    ref.read(dashboardProvider.notifier).refresh(),
    ref.read(latestRunsProvider.notifier).refresh(),
  ]);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(dashboardProvider);
    final latestRunsState = ref.watch(latestRunsProvider);

    final status = dashboardState.value?.status;
    final runs = latestRunsState.value?.runs;

    Widget body;
    if (dashboardState.hasError && status == null) {
      body = ErrorStateView(
        error: dashboardState.error!,
        onRetry: () => ref.read(dashboardProvider.notifier).refresh(),
      );
    } else if (latestRunsState.hasError && runs == null) {
      body = ErrorStateView(
        error: latestRunsState.error!,
        onRetry: () => ref.read(latestRunsProvider.notifier).refresh(),
      );
    } else if (status == null || runs == null) {
      body = const DashboardSkeleton();
    } else {
      final horizontal = EdgeInsets.symmetric(horizontal: 20.w);
      body = RefreshIndicator(
        color: context.colors.primary,
        backgroundColor: context.colors.surfaceContainerLow,
        onRefresh: () => _refresh(ref),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
              sliver: SliverList.list(
                children: [
                  const DashboardHeader(),
                  SizedBox(height: 24.h),
                  SuccessRateCard(
                    successRate: status.successRate,
                    totalRuns: status.total,
                  ),
                  SizedBox(height: 10.h),
                  StatsRow(
                    totalRuns: status.total,
                    runsLast24h: status.runsLast24h,
                    avgDuration: status.avgDur,
                  ),
                  SizedBox(height: 28.h),
                  SectionTitle(
                    title: context.tr(LocaleKeys.dashboard_recentRuns),
                    count: runs.length,
                    actionLabel: runs.isEmpty
                        ? null
                        : context.tr(LocaleKeys.dashboard_seeAll),
                    onAction: () => context.push(Routes.history),
                  ),
                  SizedBox(height: 12.h),
                ],
              ),
            ),
            if (runs.isEmpty)
              SliverPadding(
                padding: horizontal,
                sliver: const SliverToBoxAdapter(child: RecentRunsEmpty()),
              )
            else
              SliverPadding(
                padding: horizontal,
                sliver: SliverList.separated(
                  itemCount: runs.length,
                  separatorBuilder: (_, _) => SizedBox(height: 10.h),
                  itemBuilder: (context, index) =>
                      SequenceCard(sequence: runs[index].toSequenceItem()),
                ),
              ),
            SliverToBoxAdapter(child: SizedBox(height: 16.h)),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SafeArea(bottom: false, child: body),
    );
  }
}
