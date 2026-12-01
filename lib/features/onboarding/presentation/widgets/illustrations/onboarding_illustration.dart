import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/onboarding/data/onboarding_page_model.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/illustrations/intro_illustration.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/illustrations/url_illustration.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/illustrations/explore_illustration.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/illustrations/live_illustration.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/illustrations/report_illustration.dart';

/// Code-drawn, theme-aware illustration for each onboarding page.
class OnboardingIllustration extends StatelessWidget {
  final OnboardingVisual visual;

  const OnboardingIllustration({super.key, required this.visual});

  @override
  Widget build(BuildContext context) {
    final child = switch (visual) {
      OnboardingVisual.intro => const IntroIllustration(),
      OnboardingVisual.url => const UrlIllustration(),
      OnboardingVisual.explore => const ExploreIllustration(),
      OnboardingVisual.live => const LiveIllustration(),
      OnboardingVisual.report => const ReportIllustration(),
    };
    // Fixed design size, scaled down on small screens.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(width: 300.w, height: 260.h, child: child),
    );
  }
}
