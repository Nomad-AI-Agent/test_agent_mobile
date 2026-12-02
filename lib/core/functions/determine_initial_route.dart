import 'package:test_agent_mobile/core/routing/routes.dart';
import 'package:test_agent_mobile/core/auth/token_store.dart';

Future<String> determineInitialRoute() async {
  final hasToken = await TokenStore.instance.hasToken();
  if (hasToken) {
    return Routes.navigationScreen;
  }
  return Routes.onboardingScreen;
}
