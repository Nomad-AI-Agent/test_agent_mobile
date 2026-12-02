import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/auth/session_provider.dart';
import 'package:test_agent_mobile/core/network/connectivity/refresh_on_reconnect.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';
import 'package:test_agent_mobile/shared/runs/presentation/run_provider.dart';
import 'package:test_agent_mobile/shared/runs/presentation/runs_revision_provider.dart';

/// Runs fetched per request when scrolling History.
const int historyPageSize = 20;

class HistoryRunsState {
  final List<LatestRunModel> runs;
  final bool hasMore;
  final bool loadingMore;
  final Object? loadMoreError;

  const HistoryRunsState({
    required this.runs,
    required this.hasMore,
    this.loadingMore = false,
    this.loadMoreError,
  });

  HistoryRunsState copyWith({
    List<LatestRunModel>? runs,
    bool? hasMore,
    bool? loadingMore,
    Object? Function()? loadMoreError,
  }) => HistoryRunsState(
    runs: runs ?? this.runs,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    loadMoreError: loadMoreError != null ? loadMoreError() : this.loadMoreError,
  );
}

/// History's runs, loaded [historyPageSize] at a time (GET /runs?limit&offset).
class HistoryRunsNotifier extends AsyncNotifier<HistoryRunsState> {
  @override
  Future<HistoryRunsState> build() async {
    ref.watch(sessionEpochProvider);
    ref.watch(runsRevisionProvider);
    refreshOnReconnect(ref, refresh);
    return _firstPage();
  }

  Future<HistoryRunsState> _firstPage() async {
    final page = await ref
        .read(getRunsUseCaseProvider)
        .execute(limit: historyPageSize);
    return HistoryRunsState(
      runs: page.runs,
      hasMore: page.runs.length == historyPageSize,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_firstPage);
  }

  /// Appends the next page. Safe to call repeatedly (e.g. on scroll).
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;

    state = AsyncData(
      current.copyWith(loadingMore: true, loadMoreError: () => null),
    );
    try {
      final page = await ref
          .read(getRunsUseCaseProvider)
          .execute(limit: historyPageSize, offset: current.runs.length);
      final known = {for (final r in current.runs) r.id};
      state = AsyncData(
        current.copyWith(
          runs: [
            ...current.runs,
            ...page.runs.where((r) => !known.contains(r.id)),
          ],
          hasMore: page.runs.length == historyPageSize,
          loadingMore: false,
        ),
      );
    } catch (e) {
      state = AsyncData(
        current.copyWith(loadingMore: false, loadMoreError: () => e),
      );
    }
  }
}

final historyRunsProvider =
    AsyncNotifierProvider<HistoryRunsNotifier, HistoryRunsState>(
      HistoryRunsNotifier.new,
    );
