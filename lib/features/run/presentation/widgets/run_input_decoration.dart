import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Shared look for every input on the Run screen.
InputDecoration runInputDecoration(
  BuildContext context, {
  required String hint,
  IconData? icon,
  Widget? suffix,
  String? errorText,
}) {
  final c = context.colors;
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14.r),
    borderSide: BorderSide(color: color, width: 1.5),
  );
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(fontSize: 14.sp, color: c.textMuted),
    filled: true,
    fillColor: c.surface,
    isDense: true,
    contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
    prefixIcon: icon == null
        ? null
        : Icon(icon, size: 18.sp, color: c.textMuted),
    suffixIcon: suffix,
    border: border(c.outlineVariant),
    enabledBorder: border(c.outlineVariant),
    focusedBorder: border(c.primary),
    errorText: errorText,
    errorMaxLines: 3,
    errorStyle: TextStyle(fontSize: 12.sp, color: c.fail, height: 1.3),
    errorBorder: border(c.fail),
    focusedErrorBorder: border(c.fail),
  );
}
