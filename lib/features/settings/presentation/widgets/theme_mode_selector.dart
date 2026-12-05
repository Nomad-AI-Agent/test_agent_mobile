import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/theme/theme_mode_provider.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// "Light | Dark" segmented switch for the app theme.
class ThemeModeSelector extends ConsumerWidget {
  const ThemeModeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final mode = ref.watch(themeModeProvider);

    Widget segment(String label, IconData icon, ThemeMode value) {
      final active = mode == value;
      return Expanded(
        child: GestureDetector(
          onTap: () {
            if (active) return;
            HapticFeedback.selectionClick();
            ref.read(themeModeProvider.notifier).set(value);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(vertical: 10.h),
            decoration: BoxDecoration(
              color: active ? c.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(99.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16.sp,
                  color: active ? c.surface : c.textMuted,
                ),
                SizedBox(width: 6.w),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: active ? c.surface : c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(99.r),
        border: Border.all(color: c.outlineVariant, width: 1.5),
      ),
      child: Row(
        children: [
          segment(
            context.tr(LocaleKeys.settings_themeLight),
            Icons.light_mode_rounded,
            ThemeMode.light,
          ),
          segment(
            context.tr(LocaleKeys.settings_themeDark),
            Icons.dark_mode_rounded,
            ThemeMode.dark,
          ),
        ],
      ),
    );
  }
}
