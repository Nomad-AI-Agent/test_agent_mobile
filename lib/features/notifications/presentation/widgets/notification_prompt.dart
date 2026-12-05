import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/core/storage/shared_prefs_provider.dart';
import 'package:test_agent_mobile/features/notifications/data/push/notification_permission.dart';
import 'package:test_agent_mobile/features/notifications/presentation/logic/notification_permission_providers.dart';

const _askedKey = 'notification_prompt_shown_v1';

/// Asks once, at a moment where it makes sense (right after the user
/// launched a run), whether they want to be notified. Only if they say yes
/// does the system permission dialog appear. Never shown again after that,
/// and never if notifications are already on or were refused.
Future<void> maybeAskForNotifications(
  BuildContext context,
  WidgetRef ref,
) async {
  final prefs = ref.read(sharedPreferencesProvider);
  if (prefs.getBool(_askedKey) ?? false) return;

  final status = await ref.read(notificationPermissionServiceProvider).status();
  if (status != NotificationPermissionStatus.notAsked || !context.mounted) {
    return;
  }
  await prefs.setBool(_askedKey, true);
  if (!context.mounted) return;

  final c = context.colors;
  final allow = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: c.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22.r)),
      icon: Icon(
        Icons.notifications_active_outlined,
        size: 28.sp,
        color: c.primary,
      ),
      title: Text(
        context.tr(LocaleKeys.notifications_prompt_title),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Newsreader',
          fontSize: 20.sp,
          fontWeight: FontWeight.w600,
          color: c.onSurface,
        ),
      ),
      content: Text(
        context.tr(LocaleKeys.notifications_prompt_body),
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 14.sp, height: 1.4, color: c.textSecondary),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(
            context.tr(LocaleKeys.notifications_prompt_notNow),
            style: TextStyle(color: c.textSecondary),
          ),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: c.primary,
            foregroundColor: c.surface,
            elevation: 0,
            shape: const StadiumBorder(),
          ),
          child: Text(context.tr(LocaleKeys.notifications_prompt_notifyMe)),
        ),
      ],
    ),
  );
  if (allow == true) {
    await ref.read(notificationPermissionProvider.notifier).turnOn();
  }
}
