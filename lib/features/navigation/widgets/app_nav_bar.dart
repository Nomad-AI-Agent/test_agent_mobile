import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/navigation/widgets/nav_bar_item.dart';
import 'package:test_agent_mobile/features/navigation/widgets/nav_item_data.dart';

/// Floating dock navigation bar.
class AppNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppNavBar({super.key, required this.currentIndex, required this.onTap});

  static double get _dockHeight => 64.h;
  static double get _topGap => 8.h;
  static double get _bottomGap => 12.h;

  /// Total vertical space the bar takes, including the system gesture area.
  /// MainNavShell uses this to size the keyboard inset for the tab screens.
  static double totalHeight(BuildContext context) =>
      _dockHeight +
      _topGap +
      _bottomGap +
      MediaQuery.viewPaddingOf(context).bottom;

  void _select(int index) {
    if (index == currentIndex) return;
    HapticFeedback.selectionClick();
    onTap(index);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16.w,
        _topGap,
        16.w,
        _bottomGap + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Container(
        height: _dockHeight,
        padding: EdgeInsets.symmetric(horizontal: 9.w),
        decoration: BoxDecoration(
          color: c.surfaceContainerLow,
          borderRadius: BorderRadius.circular(32.r),
          border: Border.all(color: c.outlineVariant, width: 1),
          boxShadow: [
            BoxShadow(
              color: c.shadow,
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < navItems.length; i++)
              NavBarItem(
                data: navItems[i],
                isActive: i == currentIndex,
                onTap: () => _select(i),
              ),
          ],
        ),
      ),
    );
  }
}
