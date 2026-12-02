import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/run/domain/entity/runs_result.dart';
import 'package:test_agent_mobile/core/run/presentation/run_provider.dart';
import 'package:test_agent_mobile/features/project_details/domain/entity/project_run_stats.dart';
import 'package:test_agent_mobile/features/projects/data/models/project_model.dart';
import 'package:test_agent_mobile/features/projects/presentation/logic/project_provider.dart';

/// GET /projects/{id} (falls back to the cached list when offline).
final projectDetailProvider = FutureProvider.autoDispose
    .family<ProjectModel, String>(
      (ref, id) => ref.watch(getProjectUseCaseProvider).execute(id),
    );

/// Runs of one project (GET /runs?project_id=…, cached for offline use).
final projectRunsProvider = FutureProvider.autoDispose
    .family<RunsResult, String>(
      (ref, id) => ref.watch(getRunsByProjectIdProvider).execute(id),
    );

final projectRunStatsProvider = Provider.autoDispose
    .family<ProjectRunStats?, String>((ref, id) {
      final runs = ref.watch(projectRunsProvider(id)).value?.runs;
      return runs == null ? null : ProjectRunStats.fromRuns(runs);
    });
