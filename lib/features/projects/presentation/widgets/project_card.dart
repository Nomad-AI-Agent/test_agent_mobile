import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/features/projects/domain/entities/project_data.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';

class ProjectCard extends StatelessWidget {
  final ProjectData project;
  final VoidCallback? onTap;

  const ProjectCard({super.key, required this.project, this.onTap});

  String _formatDate(DateTime date) {
    return "${date.month}/${date.day}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: context.colors.outlineVariant, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.folder, size: 18.sp, color: context.colors.primary),
                SizedBox(width: 8.w),
                Text(
                  project.name,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontFamily: "newsreader",
                    fontWeight: FontWeight.w600,
                    color: context.colors.textPrimary,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Text(
              project.description,
              style: TextStyle(
                fontSize: 14.sp,
                color: context.colors.textSecondary,
              ),
            ),
            SizedBox(height: 14.h),
            Row(
              children: [
                Icon(
                  Icons.play_circle_outline,
                  size: 16.sp,
                  color: context.colors.textMuted,
                ),
                SizedBox(width: 4.w),
                Text(
                  "${project.runsCount} run${project.runsCount == 1 ? '' : 's'}",
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: context.colors.textMuted,
                  ),
                ),
                SizedBox(width: 16.w),
                Icon(
                  Icons.access_time,
                  size: 16.sp,
                  color: context.colors.textMuted,
                ),
                SizedBox(width: 4.w),
                Text(
                  _formatDate(project.lastRunDate),
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: context.colors.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
