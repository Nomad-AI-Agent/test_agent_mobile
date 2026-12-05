import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:test_agent_mobile/core/design/widgets/skeleton/shimmer.dart';
import 'package:test_agent_mobile/core/design/widgets/skeleton/skeletons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/widgets/command_feedback.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/core/design/widgets/error_state_view.dart';
import 'package:test_agent_mobile/features/notifications/domain/entity/app_notification.dart';
import 'package:test_agent_mobile/features/notifications/presentation/logic/notifications_providers.dart';
import 'package:test_agent_mobile/features/notifications/presentation/logic/open_notification.dart';
import 'package:test_agent_mobile/features/notifications/presentation/widgets/notification_tile.dart';
import 'package:test_agent_mobile/features/notifications/presentation/widgets/notifications_empty.dart';
import 'package:test_agent_mobile/features/notifications/presentation/widgets/notifications_filter.dart';

/// Every notification, filterable, grouped into Today and Earlier.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  NotificationsFilter _filter = NotificationsFilter.all;

  bool _matches(AppNotification n) => switch (_filter) {
    NotificationsFilter.all => true,
    NotificationsFilter.unread => !n.read,
    NotificationsFilter.invitations => n.type == NotificationType.invitation,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = ref.watch(notificationsProvider);
    final unread = ref.watch(unreadNotificationsCountProvider);
    final notifier = ref.read(notificationsProvider.notifier);

    final Widget body;
    if (state.value == null && state.hasError) {
      body = ErrorStateView(error: state.error!, onRetry: notifier.reload);
    } else if (state.value == null) {
      body = Shimmer(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.only(top: 8.h),
          child: const SkeletonList(item: NotificationSkeleton(), count: 7),
        ),
      );
    } else {
      final items = state.value!.where(_matches).toList();
      final now = DateTime.now();
      bool isToday(DateTime d) =>
          d.year == now.year && d.month == now.month && d.day == now.day;
      final today = items.where((n) => isToday(n.createdAt)).toList();
      final earlier = items.where((n) => !isToday(n.createdAt)).toList();

      Widget group(String title, List<AppNotification> list) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(4.w, 16.h, 0, 6.h),
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
                color: c.textMuted,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: c.surfaceContainerLow,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: c.outlineVariant),
            ),
            child: Column(
              children: [
                for (var i = 0; i < list.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: c.outlineVariant),
                  NotificationTile(
                    notification: list[i],
                    onTap: () => openNotification(context, ref, list[i]),
                  ),
                ],
              ],
            ),
          ),
        ],
      );

      body = RefreshIndicator(
        color: c.primary,
        backgroundColor: c.surfaceContainerLow,
        onRefresh: notifier.reload,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 32.h),
          children: [
            NotificationsFilterBar(
              selected: _filter,
              onChanged: (f) => setState(() => _filter = f),
            ),
            if (items.isEmpty)
              NotificationsEmpty(
                message: switch (_filter) {
                  NotificationsFilter.all => context.tr(
                    LocaleKeys.notifications_empty_allCaughtUp,
                  ),
                  NotificationsFilter.unread => context.tr(
                    LocaleKeys.notifications_empty_noUnread,
                  ),
                  NotificationsFilter.invitations => context.tr(
                    LocaleKeys.notifications_empty_noInvitations,
                  ),
                },
              ),
            if (today.isNotEmpty)
              group(context.tr(LocaleKeys.notifications_today), today),
            if (earlier.isNotEmpty)
              group(context.tr(LocaleKeys.notifications_earlier), earlier),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(16.w, 12.h, 12.w, 8.h),
              child: Row(
                children: [
                  SizedBox(
                    width: 40.w,
                    height: 40.w,
                    child: OutlinedButton(
                      onPressed: () => context.pop(),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        shape: const CircleBorder(),
                        side: BorderSide(color: c.outlineVariant, width: 1.5),
                      ),
                      child: Icon(
                        Icons.arrow_back_rounded,
                        semanticLabel: context.tr(LocaleKeys.common_back),
                        size: 18.sp,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      context.tr(LocaleKeys.notifications_title),
                      style: TextStyle(
                        fontFamily: 'Newsreader',
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w600,
                        color: c.onSurface,
                      ),
                    ),
                  ),
                  if (unread > 0)
                    TextButton(
                      onPressed: () async {
                        final result = await ref
                            .read(notificationsProvider.notifier)
                            .markAllRead();
                        showCommandResult(ref, result);
                      },
                      child: Text(
                        context.tr(LocaleKeys.notifications_markAllRead),
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}
