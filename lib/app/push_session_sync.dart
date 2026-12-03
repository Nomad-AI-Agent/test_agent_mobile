import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/auth/session_provider.dart';
import 'package:test_agent_mobile/features/notifications/data/push/push_notification_service.dart';

/// Keeps push delivery in step with who's signed in:
/// * session ended (sign-out / expiry) → unregister this device and clear
///   its notifications, so the old account's runs aren't pushed here;
/// * signed in → register the device again for the new account.
void syncPushWithSession(ProviderContainer container) {
  container.listen(sessionProvider, (previous, next) {
    if (previous?.epoch == next.epoch) return;
    if (next.ended != null) {
      PushNotificationService.unregisterDevice().ignore();
    } else {
      PushNotificationService.registerDevice().ignore();
    }
  });
}
