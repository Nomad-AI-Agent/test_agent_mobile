import 'package:test_agent_mobile/shared/routes.dart';

typedef DeepLink = ({String target, String notificationId});

/// The one notification deep link waiting to be opened. A newer tap
/// replaces an older one (only the latest is followed).
///
/// When a session ends:
/// * signed out → the link is dropped, so another account never inherits it;
/// * expired (e.g. the link's screen got a 401 right after opening) → the
///   link that was just opened is restored, so it opens again once the user
///   signs back in.
class PendingDeepLink {
  PendingDeepLink({DateTime Function()? clock}) : _now = clock ?? DateTime.now;

  /// How recently a link must have been opened to be restored on expiry.
  static const restoreWindow = Duration(minutes: 2);

  /// The same notification reported as tapped again within this time (e.g.
  /// a replayed launch tap) is ignored instead of opening its screen twice.
  static const duplicateTapWindow = Duration(seconds: 30);

  final DateTime Function() _now;
  DeepLink? _pending;
  ({DeepLink link, DateTime at})? _lastOpened;

  DeepLink? get value => _pending;

  /// Queues a tapped notification's link. Returns false (and ignores it)
  /// when it's the notification that was just opened.
  bool set({required String target, required String notificationId}) {
    final last = _lastOpened;
    if (last != null &&
        last.link.notificationId == notificationId &&
        _now().difference(last.at) < duplicateTapWindow) {
      return false;
    }
    _pending = (target: target, notificationId: notificationId);
    return true;
  }

  /// Takes the pending link to open it now, remembering it for [onExpired].
  DeepLink? take() {
    final link = _pending;
    if (link != null) _lastOpened = (link: link, at: _now());
    _pending = null;
    return link;
  }

  void clear() {
    _pending = null;
    _lastOpened = null;
  }

  /// The session expired: bring back the link opened just before, if any.
  void onExpired() {
    final last = _lastOpened;
    _lastOpened = null;
    if (_pending == null &&
        last != null &&
        _now().difference(last.at) <= restoreWindow) {
      _pending = last.link;
    }
  }

  /// Screens where a deep link must wait (the user isn't in the app yet).
  static const _notReady = {
    Routes.splashScreen,
    Routes.onboardingScreen,
    Routes.loginScreen,
    Routes.registerScreen,
  };

  static bool canOpenFrom(String currentPath) =>
      !_notReady.contains(currentPath);
}
