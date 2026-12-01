import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/widgets/app_text_form_field.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';

class RegisterFullNameField extends StatelessWidget {
  const RegisterFullNameField({super.key, required this.controller});

  final TextEditingController controller;

  String? _validate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required';
    }
    if (value.trim().length < 3) {
      return 'Full name is too short';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AppTextFormField(
      controller: controller,
      validator: _validate,
      hintText: "Full name",
      borderRadius: 12,
      enabledBorderColor: context.colors.outlineVariant,
      focusedBorderColor: context.colors.onSurface,
      backgroundColor: context.colors.surfaceContainerLow,
      keyboardType: TextInputType.name,
    );
  }
}
