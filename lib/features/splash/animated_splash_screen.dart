import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/splash/widgets/splash_logo_tile.dart';
import 'package:test_agent_mobile/features/splash/widgets/splash_progress_bar.dart';
import 'package:test_agent_mobile/features/splash/widgets/splash_wordmark.dart';

/// Minimal branded splash: logo tile with a soft glow, staggered wordmark and
/// tagline (matching the website's "Nomad AI Agent · Quiet Intelligence"),
/// and a thin progress line at the bottom.
class AnimatedSplashScreen extends StatefulWidget {
  final Future<void> Function() onAnimationComplete;
  const AnimatedSplashScreen({super.key, required this.onAnimationComplete});

  @override
  State<AnimatedSplashScreen> createState() => _AnimatedSplashScreenState();
}

class _AnimatedSplashScreenState extends State<AnimatedSplashScreen>
    with TickerProviderStateMixin {
  static const _introDuration = Duration(milliseconds: 2400);

  late final AnimationController _intro;
  late final AnimationController _pulse;

  // Logo
  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  // Wordmark
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  // Tagline
  late final Animation<double> _taglineFade;
  late final Animation<Offset> _taglineSlide;
  // Bottom progress line
  late final Animation<double> _progress;

  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    _intro = AnimationController(vsync: this, duration: _introDuration);
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    CurvedAnimation interval(double begin, double end, [Curve? curve]) =>
        CurvedAnimation(
          parent: _intro,
          curve: Interval(begin, end, curve: curve ?? Curves.easeOutCubic),
        );

    _logoFade = interval(0.0, 0.35);
    _logoScale = Tween(
      begin: 0.82,
      end: 1.0,
    ).animate(interval(0.0, 0.45, Curves.easeOutBack));

    _titleFade = interval(0.25, 0.55);
    _titleSlide = Tween(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(interval(0.25, 0.6));

    _taglineFade = interval(0.4, 0.7);
    _taglineSlide = Tween(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(interval(0.4, 0.75));

    _progress = interval(0.1, 1.0, Curves.easeInOutCubic);

    _intro.forward().whenComplete(_finish);
  }

  Future<void> _finish() async {
    if (_navigated || !mounted) return;
    _navigated = true;
    await widget.onAnimationComplete();
  }

  @override
  void dispose() {
    _intro.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SplashLogoTile(
                    opacity: _logoFade,
                    scale: _logoScale,
                    pulse: _pulse,
                  ),
                  SizedBox(height: 28.h),
                  SplashWordmark(
                    titleOpacity: _titleFade,
                    titleOffset: _titleSlide,
                    taglineOpacity: _taglineFade,
                    taglineOffset: _taglineSlide,
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 48.h,
              child: Center(child: SplashProgressBar(progress: _progress)),
            ),
          ],
        ),
      ),
    );
  }
}
