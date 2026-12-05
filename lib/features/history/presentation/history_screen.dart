import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:test_agent_mobile/core/design/widgets/skeleton/shimmer.dart';
import 'package:test_agent_mobile/core/design/widgets/skeleton/skeletons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/core/design/widgets/error_state_view.dart';
import 'package:test_agent_mobile/core/design/widgets/search/collapsible_search.dart';
import 'package:test_agent_mobile/features/history/presentation/logic/history_runs_notifier.dart';
import 'package:test_agent_mobile/features/history/domain/entity/history_page_data.dart';
import 'package:test_agent_mobile/features/history/presentation/logic/history_providers.dart';
import 'package:test_agent_mobile/features/history/presentation/widgets/history_filter_chips.dart';
import 'package:test_agent_mobile/features/history/presentation/widgets/history_header.dart';
import 'package:test_agent_mobile/features/history/presentation/widgets/history_list.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  bool _searchOpen = false;

  @override
  void initState() {
    super.initState();
    // A fresh screen each time: no search or filter left from last visit.
    Future.microtask(() {
      if (!mounted) return;
      _setQuery('');
      ref
          .read(historyStatusFilterProvider.notifier)
          .set(HistoryStatusFilter.all);
    });
  }

  void _setQuery(String q) =>
      ref.read(historySearchQueryProvider.notifier).set(q);

  void _toggleSearch() {
    setState(() => _searchOpen = !_searchOpen);
    if (!_searchOpen) {
      _setQuery(''); // closing search also clears it
      FocusScope.of(context).unfocus();
    }
  }

  void _clearFilters() {
    _setQuery('');
    ref.read(historyStatusFilterProvider.notifier).set(HistoryStatusFilter.all);
    setState(() => _searchOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final runsState = ref.watch(historyRunsProvider);

    final Widget content;
    if (runsState.hasError && runsState.value == null) {
      content = ErrorStateView(
        error: runsState.error!,
        onRetry: () => ref.read(historyRunsProvider.notifier).refresh(),
      );
    } else if (runsState.value == null) {
      content = Shimmer(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.only(top: 16.h),
          child: const SkeletonList(item: RunCardSkeleton(), count: 6),
        ),
      );
    } else {
      content = HistoryList(onClearFilters: _clearFilters);
    }

    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
              child: Column(
                children: [
                  HistoryHeader(
                    isSearchOpen: _searchOpen,
                    onToggleSearch: _toggleSearch,
                    onBack: () => context.pop(),
                  ),
                  CollapsibleSearch(
                    isOpen: _searchOpen,
                    hint: context.tr(LocaleKeys.history_searchHint),
                    onChanged: _setQuery,
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            const HistoryFilterChips(),
            SizedBox(height: 8.h),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }
}
