import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/data/settable_notifier.dart';
import 'package:test_agent_mobile/shared/runs/data/mapper/run_to_sequence_mapper.dart';
import 'package:test_agent_mobile/shared/runs/domain/entity/sequence_item.dart';
import 'package:test_agent_mobile/features/history/presentation/logic/history_runs_notifier.dart';
import 'package:test_agent_mobile/features/history/domain/entity/history_page_data.dart';

final historySearchQueryProvider =
    NotifierProvider<SettableNotifier<String>, String>(
      () => SettableNotifier(''),
    );

final historyStatusFilterProvider =
    NotifierProvider<
      SettableNotifier<HistoryStatusFilter>,
      HistoryStatusFilter
    >(() => SettableNotifier(HistoryStatusFilter.all));

final historySequencesProvider = Provider<List<SequenceItem>>((ref) {
  final runs = ref.watch(historyRunsProvider).value?.runs ?? [];
  return runs.map((r) => r.toSequenceItem()).toList();
});

bool _matchesFilter(SequenceItem item, HistoryStatusFilter filter) {
  switch (filter) {
    case HistoryStatusFilter.all:
      return true;
    case HistoryStatusFilter.pass:
      return item.status == SequenceStatus.pass;
    case HistoryStatusFilter.fail:
      return item.status == SequenceStatus.fail;
    case HistoryStatusFilter.canceled:
      return item.status == SequenceStatus.canceled;
  }
}

final filteredHistoryProvider = Provider<List<SequenceItem>>((ref) {
  final all = ref.watch(historySequencesProvider);
  final query = ref.watch(historySearchQueryProvider).trim().toLowerCase();
  final filter = ref.watch(historyStatusFilterProvider);

  return all.where((item) {
    final matchesStatus = _matchesFilter(item, filter);
    final matchesSearch =
        query.isEmpty ||
        item.title.toLowerCase().contains(query) ||
        item.url.toLowerCase().contains(query);
    return matchesStatus && matchesSearch;
  }).toList();
});

final historyPageDataProvider = Provider<HistoryPageData>((ref) {
  final runsState = ref.watch(historyRunsProvider).value;
  final all = ref.watch(historySequencesProvider);
  final filtered = ref.watch(filteredHistoryProvider);
  return HistoryPageData(
    items: filtered,
    hasRuns: all.isNotEmpty,
    hasMatches: filtered.isNotEmpty,
    hasMore: runsState?.hasMore ?? false,
    loadingMore: runsState?.loadingMore ?? false,
    loadMoreFailed: runsState?.loadMoreError != null,
  );
});

/// How many runs each status chip would show, given the current search.
final historyStatusCountsProvider = Provider<Map<HistoryStatusFilter, int>>((
  ref,
) {
  final all = ref.watch(historySequencesProvider);
  final query = ref.watch(historySearchQueryProvider).trim().toLowerCase();
  final searched = query.isEmpty
      ? all
      : all
            .where(
              (i) =>
                  i.title.toLowerCase().contains(query) ||
                  i.url.toLowerCase().contains(query),
            )
            .toList();
  return {
    for (final f in HistoryStatusFilter.values)
      f: searched.where((i) => _matchesFilter(i, f)).length,
  };
});
