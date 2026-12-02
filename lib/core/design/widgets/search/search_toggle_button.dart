import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Round header button that opens (🔍) / closes (×) a screen's search.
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
    return Tooltip(
      message: isOpen ? 'Close search' : 'Search',
      child: SizedBox(
        width: 40.w,
        height: 40.w,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.zero,
            shape: const CircleBorder(),
            backgroundColor: isOpen ? c.primary : Colors.transparent,
            side: BorderSide(
              color: isOpen ? c.primary : c.outlineVariant,
              width: 1.5,
            ),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, a) =>
                RotationTransition(turns: a, child: child),
            child: Icon(
              isOpen ? Icons.close_rounded : Icons.search_rounded,
              key: ValueKey(isOpen),
              size: 18.sp,
              color: isOpen ? c.surface : c.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
