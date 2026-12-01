import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/widgets/app_text_form_field.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';

class RegisterUsernameField extends StatelessWidget {
  const RegisterUsernameField({super.key, required this.controller});

  final TextEditingController controller;

  String? _validate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Username is required';
    }
    if (value.trim().length < 3) {
      return 'Username is too short';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AppTextFormField(
      controller: controller,
      validator: _validate,
      hintText: "Username",
      borderRadius: 12,
      enabledBorderColor: context.colors.outlineVariant,
      focusedBorderColor: context.colors.onSurface,
      backgroundColor: context.colors.surfaceContainerLow,
      keyboardType: TextInputType.text,
    );
  }
}
