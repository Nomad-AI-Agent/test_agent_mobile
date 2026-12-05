import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/illustrations/illustration_panel.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/illustrations/run_status_badge.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/illustrations/report_stat.dart';

class ReportIllustration extends StatelessWidget {
  const ReportIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final mono = TextStyle(
      fontFamily: 'monospace',
      fontSize: 10.sp,
      height: 1.6,
      color: c.textSecondary,
    );
    return Center(
      child: IllustrationPanel(
        child: SizedBox(
          width: 268.w,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    context.tr(LocaleKeys.onboarding_illustration_runReport),
                    style: TextStyle(
                      fontFamily: 'Newsreader',
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  const RunStatusBadge(RunStatus.pass),
                ],
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  ReportStat(
                    value: '18',
                    label: context.tr(
                      LocaleKeys.onboarding_illustration_passed,
                    ),
                    color: c.pass,
                  ),
                  SizedBox(width: 8.w),
                  ReportStat(
                    value: '2',
                    label: context.tr(
                      LocaleKeys.onboarding_illustration_failed,
                    ),
                    color: c.fail,
                  ),
                  SizedBox(width: 8.w),
                  ReportStat(
                    value: '24',
                    label: context.tr(LocaleKeys.onboarding_illustration_shots),
                    color: c.textPrimary,
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: c.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: c.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('✓ navigate  /checkout', style: mono),
                    Text('✓ fill      #email', style: mono),
                    Text(
                      '✗ assert    total = \$42.00',
                      style: mono.copyWith(color: c.fail),
                    ),
                    Text(
                      '  ${context.tr(LocaleKeys.onboarding_illustration_screenshotSaved)} · 0:31',
                      style: mono,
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
