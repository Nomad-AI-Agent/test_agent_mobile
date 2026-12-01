import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/core/styles/app_text_sizes.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';

class LoginSignUpRow extends StatelessWidget {
  const LoginSignUpRow({super.key, this.onSignUpTap});

  final VoidCallback? onSignUpTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: RichText(
        text: TextSpan(
          style: TextStyle(
            fontSize: AppTextSizes.sm.sp,
            color: context.colors.textSecondary,
          ),
          children: [
            const TextSpan(text: "Don't have an account? "),
            TextSpan(
              text: "Sign up",
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: context.colors.primary,
              ),
              recognizer: TapGestureRecognizer()..onTap = onSignUpTap,
            ),
          ],
        ),
      ),
    );
  }
}
