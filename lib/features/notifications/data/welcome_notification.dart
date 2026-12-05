import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:test_agent_mobile/features/notifications/data/notification_text.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_agent_mobile/features/notifications/data/mapper/remote_message_mapper.dart';
import 'package:test_agent_mobile/features/notifications/data/push/local_notification_service.dart';
import 'package:test_agent_mobile/features/notifications/domain/repo/notifications_repo.dart';

/// "Welcome to Nomad": sent once per account on this device, the first time
/// that account signs in. Goes to the bell list and the tray.
class WelcomeNotification {
  WelcomeNotification({
    required this.prefs,
    required this.repo,
    Future<void> Function(RemoteMessage message)? showInTray,
  }) : _showInTray =
           showInTray ?? LocalNotificationService.showBasicNotification;

  final SharedPreferences prefs;
  final NotificationsRepo repo;
  final Future<void> Function(RemoteMessage message) _showInTray;

  /// Not cleared on sign-out (unlike the user's data): signing out and back
  /// in isn't a first sign-in.
  static const _prefix = 'welcomed_v1:';

  static String get title =>
      trOrEnglish(LocaleKeys.notifications_welcome_title, 'Welcome to Nomad');
  static String get body => trOrEnglish(
    LocaleKeys.notifications_welcome_body,
    "Describe a user journey in plain words and Nomad's AI agent will test "
    'it for you. Start your first run from the Run tab.',
  );

  /// The account is stored as a hash, not the email itself.
  static String _keyFor(String account) =>
      '$_prefix${LocalNotificationService.trayIdFor(account.trim().toLowerCase())}';

  /// Sends the welcome if [account] has never been welcomed here. Returns
  /// true when it was sent.
  Future<bool> maybeSend(String account) async {
    if (account.trim().isEmpty) return false;
    final key = _keyFor(account);
    if (prefs.getBool(key) ?? false) return false;
    // Marked first, so two quick sign-ins can't both send it.
    await prefs.setBool(key, true);

    final message = RemoteMessage(
      data: {'type': 'welcome', 'notification_id': key},
      notification: RemoteNotification(title: title, body: body),
      sentTime: DateTime.now(),
    );
    await repo.add(message.toAppNotification());
    try {
      // May not appear if notifications aren't allowed yet; the bell
      // still has it.
      await _showInTray(message);
    } catch (_) {}
    return true;
  }
}
