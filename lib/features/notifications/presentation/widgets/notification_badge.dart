import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Small count bubble for the bell ("9+" above nine).
class NotificationBadge extends StatelessWidget {
  final int count;

  const NotificationBadge({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedScale(
      duration: const Duration(milliseconds: 200),
      scale: count > 0 ? 1 : 0,
      child: Container(
        constraints: BoxConstraints(minWidth: 17.w),
        height: 17.w,
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: c.fail,
          borderRadius: BorderRadius.circular(99.r),
          border: Border.all(color: c.surface, width: 1.5),
        ),
        child: Text(
          count > 9 ? '9+' : '$count',
          style: TextStyle(
            fontSize: 9.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
