import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:test_agent_mobile/core/design/widgets/skeleton/shimmer.dart';
import 'package:test_agent_mobile/core/design/widgets/skeleton/skeletons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/shared/routes.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/core/design/widgets/error_state_view.dart';
import 'package:test_agent_mobile/features/projects/data/helper/project_model_mapper.dart';
import 'package:test_agent_mobile/features/projects/presentation/logic/notifiers/get_projects_notifier.dart';
import 'package:test_agent_mobile/features/projects/presentation/logic/notifiers/project_pagination_notifier.dart';
import 'package:test_agent_mobile/features/projects/presentation/logic/project_provider.dart';
import 'package:test_agent_mobile/features/projects/presentation/widgets/create_project_fab.dart';
import 'package:test_agent_mobile/features/projects/presentation/widgets/pagination_controls.dart';
import 'package:test_agent_mobile/features/projects/presentation/widgets/project_card.dart';
import 'package:test_agent_mobile/features/projects/presentation/widgets/projects_empty_state.dart';
import 'package:test_agent_mobile/features/projects/presentation/widgets/projects_summary.dart';

/// Summary, project cards and page controls, with pull-to-refresh.
class ProjectsListView extends ConsumerWidget {
  final VoidCallback onClearSearch;

  const ProjectsListView({super.key, required this.onClearSearch});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(projectsListProvider);
    final all = state.value?.projects;

    if (state.hasError && all == null) {
      return ErrorStateView(
        error: state.error!,
        onRetry: () => ref.read(projectsListProvider.notifier).refresh(),
      );
    }
    if (all == null) {
      return Shimmer(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.only(top: 8.h),
          child: const SkeletonList(item: ProjectCardSkeleton(), count: 6),
        ),
      );
    }

    final pageData = ref.watch(projectsPageDataProvider);
    final children = <Widget>[];

    if (!pageData.hasProjects) {
      children.add(
        ProjectsEmptyState(
          icon: Icons.create_new_folder_outlined,
          title: context.tr(LocaleKeys.projects_empty_title),
          message: context.tr(LocaleKeys.projects_empty_message),
          actionLabel: context.tr(LocaleKeys.projects_createProject),
          onAction: () => showCreateProjectSheet(context),
        ),
      );
    } else if (!pageData.hasMatches) {
      children.add(
        ProjectsEmptyState(
          icon: Icons.search_off_rounded,
          title: context.tr(LocaleKeys.projects_noMatches_title),
          message: context.tr(LocaleKeys.projects_noMatches_message),
          actionLabel: context.tr(LocaleKeys.projects_noMatches_clearSearch),
          onAction: onClearSearch,
        ),
      );
    } else {
      children.add(
        ProjectsSummary(
          projects: all.length,
          runs: all.fold(0, (sum, p) => sum + p.runsCount),
        ),
      );
      for (final project in pageData.pageItems) {
        children.add(
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: ProjectCard(
              project: project.toEntity(),
              onTap: () => context.pushNamed(
                Routes.projectDetails,
                pathParameters: {'id': project.id},
              ),
            ),
          ),
        );
      }
      children.add(
        Padding(
          padding: EdgeInsets.only(top: 8.h),
          child: PaginationControls(
            currentPage: pageData.currentPage,
            totalPages: pageData.totalPages,
            onPageChanged: (page) =>
                ref.read(projectsPaginationProvider.notifier).setPage(page),
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: context.colors.primary,
      backgroundColor: context.colors.surfaceContainerLow,
      onRefresh: () => ref.read(projectsListProvider.notifier).refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        // Extra bottom space so the "New project" button never covers a card.
        padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 88.h),
        children: children,
      ),
    );
  }
}
