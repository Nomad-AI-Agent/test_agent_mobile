import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Round header button that opens (🔍) / closes (×) a screen's search.
/// Its fill eases in when open and the icon turns as it swaps.
class SearchToggleButton extends StatelessWidget {
  final bool isOpen;
  final VoidCallback onPressed;

  const SearchToggleButton({
    super.key,
    required this.isOpen,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final size = 40.w;
    return Tooltip(
      message: context.tr(
        isOpen ? LocaleKeys.common_closeSearch : LocaleKeys.common_search,
      ),
      child: Semantics(
        button: true,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          width: size,
          height: size,
          decoration: ShapeDecoration(
            color: isOpen ? c.primary : c.primary.withValues(alpha: 0),
            shape: CircleBorder(
              side: BorderSide(
                color: isOpen ? c.primary : c.outlineVariant,
                width: 1.5,
              ),
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  switchInCurve: Curves.easeOutBack,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, a) => RotationTransition(
                    turns: Tween(begin: -0.25, end: 0.0).animate(a),
                    child: ScaleTransition(
                      scale: a,
                      child: FadeTransition(opacity: a, child: child),
                    ),
                  ),
                  child: Icon(
                    isOpen ? Icons.close_rounded : Icons.search_rounded,
                    key: ValueKey(isOpen),
                    size: 18.sp,
                    color: isOpen ? c.surface : c.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
