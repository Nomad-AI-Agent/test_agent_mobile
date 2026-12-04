import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:test_agent_mobile/shared/routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/shared/runs/domain/entity/sequence_item.dart';
import 'package:test_agent_mobile/shared/runs/presentation/helpers/run_formatters.dart';
import 'package:test_agent_mobile/shared/runs/presentation/widgets/sequence_meta_row.dart';
import 'package:test_agent_mobile/shared/runs/presentation/widgets/sequence_status_badge.dart';
import 'package:test_agent_mobile/shared/runs/presentation/widgets/sequence_status_icon.dart';
import 'package:test_agent_mobile/shared/runs/presentation/widgets/sequence_steps_bar.dart';

/// Run card used on the dashboard, History and project details.
/// Tapping opens the run (live view or report) unless [onTap] is given.
class SequenceCard extends StatelessWidget {
  final SequenceItem sequence;
  final VoidCallback? onTap;

  const SequenceCard({super.key, required this.sequence, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = sequence;

    return Material(
      color: c.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        onTap:
            onTap ??
            () => context.pushNamed(
              Routes.runDetails,
              pathParameters: {'id': sequence.id},
            ),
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
              SequenceStatusIcon(status: s.status),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        SequenceStatusBadge(status: s.status),
                      ],
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      RunFormatters.shortUrl(s.url),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.sp, color: c.textSecondary),
                    ),
                    SizedBox(height: 10.h),
                    SequenceStepsBar(
                      passed: s.passedSteps,
                      failed: s.failedSteps,
                    ),
                    SizedBox(height: 8.h),
                    SequenceMetaRow(
                      items: [
                        (
                          Icons.schedule_rounded,
                          RunFormatters.timeAgo(s.timestamp),
                        ),
                        (
                          Icons.timer_outlined,
                          RunFormatters.duration(s.durationSeconds),
                        ),
                        (
                          Icons.checklist_rounded,
                          context.tr(
                            LocaleKeys.shared_runs_stepCounts,
                            namedArgs: {
                              'passed': '${s.passedSteps}',
                              'failed': '${s.failedSteps}',
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
