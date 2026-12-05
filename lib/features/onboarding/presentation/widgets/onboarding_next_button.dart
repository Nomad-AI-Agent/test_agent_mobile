import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Main pill button: "Take the tour" → "Next" → "Get started".
class OnboardingNextButton extends StatelessWidget {
  final bool isFirstPage;
  final bool isLastPage;
  final VoidCallback onPressed;

  const OnboardingNextButton({
    super.key,
    required this.isFirstPage,
    required this.isLastPage,
    required this.onPressed,
  });

  String get _labelKey => isFirstPage
      ? LocaleKeys.onboarding_takeTour
      : isLastPage
      ? LocaleKeys.onboarding_getStarted
      : LocaleKeys.onboarding_next;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: 52.h,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(99.r),
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Row(
            key: ValueKey(_labelKey),
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                context.tr(_labelKey),
                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600),
              ),
              SizedBox(width: 8.w),
              Icon(
                isLastPage
                    ? Icons.rocket_launch_rounded
                    : Icons.arrow_forward_rounded,
                size: 18.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
