import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Round outlined back button. When hidden it fades out but keeps its space,
/// so the Next button doesn't jump.
class OnboardingBackButton extends StatelessWidget {
  final bool visible;
  final VoidCallback onPressed;

  const OnboardingBackButton({
    super.key,
    required this.visible,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: visible ? 1 : 0,
      child: IgnorePointer(
        ignoring: !visible,
        child: SizedBox(
          width: 52.w,
          height: 52.w,
          child: OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.zero,
              shape: const CircleBorder(),
              side: BorderSide(color: c.outlineVariant, width: 1.5),
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              semanticLabel: context.tr(LocaleKeys.common_back),
              size: 20.sp,
              color: c.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
