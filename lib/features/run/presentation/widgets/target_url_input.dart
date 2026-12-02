import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/run_input_decoration.dart';

class TargetUrlInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;

  const TargetUrlInput({
    super.key,
    required this.controller,
    this.hint = 'https://your-app.com',
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.url,
      autocorrect: false,
      style: TextStyle(fontSize: 14.sp, color: context.colors.textPrimary),
      decoration: runInputDecoration(
        context,
        hint: hint,
        icon: Icons.language_rounded,
      ),
    );
  }
}
