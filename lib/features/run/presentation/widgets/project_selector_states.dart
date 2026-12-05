import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/core/design/widgets/skeleton/shimmer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

/// Shown while projects load.
class ProjectSelectorLoading extends StatelessWidget {
  const ProjectSelectorLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: c.outlineVariant, width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              label: context.tr(LocaleKeys.run_project_loading),
              child: Shimmer(
                child: ShimmerArea(
                  child: Row(
                    children: [
                      Bone(width: 18.w, height: 18.w, radius: 6.r),
                      SizedBox(width: 10.w),
                      Bone.line(fontSize: 13.sp, width: 140.w),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown when projects fail to load.
class ProjectSelectorError extends StatelessWidget {
  final VoidCallback onRetry;

  const ProjectSelectorError({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(14.w, 4.h, 4.w, 4.h),
      decoration: BoxDecoration(
        color: c.failDim,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: c.fail.withValues(alpha: 0.5), width: 1.5),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, size: 16.sp, color: c.fail),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              context.tr(LocaleKeys.run_project_loadError),
              style: TextStyle(fontSize: 13.sp, color: c.fail),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(
              context.tr(LocaleKeys.common_retry),
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: c.fail,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
