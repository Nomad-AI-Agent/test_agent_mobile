import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:test_agent_mobile/features/notifications/presentation/notifications_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:test_agent_mobile/app/router/initial_route.dart';
import 'package:test_agent_mobile/shared/routes.dart';
import 'package:test_agent_mobile/features/auth/presentation/views/login_screen.dart';
import 'package:test_agent_mobile/features/auth/presentation/views/register_screen.dart';
import 'package:test_agent_mobile/features/history/presentation/history_screen.dart';
import 'package:test_agent_mobile/features/navigation/main_nav_shell.dart';
import 'package:test_agent_mobile/features/onboarding/presentation/onboarding_screen.dart';
import 'package:test_agent_mobile/features/project_details/presentation/project_details.dart';
import 'package:test_agent_mobile/features/run_details/presentation/run_details_screen.dart';
import 'package:test_agent_mobile/features/splash/animated_splash_screen.dart';

class AppRoute {
  AppRoute._();

  static CustomTransitionPage<void> _buildPageWithTransition({
    required LocalKey key,
    required Widget child,
  }) {
    return CustomTransitionPage<void>(
      key: key,
      child: child,
      transitionDuration: const Duration(milliseconds: 280),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.05, 0),
            end: Offset.zero,
          ).animate(animation),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }

  static final GoRouter router = GoRouter(
    initialLocation: Routes.splashScreen,
    // Route logs only in debug builds (they include run / project ids).
    debugLogDiagnostics: kDebugMode,
    routes: [
      GoRoute(
        path: Routes.splashScreen,
        name: Routes.splashScreen,
        pageBuilder: (context, state) => _buildPageWithTransition(
          key: state.pageKey,
          child: AnimatedSplashScreen(
            onAnimationComplete: () async {
              final route = await determineInitialRoute();
              if (context.mounted) {
                context.go(route);
              }
            },
          ),
        ),
      ),

      GoRoute(
        path: '${Routes.projectDetails}/:id',
        name: Routes.projectDetails,
        pageBuilder: (context, state) => _buildPageWithTransition(
          key: state.pageKey,
          child: ProjectDetails(projectId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '${Routes.runDetails}/:id',
        name: Routes.runDetails,
        pageBuilder: (context, state) => _buildPageWithTransition(
          key: state.pageKey,
          child: RunDetailsScreen(runId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: Routes.history,
        name: Routes.history,
        pageBuilder: (context, state) => _buildPageWithTransition(
          key: state.pageKey,
          child: const HistoryScreen(),
        ),
      ),
      GoRoute(
        path: Routes.notifications,
        name: Routes.notifications,
        pageBuilder: (context, state) => _buildPageWithTransition(
          key: state.pageKey,
          child: const NotificationsScreen(),
        ),
      ),
      GoRoute(
        path: Routes.navigationScreen,
        name: Routes.navigationScreen,
        pageBuilder: (context, state) => _buildPageWithTransition(
          key: state.pageKey,
          child: const MainNavShell(),
        ),
      ),

      GoRoute(
        path: Routes.onboardingScreen,
        name: Routes.onboardingScreen,
        pageBuilder: (context, state) => _buildPageWithTransition(
          key: state.pageKey,
          child: const OnboardingScreen(),
        ),
      ),
      GoRoute(
        path: Routes.loginScreen,
        name: Routes.loginScreen,
        pageBuilder: (context, state) => _buildPageWithTransition(
          key: state.pageKey,
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: Routes.registerScreen,
        name: Routes.registerScreen,
        pageBuilder: (context, state) => _buildPageWithTransition(
          key: state.pageKey,
          child: const RegisterScreen(),
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text(
          context.tr(
            LocaleKeys.app_pageNotFound,
            namedArgs: {'uri': '${state.uri}'},
          ),
        ),
      ),
    ),
  );
}
