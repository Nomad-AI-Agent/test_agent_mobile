import 'package:app_settings/app_settings.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

enum NotificationPermissionStatus {
  /// Allowed (or provisionally allowed on iOS).
  on,

  /// The user said no; only the phone's settings can turn it back on.
  off,

  /// Never asked yet.
  notAsked,
}

/// Reads / asks for / manages the notification permission.
class NotificationPermission {
  const NotificationPermission(this._messaging);

  final FirebaseMessaging _messaging;

  Future<NotificationPermissionStatus> status() async {
    final settings = await _messaging.getNotificationSettings();
    return _map(settings.authorizationStatus);
  }

  /// Shows the system prompt (when it still can) and returns the result.
  Future<NotificationPermissionStatus> request() async {
    final settings = await _messaging.requestPermission();
    return _map(settings.authorizationStatus);
  }

  /// The phone's notification settings for Nomad (per-type switches live
  /// there on Android: Run results, Invitations, Other).
  Future<void> openSystemSettings() =>
      AppSettings.openAppSettings(type: AppSettingsType.notification);

  static NotificationPermissionStatus _map(AuthorizationStatus status) =>
      switch (status) {
        AuthorizationStatus.authorized ||
        AuthorizationStatus.provisional => NotificationPermissionStatus.on,
        AuthorizationStatus.denied || AuthorizationStatus.deniedPermanently =>
          NotificationPermissionStatus.off,
        AuthorizationStatus.notDetermined =>
          NotificationPermissionStatus.notAsked,
      };
}
