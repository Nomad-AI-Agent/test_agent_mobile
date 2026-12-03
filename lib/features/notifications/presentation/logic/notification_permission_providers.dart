import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/notifications/data/push/notification_permission.dart';

final notificationPermissionServiceProvider = Provider<NotificationPermission>(
  (ref) => NotificationPermission(FirebaseMessaging.instance),
);

/// Current permission status. Re-checked when the app comes back to the
/// foreground (the user may have changed it in the phone's settings).
class NotificationPermissionNotifier
    extends AsyncNotifier<NotificationPermissionStatus> {
  @override
  Future<NotificationPermissionStatus> build() {
    final lifecycle = AppLifecycleListener(onResume: refresh);
    ref.onDispose(lifecycle.dispose);
    return ref.read(notificationPermissionServiceProvider).status();
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(
      () => ref.read(notificationPermissionServiceProvider).status(),
    );
  }

  /// Asks if it still can; once refused, only the phone's settings can
  /// change it, so those are opened instead.
  Future<void> turnOn() async {
    final service = ref.read(notificationPermissionServiceProvider);
    final current = state.value ?? await service.status();
    if (current == NotificationPermissionStatus.off) {
      await service.openSystemSettings(); // re-checked on resume
      return;
    }
    state = await AsyncValue.guard(service.request);
  }

  Future<void> openSystemSettings() =>
      ref.read(notificationPermissionServiceProvider).openSystemSettings();
}

final notificationPermissionProvider =
    AsyncNotifierProvider<
      NotificationPermissionNotifier,
      NotificationPermissionStatus
    >(NotificationPermissionNotifier.new);
