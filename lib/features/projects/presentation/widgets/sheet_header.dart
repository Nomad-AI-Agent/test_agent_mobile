import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

class SheetHeader extends StatelessWidget {
  final String title;
  final VoidCallback onClose;

  const SheetHeader({super.key, required this.title, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 32.w,
              height: 32.h,
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10.r),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.create_new_folder_outlined,
                size: 18.sp,
                color: context.colors.primary,
              ),
            ),
            SizedBox(width: 10.w),
            Text(
              title,
              style: TextStyle(
                fontSize: 17.sp,
                fontFamily: "newsreader",
                fontWeight: FontWeight.w600,
                color: context.colors.textPrimary,
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: onClose,
          child: Container(
            width: 30.w,
            height: 30.h,
            alignment: Alignment.center,
            child: Icon(
              Icons.close,
              semanticLabel: context.tr(LocaleKeys.common_close),
              size: 18.sp,
              color: context.colors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}
