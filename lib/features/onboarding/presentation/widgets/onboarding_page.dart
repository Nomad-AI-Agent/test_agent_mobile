import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/onboarding/data/onboarding_page_model.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/illustrations/onboarding_illustration.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/onboarding_page_text.dart';

/// One onboarding page: illustration on top, text below. The active page
/// scales its illustration to full size and slides/fades its text in.
class OnboardingPage extends StatelessWidget {
  final OnboardingPageModel data;
  final bool isActive;

  const OnboardingPage({super.key, required this.data, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Center(
              child: AnimatedScale(
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                scale: isActive ? 1 : 0.92,
                child: OnboardingIllustration(visual: data.visual),
              ),
            ),
          ),
          AnimatedSlide(
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            offset: isActive ? Offset.zero : const Offset(0, 0.08),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 350),
              opacity: isActive ? 1 : 0,
              child: OnboardingPageText(data: data),
            ),
          ),
        ],
      ),
    );
  }
}
