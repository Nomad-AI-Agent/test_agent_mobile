import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:easy_localization/easy_localization.dart';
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
import 'package:test_agent_mobile/core/design/widgets/app_snack_bar.dart';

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
        AppSnackBar.show(
          LocaleKeys.app_sessionExpired.tr(),
          tone: SnackTone.warning,
        );
      }
    });

    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        routerConfig: AppRoute.router,
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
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
              child: AppSnackHost(child: child!),
            ),
          );
        },
      ),
    );
  }
}
