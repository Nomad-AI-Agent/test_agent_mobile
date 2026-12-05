import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/splash/widgets/fade_slide_in.dart';

/// "Nomad" in Newsreader with the website tagline below, each animated in
/// with its own fade/slide.
class SplashWordmark extends StatelessWidget {
  final Animation<double> titleOpacity;
  final Animation<Offset> titleOffset;
  final Animation<double> taglineOpacity;
  final Animation<Offset> taglineOffset;

  const SplashWordmark({
    super.key,
    required this.titleOpacity,
    required this.titleOffset,
    required this.taglineOpacity,
    required this.taglineOffset,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FadeSlideIn(
          opacity: titleOpacity,
          offset: titleOffset,
          child: Text(
            'Nomad',
            style: TextStyle(
              fontFamily: 'Newsreader',
              fontSize: 34.sp,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.5,
              color: colors.onSurface,
            ),
          ),
        ),
        SizedBox(height: 6.h),
        FadeSlideIn(
          opacity: taglineOpacity,
          offset: taglineOffset,
          child: Text(
            context.tr(LocaleKeys.splash_tagline),
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
              letterSpacing: 3,
              color: colors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}
