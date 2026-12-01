// lib/features/history/presentation/widgets/history_search_bar.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/features/history/presentation/logic/history_providers.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';

class HistorySearchBar extends ConsumerWidget {
  const HistorySearchBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextField(
      cursorColor: context.colors.primary,
      onChanged: (value) =>
          ref.read(historySearchQueryProvider.notifier).state = value,
      style: TextStyle(fontSize: 14.sp, color: context.colors.onSurface),
      decoration: InputDecoration(
        hintText: "Search by title or URL...",
        hintStyle: TextStyle(fontSize: 14.sp, color: context.colors.textMuted),
        prefixIcon: Icon(
          Icons.search,
          size: 20.sp,
          color: context.colors.textMuted,
        ),
        filled: true,
        fillColor: context.colors.surfaceContainerLow,
        contentPadding: EdgeInsets.symmetric(vertical: 12.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(
            color: context.colors.outlineVariant,
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(
            color: context.colors.outlineVariant,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(color: context.colors.primary, width: 1.5),
        ),
      ),
    );
  }
}
