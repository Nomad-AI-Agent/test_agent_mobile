import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/core/design/widgets/search/search_toggle_button.dart';

class HistoryHeader extends StatelessWidget {
  final bool isSearchOpen;
  final VoidCallback onToggleSearch;
  final VoidCallback onBack;

  const HistoryHeader({
    super.key,
    required this.isSearchOpen,
    required this.onToggleSearch,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 40.w,
          height: 40.w,
          child: OutlinedButton(
            onPressed: onBack,
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.zero,
              shape: const CircleBorder(),
              side: BorderSide(color: c.outlineVariant, width: 1.5),
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              semanticLabel: context.tr(LocaleKeys.common_back),
              size: 18.sp,
              color: c.textPrimary,
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr(LocaleKeys.history_eyebrow),
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.6,
                  color: c.textMuted,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                context.tr(LocaleKeys.history_title),
                style: TextStyle(
                  fontFamily: 'Newsreader',
                  fontSize: 30.sp,
                  height: 1.1,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.5,
                  color: c.onSurface,
                ),
              ),
            ],
          ),
        ),
        SearchToggleButton(isOpen: isSearchOpen, onPressed: onToggleSearch),
      ],
    );
  }
}
