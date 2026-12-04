import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/common/auth_text_field.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/register/password_strength.dart';
import 'package:test_agent_mobile/features/auth/presentation/widgets/register/password_strength_indicator.dart';

/// Password input with a live strength meter.
class RegisterPasswordField extends StatefulWidget {
  final TextEditingController controller;

  const RegisterPasswordField({super.key, required this.controller});

  @override
  State<RegisterPasswordField> createState() => _RegisterPasswordFieldState();
}

class _RegisterPasswordFieldState extends State<RegisterPasswordField> {
  PasswordStrength _strength = PasswordStrength.empty;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
  }

  void _onChanged() {
    final next = calculatePasswordStrength(widget.controller.text);
    if (next != _strength) setState(() => _strength = next);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    super.dispose();
  }

  String? _validate(String? value) {
    if (value == null || value.isEmpty) {
      return context.tr(LocaleKeys.auth_validation_passwordRequired);
    }
    if (value.length < 8) {
      return context.tr(
        LocaleKeys.auth_validation_passwordTooShort,
        namedArgs: {'min': '8'},
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthTextField(
          label: context.tr(LocaleKeys.auth_fields_password_label),
          hint: context.tr(LocaleKeys.auth_fields_password_createHint),
          icon: Icons.lock_outline_rounded,
          controller: widget.controller,
          validator: _validate,
          isPassword: true,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.newPassword],
        ),
        SizedBox(height: 10.h),
        PasswordStrengthIndicator(strength: _strength),
      ],
    );
  }
}
