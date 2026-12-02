import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/widgets/error_state_view.dart';
import 'package:test_agent_mobile/features/dashboard/data/mapper/run_to_sequence_mapper.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/widgets/section_title.dart';
import 'package:test_agent_mobile/features/dashboard/presentation/widgets/sequence_card.dart';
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
      body = Padding(
        padding: EdgeInsets.symmetric(vertical: 24.h),
        child: const Center(child: CircularProgressIndicator()),
      );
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
              child: SequenceCard(sequence: run.toSequenceItem(), onTap: () {}),
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title: 'Runs', count: runs?.length),
        SizedBox(height: 12.h),
        body,
      ],
    );
  }
}
