import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Circular gauge that animates up to [fraction] (0..1), with [label] inside.
class SuccessRing extends StatelessWidget {
  final double fraction;
  final String label;

  const SuccessRing({super.key, required this.fraction, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final size = 96.w;
    final color = fraction >= 0.8
        ? c.pass
        : fraction >= 0.5
        ? c.warn
        : c.fail;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: fraction),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(
            value: value,
            color: color,
            track: c.outlineVariant.withValues(alpha: 0.5),
            stroke: 9.w,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Newsreader',
                fontSize: 24.sp,
                fontWeight: FontWeight.w600,
                color: c.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double value;
  final Color color;
  final Color track;
  final double stroke;

  _RingPainter({
    required this.value,
    required this.color,
    required this.track,
    required this.stroke,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arc = rect.deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arc, 0, math.pi * 2, false, base..color = track);
    if (value > 0) {
      canvas.drawArc(
        arc,
        -math.pi / 2,
        math.pi * 2 * value,
        false,
        base..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color || old.track != track;
}
