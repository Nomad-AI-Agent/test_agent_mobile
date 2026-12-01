import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/logo_and_name.dart';

/// Brand mark on the left, "Skip" on the right (faded out when hidden).
class OnboardingTopBar extends StatelessWidget {
  final bool showSkip;
  final VoidCallback onSkip;

  const OnboardingTopBar({
    super.key,
    required this.showSkip,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 12.h, 12.w, 0),
      child: Row(
        children: [
          const LogoAndName(),
          const Spacer(),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: showSkip ? 1 : 0,
            child: TextButton(
              onPressed: showSkip ? onSkip : null,
              child: Text(
                'Skip',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
