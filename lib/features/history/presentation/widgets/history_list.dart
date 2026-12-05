import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/shared/runs/domain/entity/sequence_item.dart';
import 'package:test_agent_mobile/shared/runs/presentation/widgets/recent_runs_empty.dart';
import 'package:test_agent_mobile/shared/runs/presentation/widgets/sequence_card.dart';
import 'package:test_agent_mobile/features/history/presentation/helpers/day_label.dart';
import 'package:test_agent_mobile/features/history/presentation/logic/history_providers.dart';
import 'package:test_agent_mobile/features/history/presentation/logic/history_runs_notifier.dart';
import 'package:test_agent_mobile/features/history/presentation/widgets/history_day_label.dart';
import 'package:test_agent_mobile/features/history/presentation/widgets/history_load_more.dart';
import 'package:test_agent_mobile/features/history/presentation/widgets/history_no_matches.dart';

/// Loaded runs grouped by day, built lazily, with pull-to-refresh and
/// automatic "load more" at the end.
class HistoryList extends ConsumerWidget {
  final VoidCallback onClearFilters;

  const HistoryList({super.key, required this.onClearFilters});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(historyPageDataProvider);
    final notifier = ref.read(historyRunsProvider.notifier);

    // Flatten into rows: day headings + runs (+ the load-more footer).
    final rows = <Object>[];
    if (data.hasMatches) {
      String? lastDay;
      for (final run in data.items) {
        final day = dayLabel(context, run.timestamp);
        if (day != lastDay) {
          rows.add(day);
          lastDay = day;
        }
        rows.add(run);
      }
    }
    final showFooter = data.hasMore;

    Widget? emptyState;
    if (!data.hasRuns) {
      emptyState = const RecentRunsEmpty();
    } else if (!data.hasMatches) {
      emptyState = HistoryNoMatches(onClearFilters: onClearFilters);
    }

    final count = (emptyState != null ? 1 : rows.length) + (showFooter ? 1 : 0);

    return RefreshIndicator(
      color: context.colors.primary,
      backgroundColor: context.colors.surfaceContainerLow,
      onRefresh: notifier.refresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 16.h),
        itemCount: count,
        itemBuilder: (context, index) {
          if (showFooter && index == count - 1) {
            return HistoryLoadMore(
              loading: data.loadingMore,
              failed: data.loadMoreFailed,
              onLoadMore: notifier.loadMore,
            );
          }
          if (emptyState != null) return emptyState;
          final row = rows[index];
          if (row is String) return HistoryDayLabel(label: row);
          return Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: SequenceCard(sequence: row as SequenceItem),
          );
        },
      ),
    );
  }
}
