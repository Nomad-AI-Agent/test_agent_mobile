import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:test_agent_mobile/features/run_details/presentation/widgets/run_details_skeleton.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/network/api_urls.dart';
import 'package:test_agent_mobile/core/data/command/command_result.dart';
import 'package:test_agent_mobile/core/design/widgets/app_snack_bar.dart';
import 'package:test_agent_mobile/core/design/widgets/command_feedback.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/run_step_model.dart';
import 'package:test_agent_mobile/shared/runs/domain/entity/run_status.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/core/design/widgets/error_state_view.dart';
import 'package:test_agent_mobile/core/design/widgets/section_title.dart';
import 'package:test_agent_mobile/features/run_details/domain/run_session_state.dart';
import 'package:test_agent_mobile/features/run_details/presentation/logic/run_session_notifier.dart';
import 'package:test_agent_mobile/features/run_details/presentation/widgets/live_screenshot_view.dart';
import 'package:test_agent_mobile/features/run_details/presentation/widgets/recording_card.dart';
import 'package:test_agent_mobile/features/run_details/presentation/widgets/run_controls.dart';
import 'package:test_agent_mobile/features/run_details/presentation/widgets/run_details_top_bar.dart';
import 'package:test_agent_mobile/features/run_details/presentation/widgets/run_input_request_card.dart';
import 'package:test_agent_mobile/features/run_details/presentation/widgets/run_status_banner.dart';
import 'package:test_agent_mobile/features/run_details/presentation/widgets/run_story_card.dart';
import 'package:test_agent_mobile/features/run_details/presentation/widgets/run_summary_card.dart';
import 'package:test_agent_mobile/core/design/widgets/unavailable_view.dart';
import 'package:test_agent_mobile/features/run_details/presentation/widgets/run_video_page.dart';
import 'package:test_agent_mobile/features/run_details/presentation/widgets/screenshot_gallery_page.dart';
import 'package:test_agent_mobile/features/run_details/presentation/widgets/step_tile.dart';

/// Live execution view while a run is going, and its full report after.
class RunDetailsScreen extends ConsumerWidget {
  final String runId;

  const RunDetailsScreen({super.key, required this.runId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(runSessionProvider(runId));
    final session = async.value;

    final Widget body;
    if (session == null && UnavailableView.matches(async.error)) {
      body = UnavailableView(
        title: context.tr(LocaleKeys.runDetails_unavailable),
      );
    } else if (session == null && async.hasError) {
      body = ErrorStateView(
        error: async.error!,
        onRetry: () => ref.invalidate(runSessionProvider(runId)),
      );
    } else if (session == null) {
      body = const RunDetailsSkeleton();
    } else {
      body = _RunBody(runId: runId, session: session);
    }

    final isLive =
        session != null &&
        (session.isLive ||
            session.run.isActive ||
            // A status this app doesn't know yet: not assumed to be over.
            session.run.effectiveStatus == RunStatus.unknown);

    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            RunDetailsTopBar(
              title: context.tr(
                isLive
                    ? LocaleKeys.runDetails_titleLive
                    : LocaleKeys.runDetails_titleReport,
              ),
              runId: runId,
              onBack: () => context.pop(),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class _RunBody extends ConsumerWidget {
  final String runId;
  final RunSessionState session;

  const _RunBody({required this.runId, required this.session});

  /// Runs a control (pause / resume / stop) and tells the user if it failed.
  Future<void> _act(
    BuildContext context,
    WidgetRef ref,
    Future<CommandResult<void>> Function() action,
  ) async {
    showCommandResult(ref, await action());
  }

  Future<void> _confirmStop(BuildContext context, VoidCallback onStop) async {
    final c = context.colors;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: c.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22.r),
        ),
        title: Text(
          context.tr(LocaleKeys.runDetails_stopDialog_title),
          style: TextStyle(
            fontFamily: 'Newsreader',
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: c.onSurface,
          ),
        ),
        content: Text(
          context.tr(LocaleKeys.runDetails_stopDialog_body),
          style: TextStyle(fontSize: 14.sp, color: c.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              context.tr(LocaleKeys.runDetails_stopDialog_keepRunning),
              style: TextStyle(color: c.textPrimary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              context.tr(LocaleKeys.runDetails_stopDialog_confirm),
              style: TextStyle(color: c.fail),
            ),
          ),
        ],
      ),
    );
    if (ok == true) onStop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(runSessionProvider(runId).notifier);
    final run = session.run;
    final steps = session.steps;
    final status = run.effectiveStatus;
    final active = run.isActive;
    final paused = status == RunStatus.paused;
    // A status this app doesn't know yet: shown as in progress (and
    // re-checked) rather than as a finished report.
    final unknown = status == RunStatus.unknown;
    final isLive = session.isLive || active || unknown;

    // Screenshots in step order, for the live frame and the gallery.
    final shots = <({int stepIndex, GalleryShot shot})>[];
    for (var i = 0; i < steps.length; i++) {
      final url = ApiUrls.screenshot(runId, steps[i].screenshot);
      if (url != null) {
        shots.add((
          stepIndex: i,
          shot: GalleryShot(url: url, caption: _caption(context, i, steps[i])),
        ));
      }
    }
    final gallery = [for (final s in shots) s.shot];
    final latest = shots.isEmpty ? null : shots.last;

    String? roleOf(RunStepModel step) {
      final targets = run.targets;
      if (targets == null || targets.length < 2) return null;
      final i = step.targetIndex ?? 0;
      return i >= 0 && i < targets.length ? targets[i].role : null;
    }

    final showControls = run.canceled != true && (active || paused);
    final finished = !active && !paused && !unknown && !session.isLive;
    final summary = run.summary?.trim() ?? '';

    return RefreshIndicator(
      color: context.colors.primary,
      backgroundColor: context.colors.surfaceContainerLow,
      onRefresh: () async {
        final failed = context.tr(LocaleKeys.runDetails_refreshFailed);
        if (!await notifier.refresh()) {
          AppSnackBar.show(failed, tone: SnackTone.error);
        }
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 0),
            sliver: SliverList.list(
              children: [
                RunStatusBanner(
                  session: session,
                  onReconnect: notifier.reconnect,
                ),
                if (showControls) ...[
                  SizedBox(height: 10.h),
                  RunControls(
                    // Not before it has started: nothing to pause yet.
                    canPause:
                        active &&
                        status != RunStatus.pauseRequested &&
                        status != RunStatus.pending,
                    canResume: paused,
                    canCancel: active || paused,
                    busy: session.busy,
                    onPause: () => _act(context, ref, notifier.pause),
                    onResume: () => _act(context, ref, notifier.resume),
                    onCancel: () => _confirmStop(
                      context,
                      () => _act(context, ref, notifier.cancel),
                    ),
                  ),
                ],
                if (session.pendingInput != null) ...[
                  SizedBox(height: 12.h),
                  RunInputRequestCard(
                    runId: runId,
                    request: session.pendingInput!,
                    onSubmit: (value) =>
                        _act(context, ref, () => notifier.submitInput(value)),
                  ),
                ],
                SizedBox(height: 16.h),
                if (finished) ...[
                  // No step ran (stopped or failed before starting): there's
                  // no recording to play.
                  if (steps.isNotEmpty) ...[
                    RecordingCard(
                      posterUrl: gallery.isEmpty ? null : gallery.first.url,
                      onPlay: () =>
                          RunVideoPage.open(context, ApiUrls.video(runId)),
                    ),
                    SizedBox(height: 14.h),
                  ],
                  if (summary.isNotEmpty) ...[
                    RunSummaryCard(summary: summary),
                    SizedBox(height: 14.h),
                  ],
                ] else ...[
                  LiveScreenshotView(
                    url: latest?.shot.url,
                    caption: latest?.shot.caption ?? run.url,
                    isLive: isLive,
                    onTap: () => ScreenshotGalleryPage.open(
                      context,
                      gallery,
                      initialIndex: gallery.length - 1,
                    ),
                  ),
                  SizedBox(height: 14.h),
                ],
                RunStoryCard(run: run),
                SizedBox(height: 24.h),
                SectionTitle(
                  title: context.tr(LocaleKeys.runDetails_steps_title),
                  count: steps.length,
                ),
                SizedBox(height: 14.h),
              ],
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 32.h),
            sliver: steps.isEmpty
                ? SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      child: Text(
                        context.tr(
                          isLive
                              ? LocaleKeys.runDetails_steps_starting
                              : LocaleKeys.runDetails_steps_none,
                        ),
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: context.colors.textMuted,
                        ),
                      ),
                    ),
                  )
                // Built lazily: long runs only build the steps on screen.
                : SliverList.builder(
                    itemCount: steps.length,
                    itemBuilder: (context, i) => StepTile(
                      key: ValueKey('step-$i'),
                      number: i + 1,
                      step: steps[i],
                      role: roleOf(steps[i]),
                      isLive: isLive,
                      isLast: i == steps.length - 1,
                      screenshotUrl: ApiUrls.screenshot(
                        runId,
                        steps[i].screenshot,
                      ),
                      onOpenScreenshot: () => ScreenshotGalleryPage.open(
                        context,
                        gallery,
                        initialIndex: shots.indexWhere((s) => s.stepIndex == i),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  static String _caption(BuildContext context, int i, RunStepModel step) {
    final parts = [
      context.tr(
        LocaleKeys.runDetails_steps_caption,
        namedArgs: {'number': '${i + 1}'},
      ),
      if (step.action?.isNotEmpty ?? false) step.action!,
    ].join(' · ');
    final desc = step.description?.trim() ?? '';
    return desc.isEmpty ? parts : '$parts — $desc';
  }
}
