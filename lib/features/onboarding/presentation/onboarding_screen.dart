import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/shared/routes.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/onboarding/data/pages_list.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/onboarding_controls.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/onboarding_page.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/onboarding_progress.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/widgets/onboarding_top_bar.dart';

/// Single welcome + onboarding flow: an intro page about Nomad followed by
/// one page per feature. Swipe or tap Next; Skip / Get started go to login.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pageDuration = Duration(milliseconds: 400);

  final PageController _pageController = PageController();
  int _currentPage = 0;

  bool get _isFirstPage => _currentPage == 0;
  bool get _isLastPage => _currentPage == pages.length - 1;

  void _goToLogin() => context.go(Routes.loginScreen);

  void _next() {
    if (_isLastPage) {
      _goToLogin();
      return;
    }
    _pageController.nextPage(
      duration: _pageDuration,
      curve: Curves.easeOutCubic,
    );
  }

  void _back() {
    _pageController.previousPage(
      duration: _pageDuration,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            OnboardingTopBar(showSkip: !_isLastPage, onSkip: _goToLogin),
            Padding(
              padding: EdgeInsets.fromLTRB(22.w, 12.h, 22.w, 0),
              child: OnboardingProgress(
                count: pages.length,
                currentIndex: _currentPage,
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: pages.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) => OnboardingPage(
                  data: pages[index],
                  isActive: index == _currentPage,
                ),
              ),
            ),
            OnboardingControls(
              isFirstPage: _isFirstPage,
              isLastPage: _isLastPage,
              onBack: _back,
              onNext: _next,
            ),
          ],
        ),
      ),
    );
  }
}
