import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/run_input_decoration.dart';

class TargetUrlInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;

  /// Shown under the field (already translated).
  final String? errorText;

  const TargetUrlInput({
    super.key,
    required this.controller,
    this.hint = 'https://your-app.com',
    this.onChanged,
    this.focusNode,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      keyboardType: TextInputType.url,
      autocorrect: false,
      // URLs read left to right, even in RTL layouts.
      textDirection: TextDirection.ltr,
      style: TextStyle(fontSize: 14.sp, color: context.colors.textPrimary),
      decoration: runInputDecoration(
        context,
        hint: hint,
        icon: Icons.language_rounded,
        errorText: errorText,
      ),
    );
  }
}
