import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/run_section_card.dart';
import 'package:test_agent_mobile/features/run/presentation/widgets/section_label.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';

class NarrativeSection extends StatelessWidget {
  final TextEditingController controller;

  const NarrativeSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return RunSectionCard(
      sectionLabel: "02 — NARRATIVE",
      children: [
        const SectionLabel(
          icon: Icons.menu_book_outlined,
          title: "User Story",
          description:
              "Describe the user journey in natural language. The agent will interpret these instructions.",
        ),
        SizedBox(height: 12.h),
        TextField(
          controller: controller,
          maxLines: 5,
          minLines: 5,
          style: TextStyle(fontSize: 14.sp, color: context.colors.onSurface),
          decoration: InputDecoration(
            hintText:
                "User tries to log in with valid credentials, navigates to the dashboard, and verifies their profile information is displayed correctly...",
            hintStyle: TextStyle(
              fontSize: 14.sp,
              color: context.colors.textMuted,
            ),
            filled: true,
            fillColor: context.colors.surface,
            contentPadding: EdgeInsets.all(14.w),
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
              borderSide: BorderSide(
                color: context.colors.onSurface,
                width: 1.2,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
