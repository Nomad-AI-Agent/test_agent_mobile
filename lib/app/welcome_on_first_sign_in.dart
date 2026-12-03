import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/auth/session_provider.dart';
import 'package:test_agent_mobile/core/storage/shared_prefs_provider.dart';
import 'package:test_agent_mobile/features/notifications/data/welcome_notification.dart';
import 'package:test_agent_mobile/features/notifications/presentation/logic/notifications_providers.dart';

/// Welcomes an account the first time it signs in on this device.
void welcomeOnFirstSignIn(ProviderContainer container) {
  container.listen(sessionProvider, (previous, next) async {
    final account = next.account;
    if (previous?.epoch == next.epoch ||
        next.ended != null ||
        account == null) {
      return;
    }
    final sent = await WelcomeNotification(
      prefs: container.read(sharedPreferencesProvider),
      repo: container.read(notificationsRepoProvider),
    ).maybeSend(account);
    if (sent) await container.read(notificationsProvider.notifier).reload();
  });
}
