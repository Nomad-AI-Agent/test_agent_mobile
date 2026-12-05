import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/shared/runs/domain/entity/runs_result.dart';
import 'package:test_agent_mobile/shared/runs/presentation/run_provider.dart';
import 'package:test_agent_mobile/shared/runs/presentation/runs_revision_provider.dart';
import 'package:test_agent_mobile/features/project_details/domain/entity/project_run_stats.dart';
import 'package:test_agent_mobile/features/projects/data/models/project_model.dart';
import 'package:test_agent_mobile/features/projects/presentation/logic/project_provider.dart';

/// One project. Opens instantly from cache (cache-first strategy);
/// [ProjectDetailNotifier.refresh] goes to the network (network-first).
class ProjectDetailNotifier extends AsyncNotifier<ProjectModel> {
  ProjectDetailNotifier(this.projectId);

  final String projectId;

  @override
  Future<ProjectModel> build() =>
      ref.watch(getProjectUseCaseProvider).execute(projectId);

  Future<void> refresh() async {
    state = await AsyncValue.guard(
      () =>
          ref.read(getProjectUseCaseProvider).execute(projectId, refresh: true),
    );
  }
}

final projectDetailProvider = AsyncNotifierProvider.autoDispose
    .family<ProjectDetailNotifier, ProjectModel, String>(
      ProjectDetailNotifier.new,
    );

/// Runs of one project (GET /runs?project_id=…, cached for offline use).
final projectRunsProvider = FutureProvider.autoDispose
    .family<RunsResult, String>((ref, id) {
      ref.watch(runsRevisionProvider); // a run started / finished
      return ref.watch(getRunsByProjectIdProvider).execute(id);
    });

final projectRunStatsProvider = Provider.autoDispose
    .family<ProjectRunStats?, String>((ref, id) {
      final runs = ref.watch(projectRunsProvider(id)).value?.runs;
      return runs == null ? null : ProjectRunStats.fromRuns(runs);
    });
