import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/data/command/command_runner.dart';
import 'package:test_agent_mobile/core/design/widgets/command_feedback.dart';
import 'package:test_agent_mobile/features/notifications/domain/commands/notification_commands.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/features/notifications/domain/entity/app_notification.dart';
import 'package:test_agent_mobile/features/notifications/presentation/logic/notifications_providers.dart';

/// Accept / Decline for a pending invitation; the answer once it's given.
class InvitationActions extends ConsumerStatefulWidget {
  final AppNotification invitation;

  /// Smaller buttons (bell pop-up).
  final bool compact;

  const InvitationActions({
    super.key,
    required this.invitation,
    this.compact = false,
  });

  @override
  ConsumerState<InvitationActions> createState() => _InvitationActionsState();
}

class _InvitationActionsState extends ConsumerState<InvitationActions> {
  Future<void> _respond(bool accept) async {
    final result = await ref
        .read(notificationsProvider.notifier)
        .respond(widget.invitation, accept: accept);
    showCommandResult(ref, result);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final status = widget.invitation.invitationStatus;

    if (status == InvitationStatus.accepted ||
        status == InvitationStatus.declined) {
      final accepted = status == InvitationStatus.accepted;
      return Row(
        children: [
          Icon(
            accepted ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 15.sp,
            color: accepted ? c.pass : c.textMuted,
          ),
          SizedBox(width: 5.w),
          Text(
            context.tr(
              accepted
                  ? LocaleKeys.notifications_invitation_accepted
                  : LocaleKeys.notifications_invitation_declined,
            ),
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: accepted ? c.pass : c.textMuted,
            ),
          ),
        ],
      );
    }

    Widget spinner(Color color) => SizedBox(
      width: 14.w,
      height: 14.w,
      child: CircularProgressIndicator(strokeWidth: 2, color: color),
    );
    final accepting = ref.watch(
      isCommandRunningProvider(
        RespondToInvitationCommand.keyFor(widget.invitation, accept: true),
      ),
    );
    final declining = ref.watch(
      isCommandRunningProvider(
        RespondToInvitationCommand.keyFor(widget.invitation, accept: false),
      ),
    );
    final busy = accepting || declining;

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: (widget.compact ? 28 : 36).h,
            child: ElevatedButton(
              onPressed: busy ? null : () => _respond(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: c.primary,
                foregroundColor: c.surface,
                disabledBackgroundColor: c.primary.withValues(alpha: 0.6),
                elevation: 0,
                shape: const StadiumBorder(),
                padding: widget.compact ? EdgeInsets.zero : null,
              ),
              child: accepting
                  ? spinner(c.surface)
                  : Text(
                      context.tr(LocaleKeys.notifications_invitation_accept),
                      style: TextStyle(
                        fontSize: (widget.compact ? 12 : 13).sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: SizedBox(
            height: (widget.compact ? 28 : 36).h,
            child: OutlinedButton(
              onPressed: busy ? null : () => _respond(false),
              style: OutlinedButton.styleFrom(
                shape: const StadiumBorder(),
                side: BorderSide(color: c.outlineVariant, width: 1.5),
                padding: widget.compact ? EdgeInsets.zero : null,
              ),
              child: declining
                  ? spinner(c.textSecondary)
                  : Text(
                      context.tr(LocaleKeys.notifications_invitation_decline),
                      style: TextStyle(
                        fontSize: (widget.compact ? 12 : 13).sp,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
