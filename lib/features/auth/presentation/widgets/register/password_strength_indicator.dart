import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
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
      PasswordStrength.empty => (
        0,
        c.outlineVariant,
        context.tr(LocaleKeys.auth_strength_hint, namedArgs: {'min': '8'}),
      ),
      PasswordStrength.weak => (
        1,
        c.fail,
        context.tr(LocaleKeys.auth_strength_weak),
      ),
      PasswordStrength.medium => (
        2,
        c.warn,
        context.tr(LocaleKeys.auth_strength_medium),
      ),
      PasswordStrength.strong => (
        3,
        c.pass,
        context.tr(LocaleKeys.auth_strength_strong),
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(3, (i) {
            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: EdgeInsetsDirectional.only(end: i != 2 ? 6.w : 0),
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
