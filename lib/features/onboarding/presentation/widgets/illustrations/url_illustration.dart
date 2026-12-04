import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/illustrations/illustration_panel.dart';

class UrlIllustration extends StatelessWidget {
  const UrlIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: IllustrationPanel(
        padding: EdgeInsets.zero,
        child: SizedBox(
          width: 290.w,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Window bar
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                child: Row(
                  children: [
                    for (final dot in [c.fail, c.warn, c.pass]) ...[
                      Container(
                        width: 8.w,
                        height: 8.w,
                        decoration: BoxDecoration(
                          color: dot,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 5.w),
                    ],
                    const Spacer(),
                    Text(
                      context.tr(LocaleKeys.onboarding_illustration_newRun),
                      style: TextStyle(fontSize: 11.sp, color: c.textMuted),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: c.outlineVariant),
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(LocaleKeys.onboarding_illustration_targetUrl),
                      style: TextStyle(
                        fontSize: 10.sp,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w600,
                        color: c.textMuted,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 12.h,
                      ),
                      decoration: BoxDecoration(
                        color: c.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(color: c.primary, width: 1.5),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.link_rounded,
                            size: 16.sp,
                            color: c.textMuted,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            'https://your-app.com',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: c.textPrimary,
                            ),
                          ),
                          Container(width: 1.5, height: 16.h, color: c.primary),
                        ],
                      ),
                    ),
                    SizedBox(height: 14.h),
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 14.sp,
                          color: c.pass,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          context.tr(
                            LocaleKeys.onboarding_illustration_noSelectors,
                          ),
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: c.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 9.h,
                          ),
                          decoration: BoxDecoration(
                            color: c.primary,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.play_arrow_rounded,
                                size: 14.sp,
                                color: c.surface,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                context.tr(
                                  LocaleKeys.onboarding_illustration_run,
                                ),
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: c.surface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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
