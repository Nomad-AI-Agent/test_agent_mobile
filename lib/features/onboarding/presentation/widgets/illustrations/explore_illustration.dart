import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/illustrations/illustration_panel.dart';

class ExploreIllustration extends StatelessWidget {
  const ExploreIllustration({super.key});

  static const _steps = [
    (Icons.home_outlined, 'Open home page', true),
    (Icons.person_add_alt_1_outlined, 'Fill sign-up form', true),
    (Icons.shopping_cart_outlined, 'Add item to cart', true),
    (Icons.credit_card_outlined, 'Checkout', false),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: IllustrationPanel(
        child: SizedBox(
          width: 258.w,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < _steps.length; i++)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Timeline rail
                      SizedBox(
                        width: 28.w,
                        child: Column(
                          children: [
                            Container(
                              width: 28.w,
                              height: 28.w,
                              decoration: BoxDecoration(
                                color: _steps[i].$3
                                    ? c.primary
                                    : c.surfaceContainerLowest,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _steps[i].$3
                                      ? c.primary
                                      : c.outlineVariant,
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(
                                _steps[i].$1,
                                size: 14.sp,
                                color: _steps[i].$3 ? c.surface : c.textMuted,
                              ),
                            ),
                            if (i != _steps.length - 1)
                              Expanded(
                                child: Container(
                                  width: 1.5,
                                  margin: EdgeInsets.symmetric(vertical: 2.h),
                                  color: c.outlineVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: 5.h,
                            bottom: i == _steps.length - 1 ? 0 : 16.h,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  _steps[i].$2,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w500,
                                    color: _steps[i].$3
                                        ? c.textPrimary
                                        : c.textMuted,
                                  ),
                                ),
                              ),
                              if (_steps[i].$3)
                                Icon(
                                  Icons.check_rounded,
                                  size: 16.sp,
                                  color: c.pass,
                                )
                              else
                                SizedBox(
                                  width: 12.w,
                                  height: 12.w,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.5,
                                    color: c.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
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
