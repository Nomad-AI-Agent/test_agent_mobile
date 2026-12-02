import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Thin progress line that fills as [progress] goes from 0 to 1.
class SplashProgressBar extends StatelessWidget {
  final Animation<double> progress;

  const SplashProgressBar({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final width = 72.w;
    return ClipRRect(
      borderRadius: BorderRadius.circular(2.r),
      child: SizedBox(
        width: width,
        height: 3.h,
        child: Stack(
          children: [
            Container(color: colors.outlineVariant.withValues(alpha: 0.5)),
            AnimatedBuilder(
              animation: progress,
              builder: (context, _) => Container(
                width: width * progress.value,
                color: colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
