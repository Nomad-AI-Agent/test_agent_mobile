import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/common/auth_text_field.dart';

class RegisterUsernameField extends StatelessWidget {
  final TextEditingController controller;

  const RegisterUsernameField({super.key, required this.controller});

  String? _validate(String? value) {
    if (value == null || value.trim().isEmpty) return 'Username is required';
    if (value.trim().length < 3) return 'Username is too short';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AuthTextField(
      label: 'Username',
      hint: 'janedoe',
      icon: Icons.alternate_email_rounded,
      controller: controller,
      validator: _validate,
      autofillHints: const [AutofillHints.newUsername],
    );
  }
}
