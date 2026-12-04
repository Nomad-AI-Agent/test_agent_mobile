import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/shared/runs/presentation/helpers/run_formatters.dart';
import 'package:test_agent_mobile/features/projects/domain/entities/project_data.dart';
import 'package:test_agent_mobile/features/projects/presentation/widgets/project_monogram.dart';

class ProjectCard extends StatelessWidget {
  final ProjectData project;
  final VoidCallback? onTap;

  const ProjectCard({super.key, required this.project, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = project;
    final hasRuns = p.runsCount > 0;

    return Material(
      color: c.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: c.outlineVariant),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProjectMonogram(name: p.name),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    if (p.description.trim().isNotEmpty) ...[
                      SizedBox(height: 3.h),
                      Text(
                        p.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.sp,
                          height: 1.4,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: c.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(99.r),
                          ),
                          child: Text(
                            hasRuns
                                ? context.plural(
                                    LocaleKeys.projects_runsCount,
                                    p.runsCount,
                                  )
                                : context.tr(LocaleKeys.projects_noRunsYet),
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                        ...[
                          SizedBox(width: 10.w),
                          Icon(
                            Icons.schedule_rounded,
                            size: 12.sp,
                            color: c.textMuted,
                          ),
                          SizedBox(width: 4.w),
                          Flexible(
                            child: Text(
                              context.tr(
                                LocaleKeys.projects_createdAgo,
                                namedArgs: {
                                  'time': RunFormatters.timeAgo(p.createdAt),
                                },
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: c.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.only(start: 6.w, top: 12.h),
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 20.sp,
                  color: c.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
