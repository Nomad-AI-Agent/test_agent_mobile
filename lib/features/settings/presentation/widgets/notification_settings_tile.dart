import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:easy_localization/easy_localization.dart';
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
      NotificationPermissionStatus.on => (
        context.tr(LocaleKeys.settings_push_on),
        c.pass,
        c.passDim,
      ),
      NotificationPermissionStatus.off => (
        context.tr(LocaleKeys.settings_push_off),
        c.fail,
        c.failDim,
      ),
      NotificationPermissionStatus.notAsked || null => (
        context.tr(LocaleKeys.settings_push_notSetUp),
        c.textMuted,
        c.surfaceContainerHighest,
      ),
    };
    final (
      String hint,
      String action,
      VoidCallback onAction,
    ) = switch (status) {
      NotificationPermissionStatus.on => (
        context.tr(LocaleKeys.settings_push_hintOn),
        context.tr(LocaleKeys.settings_push_actionOn),
        notifier.openSystemSettings,
      ),
      NotificationPermissionStatus.off => (
        context.tr(LocaleKeys.settings_push_hintOff),
        context.tr(LocaleKeys.settings_push_actionOff),
        notifier.openSystemSettings,
      ),
      _ => (
        context.tr(LocaleKeys.settings_push_hintNotAsked),
        context.tr(LocaleKeys.settings_push_actionNotAsked),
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
                context.tr(LocaleKeys.settings_push_title),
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
