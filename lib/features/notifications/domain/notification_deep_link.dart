import 'package:test_agent_mobile/features/notifications/domain/entity/app_notification.dart';
import 'package:test_agent_mobile/shared/routes.dart';

/// In-app destinations a notification is allowed to open. A `link` that
/// doesn't match one of these exactly is ignored, so a push can't send the
/// user to splash / login or to a page that doesn't exist.
final List<RegExp> _allowedLinks = [
  RegExp('^${RegExp.escape(Routes.runDetails)}/[^/]+\$'),
  RegExp('^${RegExp.escape(Routes.projectDetails)}/[^/]+\$'),
  RegExp('^${RegExp.escape(Routes.notifications)}\$'),
];

bool isAllowedDeepLink(String path) =>
    _allowedLinks.any((r) => r.hasMatch(path));

/// The in-app location a tapped notification opens:
/// * an explicit `link` from the server, if it's an allowed destination;
/// * a finished run, or one waiting for an answer → that run (`/run/{id}`);
/// * anything else → the Notifications screen.
String deepLinkFor(AppNotification notification) {
  final link = notification.link?.trim();
  if (link != null) {
    final path = Uri.tryParse(link)?.path;
    if (path != null && isAllowedDeepLink(path)) return path;
  }

  final runId = notification.runId;
  if ((notification.type == NotificationType.runFinished ||
          notification.type == NotificationType.runInput) &&
      runId != null &&
      runId.isNotEmpty) {
    return '${Routes.runDetails}/${Uri.encodeComponent(runId)}';
  }
  return Routes.notifications;
}
