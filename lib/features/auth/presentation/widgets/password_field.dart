import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/core/styles/app_text_sizes.dart';
import 'package:test_agent_mobile/core/widgets/app_text_form_field.dart';
import 'package:test_agent_mobile/features/auth/data/helpers/form_validation.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';

class LoginPasswordField extends StatefulWidget {
  const LoginPasswordField({
    super.key,
    required this.controller,
    this.onForgotPasswordTap,
  });

  final TextEditingController controller;
  final VoidCallback? onForgotPasswordTap;

  @override
  State<LoginPasswordField> createState() => _LoginPasswordFieldState();
}

class _LoginPasswordFieldState extends State<LoginPasswordField> {
  bool obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Password",
              style: TextStyle(
                fontSize: AppTextSizes.sm.sp,
                fontWeight: FontWeight.w600,
                color: context.colors.textPrimary,
              ),
            ),
            GestureDetector(
              onTap: widget.onForgotPasswordTap,
              child: Text(
                "Forgot password?",
                style: TextStyle(
                  fontSize: AppTextSizes.sm.sp,
                  fontWeight: FontWeight.w500,
                  color: context.colors.primary,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        AppTextFormField(
          controller: widget.controller,
          validator: validatePassword,
          obscureText: obscurePassword,
          hintText: "••••••••",
          borderRadius: 12.r,
          enabledBorderColor: context.colors.outlineVariant,
          focusedBorderColor: context.colors.onSurface,
          backgroundColor: context.colors.surfaceContainerLow,
          textStyle: TextStyle(
            fontSize: AppTextSizes.base.sp,
            color: context.colors.textPrimary,
          ),
          suffixIcon: IconButton(
            icon: Icon(
              obscurePassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: context.colors.textMuted,
            ),
            onPressed: () {
              setState(() {
                obscurePassword = !obscurePassword;
              });
            },
          ),
        ),
      ],
    );
  }
}
