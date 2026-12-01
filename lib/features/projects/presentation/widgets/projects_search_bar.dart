import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/features/projects/presentation/logic/project_provider.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';

class ProjectsSearchBar extends ConsumerWidget {
  const ProjectsSearchBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextField(
      onChanged: (value) =>
          ref.read(searchQueryProvider.notifier).state = value,
      cursorColor: context.colors.primary,
      style: TextStyle(fontSize: 14.sp, color: context.colors.onSurface),
      decoration: InputDecoration(
        hintText: "Search projects...",
        hintStyle: TextStyle(fontSize: 14.sp, color: context.colors.textMuted),
        prefixIcon: Icon(
          Icons.search,
          size: 20.sp,
          color: context.colors.textMuted,
        ),
        filled: true,
        fillColor: context.colors.surfaceContainerLow,
        contentPadding: EdgeInsets.symmetric(vertical: 12.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(
            color: context.colors.outlineVariant,
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(
            color: context.colors.outlineVariant,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(color: context.colors.primary, width: 1.5),
        ),
      ),
    );
  }
}
