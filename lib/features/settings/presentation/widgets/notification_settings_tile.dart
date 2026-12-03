import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/notifications/data/push/notification_permission.dart';
import 'package:test_agent_mobile/features/notifications/presentation/logic/notification_permission_providers.dart';

/// Push notification status with the action that fits it.
class NotificationSettingsTile extends ConsumerWidget {
  const NotificationSettingsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final status = ref.watch(notificationPermissionProvider).value;
    final notifier = ref.read(notificationPermissionProvider.notifier);

    final (String label, Color fg, Color bg) = switch (status) {
      NotificationPermissionStatus.on => ('On', c.pass, c.passDim),
      NotificationPermissionStatus.off => ('Off', c.fail, c.failDim),
      NotificationPermissionStatus.notAsked ||
      null => ('Not set up', c.textMuted, c.surfaceContainerHighest),
    };
    final (
      String hint,
      String action,
      VoidCallback onAction,
    ) = switch (status) {
      NotificationPermissionStatus.on => (
        'Choose which ones you get (Run results, Invitations, Other) in '
            "your phone's settings.",
        'Choose notification types',
        notifier.openSystemSettings,
      ),
      NotificationPermissionStatus.off => (
        "Notifications are turned off for Nomad. Turn them on in your phone's "
            'settings to hear when your runs finish.',
        'Open phone settings',
        notifier.openSystemSettings,
      ),
      _ => (
        'Get a notification when a test run finishes or someone invites you '
            'to a project.',
        'Turn on notifications',
        notifier.turnOn,
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Push notifications',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(99.r),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          hint,
          style: TextStyle(fontSize: 12.sp, height: 1.4, color: c.textMuted),
        ),
        SizedBox(height: 14.h),
        SizedBox(
          width: double.infinity,
          height: 44.h,
          child: OutlinedButton(
            onPressed: onAction,
            style: OutlinedButton.styleFrom(
              shape: const StadiumBorder(),
              side: BorderSide(color: c.outlineVariant, width: 1.5),
            ),
            child: Text(
              action,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
