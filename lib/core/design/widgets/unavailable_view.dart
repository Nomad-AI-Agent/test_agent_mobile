import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/core/network/errors/api_exception.dart';
import 'package:test_agent_mobile/shared/routes.dart';

/// Shown when something (a run, a project…) can't be opened because it
/// doesn't exist any more or isn't the user's, e.g. an old notification or a
/// link from another account.
class UnavailableView extends StatelessWidget {
  final String title;

  /// Defaults to a generic "deleted or another account's" explanation.
  final String? message;

  const UnavailableView({super.key, required this.title, this.message});

  /// True for "not found" / "not yours" answers (404, 403), as opposed to
  /// network or server problems that are worth retrying.
  static bool matches(Object? error) =>
      error is ApiException &&
      (error.error.statusCode == 404 || error.error.statusCode == 403);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64.w,
              height: 64.w,
              decoration: BoxDecoration(
                color: c.surfaceContainerLow,
                shape: BoxShape.circle,
                border: Border.all(color: c.outlineVariant),
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 28.sp,
                color: c.textMuted,
              ),
            ),
            SizedBox(height: 18.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Newsreader',
                fontSize: 22.sp,
                fontWeight: FontWeight.w600,
                color: c.onSurface,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              message ?? context.tr(LocaleKeys.core_unavailable_message),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                height: 1.5,
                color: c.textSecondary,
              ),
            ),
            SizedBox(height: 22.h),
            SizedBox(
              height: 46.h,
              child: ElevatedButton(
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.goNamed(Routes.navigationScreen),
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.primary,
                  foregroundColor: c.surface,
                  elevation: 0,
                  shape: const StadiumBorder(),
                  padding: EdgeInsets.symmetric(horizontal: 22.w),
                ),
                child: Text(
                  context.tr(LocaleKeys.core_unavailable_backToApp),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
