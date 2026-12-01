import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:test_agent_mobile/core/routing/routes.dart';
import 'package:test_agent_mobile/core/widgets/animation/staggered_fade_slide_mixin.dart';
import 'package:test_agent_mobile/core/styles/app_palette.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin, StaggeredFadeSlideMixin {
  static const int _logoIndex = 0;
  static const int _titleIndex = 1;
  static const int _cardsIndex = 2;
  static const int _buttonIndex = 3;

  @override
  void initState() {
    super.initState();
    initStaggeredAnimation(vsync: this, itemsCount: 4);
  }

  @override
  void dispose() {
    disposeStaggeredAnimation();
    super.dispose();
  }

  void _onStartPressed() {
    context.go(Routes.onboardingScreen);
  }

  Widget _infoCard(IconData icon, String text) {
    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: context.colors.shadow,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.r),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, size: 18.sp, color: context.colors.onSurface),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: context.colors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 64.h),
                  animatedItem(
                    index: _logoIndex,
                    child: Image.asset(
                      context.logoAsset,
                      fit: BoxFit.contain,
                      height: 120.h,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  animatedItem(
                    index: _titleIndex,
                    child: Text(
                      'Nomad Agent',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Newsreader',
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w500,
                        color: context.colors.onSurface,
                        letterSpacing: -0.015,
                      ),
                    ),
                  ),
                  SizedBox(height: 32.h),
                  animatedItem(
                    index: _cardsIndex,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 44.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _infoCard(
                            Icons.explore_outlined,
                            'Explores your product like a real tester — no scripts, no setup.',
                          ),
                          _infoCard(
                            Icons.visibility_outlined,
                            'Watch every run live, with clear pass/fail results.',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            animatedItem(
              index: _buttonIndex,
              child: Padding(
                padding: EdgeInsets.fromLTRB(32.w, 0, 32.w, 32.h),
                child: SizedBox(
                  width: double.infinity,
                  height: 56.h,
                  child: ElevatedButton(
                    onPressed: _onStartPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.colors.primary,
                      foregroundColor: context.colors.surface,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Start',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Icon(Icons.arrow_forward_rounded, size: 18.sp),
                      ],
                    ),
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
