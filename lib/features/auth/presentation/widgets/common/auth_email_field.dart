import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/auth/data/helpers/form_validation.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/common/auth_text_field.dart';

/// Email input shared by login and register.
class AuthEmailField extends StatelessWidget {
  final TextEditingController controller;

  const AuthEmailField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AuthTextField(
      label: context.tr(LocaleKeys.auth_fields_email_label),
      hint: 'name@company.com',
      icon: Icons.mail_outline_rounded,
      controller: controller,
      validator: validateEmail,
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email],
    );
  }
}
