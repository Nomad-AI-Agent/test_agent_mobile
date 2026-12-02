import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/history/domain/entity/history_page_data.dart';
import 'package:test_agent_mobile/features/history/presentation/logic/history_providers.dart';
import 'package:test_agent_mobile/features/history/presentation/widgets/history_filter_chip.dart';

/// Horizontally scrollable status filters with live counts.
class HistoryFilterChips extends ConsumerWidget {
  const HistoryFilterChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final selected = ref.watch(historyStatusFilterProvider);
    final counts = ref.watch(historyStatusCountsProvider);

    (String, Color?) style(HistoryStatusFilter f) => switch (f) {
      HistoryStatusFilter.all => ('All', null),
      HistoryStatusFilter.pass => ('Pass', c.pass),
      HistoryStatusFilter.fail => ('Fail', c.fail),
      HistoryStatusFilter.canceled => ('Canceled', c.warn),
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          for (final f in HistoryStatusFilter.values) ...[
            HistoryFilterChip(
              label: style(f).$1,
              dotColor: style(f).$2,
              count: counts[f] ?? 0,
              isActive: f == selected,
              onTap: () =>
                  ref.read(historyStatusFilterProvider.notifier).set(f),
            ),
            SizedBox(width: 8.w),
          ],
        ],
      ),
    );
  }
}
