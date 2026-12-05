import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:test_agent_mobile/features/project_details/presentation/widgets/project_details_skeleton.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/widgets/command_feedback.dart';
import 'package:test_agent_mobile/features/projects/domain/commands/project_commands.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/core/design/widgets/error_state_view.dart';
import 'package:test_agent_mobile/core/design/widgets/unavailable_view.dart';
import 'package:test_agent_mobile/features/navigation/nav_index_provider.dart';
import 'package:test_agent_mobile/features/project_details/domain/entity/project_run_stats.dart';
import 'package:test_agent_mobile/features/project_details/presentation/logic/project_details_providers.dart';
import 'package:test_agent_mobile/features/project_details/presentation/widgets/delete_project_dialog.dart';
import 'package:test_agent_mobile/features/project_details/presentation/widgets/new_run_button.dart';
import 'package:test_agent_mobile/features/project_details/presentation/widgets/project_details_header.dart';
import 'package:test_agent_mobile/features/project_details/presentation/widgets/project_details_top_bar.dart';
import 'package:test_agent_mobile/features/project_details/presentation/widgets/project_health_card.dart';
import 'package:test_agent_mobile/features/project_details/presentation/widgets/project_runs_section.dart';
import 'package:test_agent_mobile/features/projects/presentation/logic/notifiers/get_projects_notifier.dart';
import 'package:test_agent_mobile/features/projects/presentation/logic/project_provider.dart';
import 'package:test_agent_mobile/features/run/presentation/logic/run_form_notifier.dart';

/// One project: header, pass-rate health card, "New run", and its runs.
class ProjectDetails extends ConsumerStatefulWidget {
  final String projectId;

  const ProjectDetails({super.key, required this.projectId});

  @override
  ConsumerState<ProjectDetails> createState() => _ProjectDetailsState();
}

class _ProjectDetailsState extends ConsumerState<ProjectDetails> {
  bool _deleting = false;

  String get _id => widget.projectId;

  Future<void> _refresh() async {
    ref.invalidate(projectRunsProvider(_id));
    await Future.wait<void>([
      ref.read(projectDetailProvider(_id).notifier).refresh(),
      ref.read(projectRunsProvider(_id).future).then((_) {}),
    ]).catchError((_) => <void>[]);
  }

  /// Preselect this project in the Run tab and go there.
  void _startNewRun() {
    ref.read(runFormProvider.notifier).setProject(_id);
    ref.read(navIndexProvider.notifier).select(NavTab.run);
    context.pop();
  }

  Future<void> _delete(String name) async {
    if (!await confirmDeleteProject(context, name) || !mounted) return;
    setState(() => _deleting = true);
    final result = await runCommand(
      ref,
      DeleteProjectCommand(ref.read(deleteProjectUseCaseProvider), _id, name),
    );
    if (!result.isSuccess) {
      if (mounted) setState(() => _deleting = false);
      return; // the reason is already shown
    }
    // Don't leave a deleted project selected in the Run form.
    if (ref.read(runFormProvider).selectedProjectId == _id) {
      ref.read(runFormProvider.notifier).setProject(null);
    }
    ref.invalidate(projectsListProvider);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final projectAsync = ref.watch(projectDetailProvider(_id));
    final project = projectAsync.value;
    final stats = ref.watch(projectRunStatsProvider(_id));

    final Widget body;
    if (project == null && UnavailableView.matches(projectAsync.error)) {
      body = UnavailableView(
        title: context.tr(LocaleKeys.projectDetails_unavailable),
      );
    } else if (project == null && projectAsync.hasError) {
      body = ErrorStateView(
        error: projectAsync.error!,
        onRetry: () => ref.invalidate(projectDetailProvider(_id)),
      );
    } else if (project == null) {
      body = const ProjectDetailsSkeleton();
    } else {
      body = RefreshIndicator(
        color: context.colors.primary,
        backgroundColor: context.colors.surfaceContainerLow,
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 32.h),
          children: [
            ProjectDetailsHeader(project: project),
            SizedBox(height: 22.h),
            ProjectHealthCard(
              stats:
                  stats ??
                  const ProjectRunStats(
                    total: 0,
                    passed: 0,
                    failed: 0,
                    inProgress: 0,
                  ),
            ),
            SizedBox(height: 14.h),
            NewRunButton(onPressed: _startNewRun),
            SizedBox(height: 28.h),
            ProjectRunsSection(projectId: _id),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                ProjectDetailsTopBar(
                  onBack: () => context.pop(),
                  onDelete: project == null || _deleting
                      ? null
                      : () => _delete(project.name),
                ),
                Expanded(child: body),
              ],
            ),
            if (_deleting)
              Positioned.fill(
                child: ColoredBox(
                  color: context.colors.surface.withValues(alpha: 0.6),
                  child: const Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
