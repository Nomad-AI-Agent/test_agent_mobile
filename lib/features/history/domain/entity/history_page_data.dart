import 'package:test_agent_mobile/shared/runs/domain/entity/sequence_item.dart';

enum HistoryStatusFilter { all, pass, fail, canceled }

/// What History shows: the loaded runs after search + status filter.
class HistoryPageData {
  final List<SequenceItem> items;
  final bool hasRuns;
  final bool hasMatches;
  final bool hasMore;
  final bool loadingMore;
  final bool loadMoreFailed;

  const HistoryPageData({
    required this.items,
    required this.hasRuns,
    required this.hasMatches,
    required this.hasMore,
    required this.loadingMore,
    required this.loadMoreFailed,
  });
}
