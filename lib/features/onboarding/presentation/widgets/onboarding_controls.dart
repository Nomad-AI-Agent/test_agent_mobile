import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/onboarding_back_button.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/onboarding_next_button.dart';

/// Bottom row: round back button + main Next / Get started button.
class OnboardingControls extends StatelessWidget {
  final bool isFirstPage;
  final bool isLastPage;
  final VoidCallback onBack;
  final VoidCallback onNext;

  const OnboardingControls({
    super.key,
    required this.isFirstPage,
    required this.isLastPage,
    required this.onBack,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 24.h),
      child: Row(
        children: [
          OnboardingBackButton(visible: !isFirstPage, onPressed: onBack),
          SizedBox(width: 12.w),
          Expanded(
            child: OnboardingNextButton(
              isFirstPage: isFirstPage,
              isLastPage: isLastPage,
              onPressed: onNext,
            ),
          ),
        ],
      ),
    );
  }
}
