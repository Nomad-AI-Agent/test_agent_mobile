import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Thin bar split into passed (green) and failed (red) steps.
class SequenceStepsBar extends StatelessWidget {
  final int passed;
  final int failed;

  const SequenceStepsBar({
    super.key,
    required this.passed,
    required this.failed,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final total = passed + failed;
    return ClipRRect(
      borderRadius: BorderRadius.circular(99.r),
      child: SizedBox(
        height: 4.h,
        child: total == 0
            ? Container(color: c.outlineVariant.withValues(alpha: 0.5))
            : Row(
                children: [
                  if (passed > 0)
                    Expanded(
                      flex: passed,
                      child: Container(color: c.pass),
                    ),
                  if (passed > 0 && failed > 0) SizedBox(width: 2.w),
                  if (failed > 0)
                    Expanded(
                      flex: failed,
                      child: Container(color: c.fail),
                    ),
                ],
              ),
      ),
    );
  }
}
