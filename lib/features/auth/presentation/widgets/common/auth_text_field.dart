import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Labelled input used across auth screens: label (+ optional trailing link)
/// above a filled field with a leading icon. Set [isPassword] for an obscured
/// field with a show/hide toggle.
class AuthTextField extends StatefulWidget {
  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final bool isPassword;

  /// Optional widget at the end of the label row, e.g. "Forgot password?".
  final Widget? labelTrailing;

  const AuthTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.validator,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.isPassword = false,
    this.labelTrailing,
  });

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  bool _obscure = true;

  OutlineInputBorder _border(Color color, [double width = 1.5]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.label,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
            ),
            if (widget.labelTrailing != null) widget.labelTrailing!,
          ],
        ),
        SizedBox(height: 8.h),
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          obscureText: widget.isPassword && _obscure,
          // Never suggested, corrected or learned by the keyboard.
          autocorrect: !widget.isPassword,
          enableSuggestions: !widget.isPassword,
          enableIMEPersonalizedLearning: !widget.isPassword,
          cursorColor: c.primary,
          style: TextStyle(fontSize: 15.sp, color: c.textPrimary),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: TextStyle(fontSize: 15.sp, color: c.textMuted),
            filled: true,
            fillColor: c.surfaceContainerLow,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 16.h,
            ),
            prefixIcon: Icon(widget.icon, size: 20.sp, color: c.textMuted),
            suffixIcon: widget.isPassword
                ? IconButton(
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20.sp,
                      color: c.textMuted,
                    ),
                  )
                : null,
            errorStyle: TextStyle(fontSize: 12.sp, color: c.fail),
            border: _border(c.outlineVariant),
            enabledBorder: _border(c.outlineVariant),
            focusedBorder: _border(c.primary),
            errorBorder: _border(c.fail),
            focusedErrorBorder: _border(c.fail),
          ),
        ),
      ],
    );
  }
}
