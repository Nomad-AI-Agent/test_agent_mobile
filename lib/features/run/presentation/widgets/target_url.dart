// lib/features/run/presentation/widgets/target_url_input.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';

class TargetUrlInput extends StatelessWidget {
  final TextEditingController controller;

  const TargetUrlInput({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: TextStyle(fontSize: 14.sp, color: context.colors.onSurface),
      decoration: InputDecoration(
        hintText: "https://example.com",
        hintStyle: TextStyle(fontSize: 14.sp, color: context.colors.textMuted),
        filled: true,
        fillColor: context.colors.surface,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(color: context.colors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(color: context.colors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(color: context.colors.onSurface, width: 1.2),
        ),
      ),
    );
  }
}
