import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/core/design/widgets/logo_and_name.dart';

/// Brand mark, with a round back button in front of it when [onBack] is set.
class AuthTopBar extends StatelessWidget {
  final VoidCallback? onBack;

  const AuthTopBar({super.key, this.onBack});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(16.w, 12.h, 24.w, 0),
      child: SizedBox(
        height: 44.h,
        child: Row(
          children: [
            if (onBack != null) ...[
              SizedBox(
                width: 40.w,
                height: 40.w,
                child: OutlinedButton(
                  onPressed: onBack,
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: const CircleBorder(),
                    side: BorderSide(color: c.outlineVariant, width: 1.5),
                  ),
                  child: Icon(
                    Icons.arrow_back_rounded,
                    semanticLabel: context.tr(LocaleKeys.common_back),
                    size: 18.sp,
                    color: c.textPrimary,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
            ] else
              SizedBox(width: 8.w),
            const LogoAndName(),
          ],
        ),
      ),
    );
  }
}
