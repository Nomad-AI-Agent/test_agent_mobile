import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/logic/latest_run_notifier.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/widgets/recent_runs_empty.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/widgets/sequence_card.dart';
import 'package:test_agent_mobile/features/history/presentation/helpers/day_label.dart';
import 'package:test_agent_mobile/features/history/presentation/logic/history_pagination_notifier.dart';
import 'package:test_agent_mobile/features/history/presentation/logic/history_providers.dart';
import 'package:test_agent_mobile/features/history/presentation/widgets/history_day_label.dart';
import 'package:test_agent_mobile/features/history/presentation/widgets/history_no_matches.dart';
import 'package:test_agent_mobile/features/projects/presentation/widgets/pagination_controls.dart';

/// Current page of runs grouped by day, with pull-to-refresh and the page
/// controls at the end of the list.
class HistoryList extends ConsumerWidget {
  final VoidCallback onClearFilters;

  const HistoryList({super.key, required this.onClearFilters});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pageData = ref.watch(historyPageDataProvider);

    final children = <Widget>[];
    if (!pageData.hasRuns) {
      children.add(const RecentRunsEmpty());
    } else if (!pageData.hasMatches) {
      children.add(HistoryNoMatches(onClearFilters: onClearFilters));
    } else {
      String? lastDay;
      for (final run in pageData.pageItems) {
        final day = dayLabel(run.timestamp);
        if (day != lastDay) {
          children.add(HistoryDayLabel(label: day));
          lastDay = day;
        }
        children.add(
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: SequenceCard(sequence: run, onTap: () {}),
          ),
        );
      }
      if (pageData.totalPages > 1) {
        children.add(
          Padding(
            padding: EdgeInsets.only(top: 8.h),
            child: PaginationControls(
              currentPage: pageData.currentPage,
              totalPages: pageData.totalPages,
              onPageChanged: (page) =>
                  ref.read(historyPaginationProvider.notifier).setPage(page),
            ),
          ),
        );
      }
    }

    return RefreshIndicator(
      color: context.colors.primary,
      backgroundColor: context.colors.surfaceContainerLow,
      onRefresh: () => ref.read(latestRunsProvider.notifier).refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 16.h),
        children: children,
      ),
    );
  }
}
