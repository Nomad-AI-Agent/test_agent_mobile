import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';
import 'package:test_agent_mobile/features/projects/data/models/project_model.dart';
import 'package:test_agent_mobile/features/projects/presentation/widgets/project_monogram.dart';

/// Monogram, name, description and creation date.
class ProjectDetailsHeader extends StatelessWidget {
  final ProjectModel project;

  const ProjectDetailsHeader({super.key, required this.project});

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // ProjectModel.lastRunDate is read from the API's created_at_iso.
    final created = project.lastRunDate.toLocal();
    final description = project.description?.trim() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProjectMonogram(name: project.name, size: 56),
        SizedBox(height: 16.h),
        Text(
          'PROJECT',
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.6,
            color: c.textMuted,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          project.name,
          style: TextStyle(
            fontFamily: 'Newsreader',
            fontSize: 30.sp,
            height: 1.1,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
            color: c.onSurface,
          ),
        ),
        if (description.isNotEmpty) ...[
          SizedBox(height: 8.h),
          Text(
            description,
            style: TextStyle(
              fontSize: 14.sp,
              height: 1.5,
              color: c.textSecondary,
            ),
          ),
        ],
        SizedBox(height: 10.h),
        Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 13.sp,
              color: c.textMuted,
            ),
            SizedBox(width: 6.w),
            Text(
              'Created ${created.day} ${_months[created.month - 1]} ${created.year}',
              style: TextStyle(fontSize: 12.sp, color: c.textMuted),
            ),
          ],
        ),
      ],
    );
  }
}
