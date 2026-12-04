import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// "By creating an account you agree to our Terms and Privacy Policy."
class RegisterTermsText extends StatelessWidget {
  final VoidCallback? onTermsTap;
  final VoidCallback? onPrivacyTap;

  const RegisterTermsText({super.key, this.onTermsTap, this.onPrivacyTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final link = TextStyle(
      fontWeight: FontWeight.w600,
      color: c.textPrimary,
      decoration: TextDecoration.underline,
      decorationColor: c.outlineVariant,
    );
    return Text.rich(
      TextSpan(
        style: TextStyle(fontSize: 12.sp, height: 1.5, color: c.textMuted),
        children: [
          TextSpan(text: context.tr(LocaleKeys.auth_register_terms_before)),
          TextSpan(
            text: context.tr(LocaleKeys.auth_register_terms_termsLink),
            style: link,
            recognizer: TapGestureRecognizer()..onTap = onTermsTap,
          ),
          TextSpan(text: context.tr(LocaleKeys.auth_register_terms_between)),
          TextSpan(
            text: context.tr(LocaleKeys.auth_register_terms_privacyLink),
            style: link,
            recognizer: TapGestureRecognizer()..onTap = onPrivacyTap,
          ),
          TextSpan(text: context.tr(LocaleKeys.auth_register_terms_after)),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
