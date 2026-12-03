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

    // (icon/dot color, background, title, subtitle, live?)
    final (
      Color color,
      Color bg,
      String title,
      String subtitle,
      bool live,
    ) = session.pendingInput != null
        ? (
            c.warn,
            c.warnDim,
            'Waiting for your input',
            'The agent is paused until you answer below.',
            true,
          )
        : switch (session.live) {
            LiveStatus.connecting => (
              c.warn,
              c.warnDim,
              'Connecting…',
              'Opening the live feed',
              true,
            ),
            LiveStatus.offline => (
              c.warn,
              c.warnDim,
              "You're offline",
              "Your test keeps running on the server. We'll reconnect when "
                  "you're back online.",
              false,
            ),
            LiveStatus.reconnecting => (
              c.warn,
              c.warnDim,
              'Reconnecting…',
              'The live feed dropped. Trying again.',
              true,
            ),
            LiveStatus.running => (
              c.pass,
              c.passDim,
              'LIVE',
              '$stepCount step${stepCount == 1 ? '' : 's'} recorded',
              true,
            ),
            LiveStatus.pauseRequested => (
              c.warn,
              c.warnDim,
              'Pausing…',
              'Finishing the current step',
              true,
            ),
            LiveStatus.cancelRequested => (
              c.fail,
              c.failDim,
              'Stopping…',
              run.cancelReason ?? 'Cancel requested',
              true,
            ),
            LiveStatus.paused => (
              c.warn,
              c.warnDim,
              'Paused',
              'Checkpoint saved',
              false,
            ),
            LiveStatus.disconnected => (
              c.fail,
              c.failDim,
              'Disconnected',
              'The live feed dropped',
              false,
            ),
            LiveStatus.error => (
              c.fail,
              c.failDim,
              'Live feed error',
              session.streamError ?? 'Something went wrong',
              false,
            ),
            null when status == RunStatus.canceled => (
              c.warn,
              c.warnDim,
              'Canceled',
              run.cancelReason ?? 'Stopped before finishing',
              false,
            ),
            null when status == RunStatus.paused => (
              c.warn,
              c.warnDim,
              'Paused',
              'Checkpoint saved — resume any time',
              false,
            ),
            null when status == RunStatus.pass => (
              c.pass,
              c.passDim,
              'PASSED',
              _finishedLine(run.totalDurationMs, run.passed, run.failed),
              false,
            ),
            null when status == RunStatus.fail => (
              c.fail,
              c.failDim,
              'FAILED',
              _finishedLine(run.totalDurationMs, run.passed, run.failed),
              false,
            ),
            null => (
              c.textMuted,
              c.surfaceContainerHighest,
              run.overallStatus.toUpperCase(),
              'Waiting for the agent',
              false,
            ),
          };

    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 10.h, 8.w, 10.h),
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
              child: Icon(_iconFor(title), size: 16.sp, color: color),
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
                'Reconnect',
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

  static String _finishedLine(int? ms, int? passed, int? failed) {
    final parts = <String>[
      if (ms != null) RunFormatters.duration(ms / 1000),
      '${passed ?? 0} passed',
      '${failed ?? 0} failed',
    ];
    return parts.join(' · ');
  }

  static IconData _iconFor(String title) => switch (title) {
    'PASSED' => Icons.check_circle_rounded,
    'FAILED' => Icons.cancel_rounded,
    'Canceled' => Icons.block_rounded,
    'Paused' => Icons.pause_circle_rounded,
    "You're offline" => Icons.wifi_off_rounded,
    _ => Icons.error_outline_rounded,
  };
}
