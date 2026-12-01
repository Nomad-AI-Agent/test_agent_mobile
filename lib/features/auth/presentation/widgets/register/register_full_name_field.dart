import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/common/auth_text_field.dart';

class RegisterFullNameField extends StatelessWidget {
  final TextEditingController controller;

  const RegisterFullNameField({super.key, required this.controller});

  String? _validate(String? value) {
    if (value == null || value.trim().isEmpty) return 'Full name is required';
    if (value.trim().length < 3) return 'Full name is too short';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AuthTextField(
      label: 'Full name',
      hint: 'Jane Doe',
      icon: Icons.person_outline_rounded,
      controller: controller,
      validator: _validate,
      keyboardType: TextInputType.name,
      autofillHints: const [AutofillHints.name],
    );
  }
}
