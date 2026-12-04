import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/common/auth_text_field.dart';

class RegisterFullNameField extends StatelessWidget {
  final TextEditingController controller;

  const RegisterFullNameField({super.key, required this.controller});

  String? _validate(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) {
      return context.tr(LocaleKeys.auth_validation_fullNameRequired);
    }
    if (value.trim().length < 3) {
      return context.tr(LocaleKeys.auth_validation_fullNameTooShort);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AuthTextField(
      label: context.tr(LocaleKeys.auth_fields_fullName_label),
      hint: context.tr(LocaleKeys.auth_fields_fullName_hint),
      icon: Icons.person_outline_rounded,
      controller: controller,
      validator: (value) => _validate(context, value),
      keyboardType: TextInputType.name,
      autofillHints: const [AutofillHints.name],
    );
  }
}
