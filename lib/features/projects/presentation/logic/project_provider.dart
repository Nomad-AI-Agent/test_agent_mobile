import 'package:test_agent_mobile/features/projects/domain/use_cases/get_project_use_case.dart';
import 'package:test_agent_mobile/features/projects/domain/use_cases/delete_project_use_case.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/data/settable_notifier.dart';
import 'package:test_agent_mobile/core/data/fetch_strategy.dart';
import 'package:test_agent_mobile/core/storage/database_provider.dart';
import 'package:test_agent_mobile/core/network/network_providers.dart';
import 'package:test_agent_mobile/features/projects/data/datasources/projects_api.dart';
import 'package:test_agent_mobile/features/projects/data/datasources/project_local_data_source.dart';
import 'package:test_agent_mobile/features/projects/data/datasources/project_remote_data_source.dart';
import 'package:test_agent_mobile/features/projects/data/models/project_model.dart';
import 'package:test_agent_mobile/features/projects/data/repo_impl/projects_repo_impl.dart';
import 'package:test_agent_mobile/features/projects/domain/entities/projects_page_data.dart';
import 'package:test_agent_mobile/features/projects/domain/use_cases/create_project_use_case.dart';
import 'package:test_agent_mobile/features/projects/domain/use_cases/get_all_projects_use_case.dart';
import 'package:test_agent_mobile/features/projects/presentation/logic/notifiers/get_projects_notifier.dart';
import 'package:test_agent_mobile/features/projects/presentation/logic/notifiers/project_pagination_notifier.dart';

final projectRemoteDataSourceProvider = Provider<ProjectRemoteDataSourceImpl>((
  ref,
) {
  return ProjectRemoteDataSourceImpl(
    apiService: ProjectsApi(ref.watch(dioProvider)),
  );
});

final projectLocalDataSourceProvider = Provider<ProjectLocalDataSource>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return ProjectLocalDataSourceImpl(dao: db.projectsDao);
});

final projectRepoProvider = Provider<ProjectsRepoImpl>((ref) {
  return ProjectsRepoImpl(
    remote: ref.watch(projectRemoteDataSourceProvider),
    local: ref.watch(projectLocalDataSourceProvider),
    networkFirst: ref.watch(networkFirstStrategyProvider),
    cacheFirst: ref.watch(cacheFirstStrategyProvider),
  );
});
final createProjectUsecase = Provider<CreateProjectUseCase>((ref) {
  final projectRepo = ref.watch(projectRepoProvider);
  return CreateProjectUseCase(projectsRepo: projectRepo);
});

final getProjectsUseCase = Provider<GetAllProjectsUseCase>((ref) {
  final projectRepo = ref.watch(projectRepoProvider);
  return GetAllProjectsUseCase(projectsRepo: projectRepo);
});

final projectSearchQueryProvider =
    NotifierProvider<SettableNotifier<String>, String>(
      () => SettableNotifier(''),
    );

final filteredProjectsProvider = Provider<List<ProjectModel>>((ref) {
  final allProjects = ref.watch(projectsListProvider).value?.projects ?? [];
  final query = ref.watch(projectSearchQueryProvider).trim().toLowerCase();
  if (query.isEmpty) return allProjects;
  return allProjects
      .where((p) => p.name.toLowerCase().contains(query))
      .toList();
});

final projectsPageDataProvider = Provider<ProjectsPageData>((ref) {
  final allProjects = ref.watch(projectsListProvider).value?.projects ?? [];
  final filtered = ref.watch(filteredProjectsProvider);
  final currentPage = ref.watch(projectsPaginationProvider);

  final totalPages = filtered.isEmpty
      ? 1
      : (filtered.length / projectsPageSize).ceil();
  final safePage = currentPage > totalPages ? totalPages : currentPage;

  final startIndex = (safePage - 1) * projectsPageSize;
  final endIndex = (startIndex + projectsPageSize).clamp(0, filtered.length);
  final pageItems = filtered.isEmpty
      ? <ProjectModel>[]
      : filtered.sublist(startIndex, endIndex);

  return ProjectsPageData(
    pageItems: pageItems,
    totalPages: totalPages,
    currentPage: safePage,
    hasProjects: allProjects.isNotEmpty,
    hasMatches: filtered.isNotEmpty,
  );
});

final getProjectUseCaseProvider = Provider<GetProjectUseCase>((ref) {
  return GetProjectUseCase(projectsRepo: ref.watch(projectRepoProvider));
});

final deleteProjectUseCaseProvider = Provider<DeleteProjectUseCase>((ref) {
  return DeleteProjectUseCase(projectsRepo: ref.watch(projectRepoProvider));
});
