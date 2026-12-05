import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';

/// Loading placeholder that sweeps a soft highlight across [Bone]s, shaped
/// like the content on its way (instead of a spinner).
///
/// One [Shimmer] drives every [ShimmerArea] below it, so all the cards of a
/// skeleton sweep together. Screen readers hear a single "Loading…". With
/// "reduce motion" on, the bones stay still.
class Shimmer extends StatefulWidget {
  final Widget child;

  const Shimmer({super.key, required this.child});

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.tr(LocaleKeys.common_loading),
      liveRegion: true,
      child: ExcludeSemantics(
        child: _ShimmerScope(animation: _controller, child: widget.child),
      ),
    );
  }
}

class _ShimmerScope extends InheritedWidget {
  final Animation<double> animation;

  const _ShimmerScope({required this.animation, required super.child});

  @override
  bool updateShouldNotify(_ShimmerScope old) => old.animation != animation;
}

/// Paints the moving highlight over the [Bone]s inside it (anything else
/// drawn inside is recolored too, so put card backgrounds outside it).
class ShimmerArea extends StatelessWidget {
  final Widget child;

  const ShimmerArea({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_ShimmerScope>();
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = c.surfaceContainerHighest;
    final highlight = Color.lerp(base, Colors.white, dark ? 0.12 : 0.6)!;
    final animation = scope?.animation ?? const AlwaysStoppedAnimation(0.0);
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) => LinearGradient(
          colors: [base, highlight, base],
          stops: const [0.35, 0.5, 0.65],
          // Sweeps in reading direction: from before the start to past the end.
          transform: _Slide(animation.value, rtl: rtl),
        ).createShader(bounds),
        child: child,
      ),
    );
  }
}

class _Slide extends GradientTransform {
  final double t;
  final bool rtl;

  const _Slide(this.t, {required this.rtl});

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final dx = bounds.width * (t * 2 - 1);
    return Matrix4.translationValues(rtl ? -dx : dx, 0, 0);
  }
}

/// A placeholder shape: a line of text, an avatar, an image.
class Bone extends StatelessWidget {
  final double? width;
  final double height;
  final double? radius;
  final bool circle;

  const Bone({
    super.key,
    this.width,
    required this.height,
    this.radius,
    this.circle = false,
  });

  /// A line of text roughly [fontSize] tall ([width] null = full width).
  const Bone.line({super.key, required double fontSize, this.width})
    : height = fontSize,
      radius = null,
      circle = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHighest,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle
            ? null
            : BorderRadius.circular(radius ?? (height / 2).clamp(4, 10)),
      ),
    );
  }
}

/// The app's card frame (fill + border) with shimmering [child] bones.
class SkeletonCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? radius;

  const SkeletonCard({
    super.key,
    required this.child,
    this.padding,
    this.radius,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: padding ?? EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(radius ?? 18.r),
        border: Border.all(color: c.outlineVariant),
      ),
      child: ShimmerArea(child: child),
    );
  }
}
