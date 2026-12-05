import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/onboarding/data/onboarding_page_model.dart';

/// Eyebrow label, serif title and description for an onboarding page.
class OnboardingPageText extends StatelessWidget {
  final OnboardingPageModel data;

  const OnboardingPageText({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr(data.eyebrow),
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.6,
            color: c.textMuted,
          ),
        ),
        SizedBox(height: 10.h),
        Text(
          context.tr(data.title),
          style: TextStyle(
            fontFamily: 'Newsreader',
            fontSize: 32.sp,
            height: 1.1,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
            color: c.onSurface,
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          context.tr(data.description),
          style: TextStyle(
            fontSize: 15.sp,
            height: 1.5,
            color: c.textSecondary,
          ),
        ),
        SizedBox(height: 16.h),
      ],
    );
  }
}
