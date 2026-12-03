import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/data/command/command_result.dart';
import 'package:test_agent_mobile/core/data/command/command_runner.dart';
import 'package:test_agent_mobile/features/notifications/domain/commands/notification_commands.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/auth/session_provider.dart';
import 'package:test_agent_mobile/core/network/network_providers.dart';
import 'package:test_agent_mobile/core/storage/shared_prefs_provider.dart';
import 'package:test_agent_mobile/features/notifications/data/datasources/invitations_api.dart';
import 'package:test_agent_mobile/features/notifications/data/datasources/notifications_local_data_source.dart';
import 'package:test_agent_mobile/features/notifications/data/push/push_notification_service.dart';
import 'package:test_agent_mobile/features/notifications/data/repo_impl/mock_notifications_repo.dart';
import 'package:test_agent_mobile/features/notifications/data/repo_impl/notifications_repo_impl.dart';
import 'package:test_agent_mobile/features/notifications/domain/entity/app_notification.dart';
import 'package:test_agent_mobile/features/notifications/domain/repo/notifications_repo.dart';

final notificationsLocalDataSourceProvider =
    Provider<NotificationsLocalDataSource>(
      (ref) =>
          NotificationsLocalDataSource(ref.watch(sharedPreferencesProvider)),
    );

/// Sample notifications instead of real ones, to design / demo the UI.
/// On by default in debug builds, never in release:
///   flutter run --dart-define=MOCK_NOTIFICATIONS=false   (real data in debug)
const bool useMockNotifications =
    kDebugMode &&
    bool.fromEnvironment('MOCK_NOTIFICATIONS', defaultValue: true);

final notificationsRepoProvider = Provider<NotificationsRepo>(
  (ref) => useMockNotifications
      ? MockNotificationsRepo()
      : NotificationsRepoImpl(
          local: ref.watch(notificationsLocalDataSourceProvider),
          invitations: InvitationsApi(ref.watch(dioProvider)),
        ),
);

/// The user's notifications, newest first. Reloads when a push arrives,
/// when the app comes back to the foreground, and for a new session.
class NotificationsNotifier extends AsyncNotifier<List<AppNotification>> {
  @override
  Future<List<AppNotification>> build() async {
    ref.watch(sessionEpochProvider);

    final received = PushNotificationService.received.listen((_) => reload());
    // Background messages are saved by another isolate: re-read on resume.
    final lifecycle = AppLifecycleListener(onResume: reload);
    ref.onDispose(() {
      received.cancel();
      lifecycle.dispose();
    });

    return ref.read(notificationsRepoProvider).getAll();
  }

  Future<void> reload() async {
    state = await AsyncValue.guard(
      () => ref.read(notificationsRepoProvider).getAll(),
    );
  }

  Future<void> markRead(String id) async {
    await ref.read(notificationsRepoProvider).markRead(id);
    await reload();
  }

  /// Undoable: the result's snackbar offers Undo.
  Future<CommandResult<void>> markAllRead() => ref
      .read(commandRunnerProvider.notifier)
      .run(
        MarkAllReadCommand(
          ref.read(notificationsRepoProvider),
          onChanged: reload,
        ),
      );

  /// Accept / decline through the command runner, then refresh the list.
  Future<CommandResult<void>> respond(
    AppNotification invitation, {
    required bool accept,
  }) async {
    final result = await ref
        .read(commandRunnerProvider.notifier)
        .run(
          RespondToInvitationCommand(
            ref.read(notificationsRepoProvider),
            invitation,
            accept: accept,
          ),
        );
    if (result.isSuccess) await reload();
    return result;
  }
}

final notificationsProvider =
    AsyncNotifierProvider<NotificationsNotifier, List<AppNotification>>(
      NotificationsNotifier.new,
    );

/// Unread count for the bell badge.
final unreadNotificationsCountProvider = Provider<int>((ref) {
  final items = ref.watch(notificationsProvider).value ?? const [];
  return items.where((n) => !n.read).length;
});
