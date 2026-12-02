import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Compact brand mark used in the onboarding top bar.
class LogoAndName extends StatelessWidget {
  const LogoAndName({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(context.logoAsset, width: 26.w, height: 26.w),
        SizedBox(width: 8.w),
        Text(
          'Nomad',
          style: TextStyle(
            fontFamily: 'Newsreader',
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: context.colors.onSurface,
          ),
        ),
      ],
    );
  }
}
