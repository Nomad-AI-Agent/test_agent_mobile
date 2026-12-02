import 'package:test_agent_mobile/shared/runs/domain/entity/run_status.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Pass ✓, fail ✗, or a spinner (while live) / dot (otherwise).
class StepStatusIcon extends StatelessWidget {
  final String? status;
  final bool isLive;

  const StepStatusIcon({super.key, required this.status, required this.isLive});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final size = 26.w;
    final s = RunStatus.parse(status);

    Widget circle(Color bg, Widget child) => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: child,
    );

    if (s == RunStatus.pass) {
      return circle(
        c.passDim,
        Icon(Icons.check_rounded, size: 15.sp, color: c.pass),
      );
    }
    if (s == RunStatus.fail) {
      return circle(
        c.failDim,
        Icon(Icons.close_rounded, size: 15.sp, color: c.fail),
      );
    }
    if (isLive) {
      return circle(
        c.warnDim,
        SizedBox(
          width: 12.w,
          height: 12.w,
          child: CircularProgressIndicator(strokeWidth: 1.8, color: c.warn),
        ),
      );
    }
    return circle(
      c.surfaceContainerHighest,
      Container(
        width: 6.w,
        height: 6.w,
        decoration: BoxDecoration(color: c.textMuted, shape: BoxShape.circle),
      ),
    );
  }
}
