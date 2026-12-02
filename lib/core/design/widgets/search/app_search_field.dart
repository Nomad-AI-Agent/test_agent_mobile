import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// The app's single search input style, used by History and Projects.
/// Shows a clear (×) button while it has text.
class AppSearchField extends StatefulWidget {
  final String hint;
  final ValueChanged<String> onChanged;
  final String initialValue;
  final bool autofocus;

  const AppSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.initialValue = '',
    this.autofocus = false,
  });

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
    setState(() {});
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14.r),
    borderSide: BorderSide(color: color, width: 1.5),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TextField(
      controller: _controller,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      onChanged: (value) {
        widget.onChanged(value);
        setState(() {}); // toggle the clear button
      },
      cursorColor: c.primary,
      style: TextStyle(fontSize: 14.sp, color: c.textPrimary),
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: TextStyle(fontSize: 14.sp, color: c.textMuted),
        prefixIcon: Icon(Icons.search_rounded, size: 20.sp, color: c.textMuted),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                onPressed: _clear,
                icon: Icon(
                  Icons.close_rounded,
                  size: 18.sp,
                  color: c.textMuted,
                ),
              ),
        filled: true,
        fillColor: c.surfaceContainerLow,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(vertical: 14.h),
        border: _border(c.outlineVariant),
        enabledBorder: _border(c.outlineVariant),
        focusedBorder: _border(c.primary),
      ),
    );
  }
}
