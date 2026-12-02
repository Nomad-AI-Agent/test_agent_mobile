import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/register/password_strength.dart';

/// Three animated segments colored by strength, plus a hint / strength label.
class PasswordStrengthIndicator extends StatelessWidget {
  final PasswordStrength strength;

  const PasswordStrengthIndicator({super.key, required this.strength});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (filled, color, label) = switch (strength) {
      PasswordStrength.empty => (0, c.outlineVariant, 'At least 8 characters'),
      PasswordStrength.weak => (1, c.fail, 'Weak password'),
      PasswordStrength.medium => (2, c.warn, 'Medium — add numbers or symbols'),
      PasswordStrength.strong => (3, c.pass, 'Strong password'),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(3, (i) {
            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: EdgeInsets.only(right: i != 2 ? 6.w : 0),
                height: 4.h,
                decoration: BoxDecoration(
                  color: i < filled
                      ? color
                      : c.outlineVariant.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(99.r),
                ),
              ),
            );
          }),
        ),
        SizedBox(height: 6.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: strength == PasswordStrength.empty ? c.textMuted : color,
          ),
        ),
      ],
    );
  }
}
