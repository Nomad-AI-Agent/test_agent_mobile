import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/latest_run_model.dart';
import 'package:test_agent_mobile/shared/runs/presentation/helpers/run_formatters.dart';

/// The user story plus the target URL(s) / roles.
class RunStoryCard extends StatelessWidget {
  final LatestRunModel run;

  const RunStoryCard({super.key, required this.run});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final targets = run.targets ?? const [];

    Widget chip(
      String text, {
      IconData icon = Icons.language_rounded,
      bool isUrl = false,
    }) => Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(99.r),
        border: Border.all(color: c.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.sp, color: c.textMuted),
          SizedBox(width: 5.w),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 220.w),
            // URLs read left to right, even in RTL layouts.
            child: Directionality(
              textDirection: isUrl
                  ? TextDirection.ltr
                  : Directionality.of(context),
              child: Text(
                text,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12.sp, color: c.textSecondary),
              ),
            ),
          ),
        ],
      ),
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: c.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr(LocaleKeys.runDetails_storyLabel),
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
              color: c.textMuted,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            run.story,
            style: TextStyle(
              fontSize: 14.sp,
              height: 1.5,
              color: c.textPrimary,
            ),
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: targets.isEmpty
                ? [chip(RunFormatters.shortUrl(run.url), isUrl: true)]
                : [
                    for (final t in targets)
                      (t.role?.isNotEmpty ?? false)
                          ? chip(
                              '${t.role} · ${RunFormatters.shortUrl(t.url)}',
                              icon: Icons.badge_outlined,
                            )
                          : chip(
                              RunFormatters.shortUrl(t.url),
                              icon: Icons.badge_outlined,
                              isUrl: true,
                            ),
                  ],
          ),
        ],
      ),
    );
  }
}
