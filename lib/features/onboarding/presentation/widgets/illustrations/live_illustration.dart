import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/illustrations/run_status_badge.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/illustrations/run_card.dart';

class LiveIllustration extends StatelessWidget {
  const LiveIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 280.w,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RunCard(
              title: context.tr(
                LocaleKeys.onboarding_illustration_checkoutFlow,
              ),
              meta:
                  '${context.tr(LocaleKeys.onboarding_illustration_stepOf, namedArgs: {'current': '6', 'total': '9'})} · 0:42',
              status: RunStatus.running,
              progress: 0.66,
            ),
            SizedBox(height: 10.h),
            RunCard(
              title: context.tr(LocaleKeys.onboarding_illustration_loginSignUp),
              meta:
                  '${context.plural(LocaleKeys.onboarding_illustration_stepCount, 12)} · 1:08',
              status: RunStatus.pass,
              progress: 1,
            ),
            SizedBox(height: 10.h),
            RunCard(
              title: context.tr(
                LocaleKeys.onboarding_illustration_searchResults,
              ),
              meta: context.tr(
                LocaleKeys.onboarding_illustration_failedAtStep,
                namedArgs: {'step': '4'},
              ),
              status: RunStatus.fail,
              progress: 0.45,
            ),
          ],
        ),
      ),
    );
  }
}
