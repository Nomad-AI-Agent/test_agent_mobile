import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/navigation/widgets/live_dot.dart';
import 'package:test_agent_mobile/features/navigation/widgets/nav_item_data.dart';

/// One tab. Inactive: icon only. Active: grows into a filled pill showing
/// the icon and label.
class NavBarItem extends StatelessWidget {
  final NavItemData data;
  final bool isActive;
  final VoidCallback onTap;

  const NavBarItem({
    super.key,
    required this.data,
    required this.isActive,
    required this.onTap,
  });

  static const _duration = Duration(milliseconds: 320);
  static const _curve = Curves.easeOutCubic;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final label = context.tr(data.labelKey);

    return Semantics(
      button: true,
      selected: isActive,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: _duration,
          curve: _curve,
          height: 46.h,
          padding: EdgeInsets.symmetric(horizontal: isActive ? 14.w : 10.w),
          decoration: BoxDecoration(
            color: isActive ? c.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(99.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      isActive ? data.activeIcon : data.icon,
                      key: ValueKey(isActive),
                      size: 22.sp,
                      color: isActive ? c.surface : c.textMuted,
                    ),
                  ),
                  if (data.showLiveDot && !isActive)
                    PositionedDirectional(
                      top: -6.h,
                      end: -7.w,
                      child: const LiveDot(),
                    ),
                ],
              ),
              // Label slides open on the active tab.
              AnimatedSize(
                duration: _duration,
                curve: _curve,
                child: isActive
                    ? Padding(
                        padding: EdgeInsetsDirectional.only(start: 8.w),
                        child: Text(
                          label,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: c.surface,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
