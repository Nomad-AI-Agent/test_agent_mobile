import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Logo inside a rounded tile with a softly pulsing glow.
class SplashLogoTile extends StatelessWidget {
  final Animation<double> opacity;
  final Animation<double> scale;

  /// Repeating 0 → 1 → 0 animation that drives the glow.
  final Animation<double> pulse;

  const SplashLogoTile({
    super.key,
    required this.opacity,
    required this.scale,
    required this.pulse,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tileSize = 112.w;
    final logoSize = 64.w;

    return FadeTransition(
      opacity: opacity,
      child: ScaleTransition(
        scale: scale,
        child: AnimatedBuilder(
          animation: pulse,
          builder: (context, child) {
            final t = Curves.easeInOut.transform(pulse.value);
            return Container(
              width: tileSize,
              height: tileSize,
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(28.r),
                border: Border.all(color: colors.outlineVariant, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.06 + 0.08 * t),
                    blurRadius: 30 + 20 * t,
                    spreadRadius: 2 + 4 * t,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: child,
            );
          },
          child: Image.asset(
            context.logoAsset,
            width: logoSize,
            height: logoSize,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
