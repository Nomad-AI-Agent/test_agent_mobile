import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/app/router/app_route.dart';
import 'package:test_agent_mobile/shared/routes.dart';
import 'package:test_agent_mobile/core/auth/session_provider.dart';
import 'package:test_agent_mobile/core/auth/user_data_cache.dart';
import 'package:test_agent_mobile/core/design/theme/app_theme.dart';
import 'package:test_agent_mobile/core/design/theme/theme_mode_provider.dart';

/// App-wide messenger, so snackbars can be shown from outside a screen
/// (e.g. "session expired").
final rootMessengerKey = GlobalKey<ScaffoldMessengerState>();

class NomadApp extends ConsumerWidget {
  const NomadApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A session ended (signed out, or the server rejected our token): wipe
    // the user's cached data and go back to login.
    ref.listen(sessionProvider, (previous, next) async {
      if (next.ended == null || previous?.epoch == next.epoch) return;
      await clearUserData(ref.read(userDataCachesProvider));
      AppRoute.router.goNamed(Routes.loginScreen);
      if (next.ended == SessionEnd.expired) {
        rootMessengerKey.currentState
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Your session expired. Please sign in again.'),
            ),
          );
      }
    });

    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: rootMessengerKey,
        routerConfig: AppRoute.router,
        themeMode: ref.watch(themeModeProvider),
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeAnimationDuration: const Duration(milliseconds: 250),
        builder: (context, child) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: isDark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark,
            child: MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.0)),
              child: child!,
            ),
          );
        },
      ),
    );
  }
}
