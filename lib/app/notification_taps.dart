import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/app/pending_deep_link.dart';
import 'package:test_agent_mobile/app/router/app_route.dart';
import 'package:test_agent_mobile/core/auth/session_provider.dart';
import 'package:test_agent_mobile/features/notifications/data/push/push_notification_service.dart';
import 'package:test_agent_mobile/features/notifications/domain/notification_deep_link.dart';
import 'package:test_agent_mobile/features/notifications/presentation/logic/notifications_providers.dart';

/// Deep links from notifications: tapping one opens what it's about (e.g. a
/// finished run's report) and marks it read.
///
/// The link is kept as *pending* until the user is in the app (past splash /
/// onboarding / sign-in, e.g. after a cold start), then opened on top of the
/// current screen so Back returns to the app. Only the latest tap is kept;
/// see [PendingDeepLink] for what happens when the session ends.
void handleNotificationTaps(ProviderContainer container) {
  final pending = PendingDeepLink();
  final router = AppRoute.router;

  void tryOpen() {
    if (pending.value == null) return;
    final path = router.routerDelegate.currentConfiguration.uri.path;
    if (!PendingDeepLink.canOpenFrom(path)) return; // wait for a later route
    final link = pending.take()!;
    container
        .read(notificationsProvider.notifier)
        .markRead(link.notificationId)
        .ignore();
    if (path != link.target) router.push(link.target);
  }

  // One listener for the app's lifetime (not one per tap).
  router.routerDelegate.addListener(tryOpen);

  PushNotificationService.opened.listen((notification) {
    final queued = pending.set(
      target: deepLinkFor(notification),
      notificationId: notification.id,
    );
    if (queued) tryOpen();
  });

  // Session ended. Signed out: drop the link (the next login may be someone
  // else). Expired: keep the link just opened, so it opens again after the
  // user signs back in.
  container.listen(sessionProvider, (previous, next) {
    switch (next.ended) {
      case SessionEnd.signedOut:
        pending.clear();
      case SessionEnd.expired:
        pending.onExpired();
      case null:
        break;
    }
  });
}
