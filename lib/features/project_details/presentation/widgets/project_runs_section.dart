import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_agent_mobile/core/design/widgets/skeleton/shimmer.dart';
import 'package:test_agent_mobile/features/project_details/presentation/widgets/project_details_skeleton.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/widgets/error_state_view.dart';
import 'package:test_agent_mobile/shared/runs/data/mapper/run_to_sequence_mapper.dart';
import 'package:test_agent_mobile/core/design/widgets/section_title.dart';
import 'package:test_agent_mobile/shared/runs/presentation/widgets/sequence_card.dart';
import 'package:test_agent_mobile/features/project_details/presentation/logic/project_details_providers.dart';
import 'package:test_agent_mobile/features/project_details/presentation/widgets/project_runs_empty.dart';

/// "Runs" heading and the project's run cards (newest first).
class ProjectRunsSection extends ConsumerWidget {
  final String projectId;

  const ProjectRunsSection({super.key, required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final runsAsync = ref.watch(projectRunsProvider(projectId));
    final runs = runsAsync.value?.runs;

    final Widget body;
    if (runs == null && runsAsync.hasError) {
      body = ErrorStateView(
        error: runsAsync.error!,
        onRetry: () => ref.invalidate(projectRunsProvider(projectId)),
      );
    } else if (runs == null) {
      body = const Shimmer(child: ProjectRunsSkeleton());
    } else if (runs.isEmpty) {
      body = const ProjectRunsEmpty();
    } else {
      final sorted = [...runs]
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      body = Column(
        children: [
          for (final run in sorted)
            Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: SequenceCard(sequence: run.toSequenceItem()),
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: context.tr(LocaleKeys.projectDetails_runs),
          count: runs?.length,
        ),
        SizedBox(height: 12.h),
        body,
      ],
    );
  }
}
