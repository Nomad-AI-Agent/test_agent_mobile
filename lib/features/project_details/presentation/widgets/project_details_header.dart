import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/projects/data/models/project_model.dart';
import 'package:test_agent_mobile/features/projects/presentation/widgets/project_monogram.dart';

/// Monogram, name, description and creation date.
class ProjectDetailsHeader extends StatelessWidget {
  final ProjectModel project;

  const ProjectDetailsHeader({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final created = project.createdAt.toLocal();
    final description = project.description?.trim() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProjectMonogram(name: project.name, size: 56),
        SizedBox(height: 16.h),
        Text(
          context.tr(LocaleKeys.projectDetails_eyebrow),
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
              context.tr(
                LocaleKeys.projectDetails_createdOn,
                namedArgs: {
                  'date': DateFormat(
                    'd MMM y',
                    context.locale.toString(),
                  ).format(created),
                },
              ),
              style: TextStyle(fontSize: 12.sp, color: c.textMuted),
            ),
          ],
        ),
      ],
    );
  }
}
