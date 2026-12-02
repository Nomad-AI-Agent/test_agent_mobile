import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/core/design/theme/theme_mode_provider.dart';

/// Light / dark switch, same icons as the website's ThemeToggle.
class ThemeToggleButton extends ConsumerWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final colors = context.colors;

    return Tooltip(
      message: 'Switch to ${isDark ? 'light' : 'dark'} mode',
      child: InkWell(
        borderRadius: BorderRadius.circular(6.r),
        onTap: () => ref.read(themeModeProvider.notifier).toggle(),
        child: Container(
          padding: EdgeInsets.all(6.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6.r),
            border: Border.all(color: colors.outlineVariant, width: 1.5),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) =>
                RotationTransition(turns: animation, child: child),
            child: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              key: ValueKey(isDark),
              size: 18.sp,
              color: colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
