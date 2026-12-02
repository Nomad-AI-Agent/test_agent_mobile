import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/features/projects/data/helper/app_inout_decoration.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

class LabeledFormField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final String? helperText;
  final int maxLines;
  final String? Function(String?)? validator;

  const LabeledFormField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.helperText,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w500,
            color: context.colors.textSecondary,
          ),
        ),
        SizedBox(height: 6.h),
        TextFormField(
          cursorColor: context.colors.primary,
          controller: controller,
          maxLines: maxLines,
          style: TextStyle(fontSize: 14.sp, color: context.colors.onSurface),
          decoration: buildFormFieldDecoration(context, hint),
          validator: validator,
        ),
        if (helperText != null) ...[
          SizedBox(height: 6.h),
          Text(
            helperText!,
            style: TextStyle(fontSize: 12.sp, color: context.colors.textMuted),
          ),
        ],
      ],
    );
  }
}
