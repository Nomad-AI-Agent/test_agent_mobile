import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Story-style segmented progress: past and current segments are filled.
class OnboardingProgress extends StatelessWidget {
  final int count;
  final int currentIndex;

  const OnboardingProgress({
    super.key,
    required this.count,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: List.generate(count, (i) {
        return Expanded(
          child: Container(
            height: 3.h,
            margin: EdgeInsets.symmetric(horizontal: 2.w),
            decoration: BoxDecoration(
              color: c.outlineVariant.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(99.r),
            ),
            child: AnimatedFractionallySizedBox(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              alignment: AlignmentDirectional.centerStart,
              widthFactor: i <= currentIndex ? 1 : 0,
              child: Container(
                decoration: BoxDecoration(
                  color: c.primary,
                  borderRadius: BorderRadius.circular(99.r),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
