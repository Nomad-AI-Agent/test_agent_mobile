import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:test_agent_mobile/shared/runs/domain/entity/run_status.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/shared/runs/presentation/helpers/run_formatters.dart';
import 'package:test_agent_mobile/features/run_details/domain/run_session_state.dart';
import 'package:test_agent_mobile/features/run_details/presentation/widgets/pulsing_dot.dart';

/// Status line under the title: LIVE / Pausing / Paused / Canceled /
/// Disconnected while running, or the final PASS / FAIL verdict.
class RunStatusBanner extends StatelessWidget {
  final RunSessionState session;
  final VoidCallback onReconnect;

  const RunStatusBanner({
    super.key,
    required this.session,
    required this.onReconnect,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final run = session.run;
    final status = run.effectiveStatus;
    final stepCount = session.rawSteps.length;

    String tr(String key) => context.tr(key);
    final finishedLine = _finishedLine(
      context,
      run.totalDurationMs,
      run.passed,
      run.failed,
    );

    // (icon/dot color, background, title, subtitle, live?, icon)
    final (
      Color color,
      Color bg,
      String title,
      String subtitle,
      bool live,
      IconData icon,
    ) = session.pendingInput != null
        ? (
            c.warn,
            c.warnDim,
            tr(LocaleKeys.runDetails_banner_waitingInputTitle),
            tr(LocaleKeys.runDetails_banner_waitingInputSubtitle),
            true,
            Icons.error_outline_rounded,
          )
        : switch (session.live) {
            LiveStatus.connecting => (
              c.warn,
              c.warnDim,
              tr(LocaleKeys.runDetails_banner_connectingTitle),
              tr(LocaleKeys.runDetails_banner_connectingSubtitle),
              true,
              Icons.error_outline_rounded,
            ),
            LiveStatus.offline => (
              c.warn,
              c.warnDim,
              tr(LocaleKeys.runDetails_banner_offlineTitle),
              tr(LocaleKeys.runDetails_banner_offlineSubtitle),
              false,
              Icons.wifi_off_rounded,
            ),
            LiveStatus.reconnecting => (
              c.warn,
              c.warnDim,
              tr(LocaleKeys.runDetails_banner_reconnectingTitle),
              tr(LocaleKeys.runDetails_banner_reconnectingSubtitle),
              true,
              Icons.error_outline_rounded,
            ),
            LiveStatus.running => (
              c.pass,
              c.passDim,
              tr(LocaleKeys.runDetails_banner_liveTitle),
              context.plural(
                LocaleKeys.runDetails_banner_stepsRecorded,
                stepCount,
              ),
              true,
              Icons.error_outline_rounded,
            ),
            LiveStatus.pauseRequested => (
              c.warn,
              c.warnDim,
              tr(LocaleKeys.runDetails_banner_pausingTitle),
              tr(LocaleKeys.runDetails_banner_pausingSubtitle),
              true,
              Icons.error_outline_rounded,
            ),
            LiveStatus.cancelRequested => (
              c.fail,
              c.failDim,
              tr(LocaleKeys.runDetails_banner_stoppingTitle),
              run.cancelReason ??
                  tr(LocaleKeys.runDetails_banner_stoppingSubtitle),
              true,
              Icons.error_outline_rounded,
            ),
            LiveStatus.paused => (
              c.warn,
              c.warnDim,
              tr(LocaleKeys.runDetails_banner_pausedTitle),
              tr(LocaleKeys.runDetails_banner_pausedSubtitle),
              false,
              Icons.pause_circle_rounded,
            ),
            LiveStatus.disconnected => (
              c.fail,
              c.failDim,
              tr(LocaleKeys.runDetails_banner_disconnectedTitle),
              tr(LocaleKeys.runDetails_banner_disconnectedSubtitle),
              false,
              Icons.error_outline_rounded,
            ),
            LiveStatus.error => (
              c.fail,
              c.failDim,
              tr(LocaleKeys.runDetails_banner_errorTitle),
              session.streamError ??
                  tr(LocaleKeys.runDetails_banner_errorSubtitle),
              false,
              Icons.error_outline_rounded,
            ),
            null when status == RunStatus.canceled => (
              c.warn,
              c.warnDim,
              tr(LocaleKeys.runDetails_banner_canceledTitle),
              run.cancelReason ??
                  tr(LocaleKeys.runDetails_banner_canceledSubtitle),
              false,
              Icons.block_rounded,
            ),
            null when status == RunStatus.paused => (
              c.warn,
              c.warnDim,
              tr(LocaleKeys.runDetails_banner_pausedTitle),
              tr(LocaleKeys.runDetails_banner_pausedResumeSubtitle),
              false,
              Icons.pause_circle_rounded,
            ),
            null when status == RunStatus.pass => (
              c.pass,
              c.passDim,
              tr(LocaleKeys.runDetails_banner_passedTitle),
              finishedLine,
              false,
              Icons.check_circle_rounded,
            ),
            null when status == RunStatus.fail => (
              c.fail,
              c.failDim,
              tr(LocaleKeys.runDetails_banner_failedTitle),
              finishedLine,
              false,
              Icons.cancel_rounded,
            ),
            null => (
              c.textMuted,
              c.surfaceContainerHighest,
              // Raw status from the server.
              run.overallStatus.toUpperCase(),
              tr(LocaleKeys.runDetails_banner_waitingAgent),
              false,
              Icons.error_outline_rounded,
            ),
          };

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(12.w, 10.h, 8.w, 10.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          if (live)
            PulsingDot(color: color)
          else
            Padding(
              padding: EdgeInsets.all(3.w),
              child: Icon(icon, size: 16.sp, color: color),
            ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: color,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.sp, color: c.textSecondary),
                ),
              ],
            ),
          ),
          if (session.live == LiveStatus.disconnected ||
              session.live == LiveStatus.error)
            TextButton(
              onPressed: onReconnect,
              child: Text(
                context.tr(LocaleKeys.runDetails_banner_reconnect),
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
        ],
      ),
    );
  }

  static String _finishedLine(
    BuildContext context,
    int? ms,
    int? passed,
    int? failed,
  ) {
    final parts = <String>[
      if (ms != null) RunFormatters.duration(ms / 1000),
      context.tr(
        LocaleKeys.runDetails_banner_passedCount,
        namedArgs: {'count': '${passed ?? 0}'},
      ),
      context.tr(
        LocaleKeys.runDetails_banner_failedCount,
        namedArgs: {'count': '${failed ?? 0}'},
      ),
    ];
    return parts.join(' · ');
  }
}
