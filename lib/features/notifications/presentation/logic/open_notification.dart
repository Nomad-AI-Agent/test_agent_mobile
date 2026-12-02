import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/features/notifications/domain/entity/app_notification.dart';
import 'package:test_agent_mobile/features/notifications/domain/notification_deep_link.dart';
import 'package:test_agent_mobile/features/notifications/presentation/logic/notifications_providers.dart';
import 'package:test_agent_mobile/shared/routes.dart';

/// Tapping a notification in the app marks it read and follows its deep
/// link (same rule as tapping it in the system tray).
void openNotification(BuildContext context, WidgetRef ref, AppNotification n) {
  ref.read(notificationsProvider.notifier).markRead(n.id);
  final target = deepLinkFor(n);
  // Already in the notifications list / pop-up: nothing more to open.
  if (target != Routes.notifications) context.push(target);
}
