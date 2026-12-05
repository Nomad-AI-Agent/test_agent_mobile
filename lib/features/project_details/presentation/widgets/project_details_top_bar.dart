import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Round back button and a ⋯ menu with "Delete project".
class ProjectDetailsTopBar extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback? onDelete;

  const ProjectDetailsTopBar({super.key, required this.onBack, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget circle({required Widget child}) => SizedBox(
      width: 40.w,
      height: 40.w,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: c.outlineVariant, width: 1.5),
        ),
        child: child,
      ),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: Row(
        children: [
          circle(
            child: IconButton(
              onPressed: onBack,
              tooltip: context.tr(LocaleKeys.common_back),
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.arrow_back_rounded,
                semanticLabel: context.tr(LocaleKeys.common_back),
                size: 18.sp,
                color: c.textPrimary,
              ),
            ),
          ),
          const Spacer(),
          if (onDelete != null)
            circle(
              child: PopupMenuButton<String>(
                tooltip: context.tr(LocaleKeys.projectDetails_more),
                padding: EdgeInsets.zero,
                color: c.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  side: BorderSide(color: c.outlineVariant),
                ),
                icon: Icon(
                  Icons.more_horiz_rounded,
                  size: 18.sp,
                  color: c.textPrimary,
                ),
                onSelected: (_) => onDelete!(),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline_rounded,
                          size: 18.sp,
                          color: c.fail,
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          context.tr(LocaleKeys.projectDetails_deleteProject),
                          style: TextStyle(fontSize: 14.sp, color: c.fail),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
