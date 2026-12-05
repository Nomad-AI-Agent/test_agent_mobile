import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

enum RunStatus { pass, fail, running }

class RunStatusBadge extends StatelessWidget {
  final RunStatus status;

  const RunStatusBadge(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (labelKey, fg, bg) = switch (status) {
      RunStatus.pass => (
        LocaleKeys.onboarding_illustration_statusPass,
        c.pass,
        c.passDim,
      ),
      RunStatus.fail => (
        LocaleKeys.onboarding_illustration_statusFail,
        c.fail,
        c.failDim,
      ),
      RunStatus.running => (
        LocaleKeys.onboarding_illustration_statusLive,
        c.warn,
        c.warnDim,
      ),
    };
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99.r),
      ),
      child: Text(
        context.tr(labelKey),
        style: TextStyle(
          fontSize: 9.sp,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: fg,
        ),
      ),
    );
  }
}
