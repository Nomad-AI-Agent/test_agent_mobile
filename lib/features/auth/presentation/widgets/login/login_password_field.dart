import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/auth/data/helpers/form_validation.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/common/auth_text_field.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/login/forgot_password_link.dart';

class LoginPasswordField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback? onForgotPasswordTap;

  const LoginPasswordField({
    super.key,
    required this.controller,
    this.onForgotPasswordTap,
  });

  @override
  Widget build(BuildContext context) {
    return AuthTextField(
      label: context.tr(LocaleKeys.auth_fields_password_label),
      hint: '••••••••',
      icon: Icons.lock_outline_rounded,
      controller: controller,
      validator: validatePassword,
      isPassword: true,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.password],
      labelTrailing: ForgotPasswordLink(onTap: onForgotPasswordTap),
    );
  }
}
