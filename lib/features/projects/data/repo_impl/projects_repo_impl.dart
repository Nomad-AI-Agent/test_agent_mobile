import 'package:test_agent_mobile/core/data/network_with_cache.dart';
import 'package:test_agent_mobile/features/projects/data/models/project_model.dart';
import 'package:test_agent_mobile/core/network/api_exception.dart';
import 'package:test_agent_mobile/core/services/connectivity_service.dart';
import 'package:test_agent_mobile/features/projects/data/datasources/project_local_data_srouce.dart';
import 'package:test_agent_mobile/features/projects/data/datasources/project_remote_data_source.dart';
import 'package:test_agent_mobile/features/projects/data/models/create_project_model.dart';
import 'package:test_agent_mobile/features/projects/domain/entities/projects_result.dart'
    show ProjectsResult, ProjectsSource;
import 'package:test_agent_mobile/features/projects/domain/repo/projects_repo.dart';

class ProjectsRepoImpl extends ProjectsRepo {
  final ProjectRemoteDataSource remote;
  final ProjectLocalDataSource local;
  final ConnectivityService connectivity;

  ProjectsRepoImpl({
    required this.remote,
    required this.local,
    required this.connectivity,
  });

  @override
  Future<void> createProject(CreateProjectModel createProjectModel) async {
    final result = await remote.createProject(createProjectModel);
    return result.when(
      onSuccess: (_) {},
      onError: (error) => throw ApiException(error),
    );
  }

  @override
  Future<ProjectsResult> getProjects() async {
    final result = await networkWithCache(
      connectivity: connectivity,
      fetch: remote.getProjects,
      save: local.cacheProjects,
      readCache: local.getAll,
      hasData: isNotEmptyList,
    );
    return ProjectsResult(
      projects: result.data,
      source: result.fromCache ? ProjectsSource.cache : ProjectsSource.network,
    );
  }

  /// One project by id; falls back to the cached project list.
  @override
  Future<ProjectModel> getProject(String id) async {
    final result = await networkWithCache<ProjectModel>(
      connectivity: connectivity,
      fetch: () => remote.getProject(id),
      save: (_) async {}, // the list cache is refreshed by getProjects
      readCache: () async {
        for (final p in await local.getAll()) {
          if (p.id == id) return p;
        }
        return null;
      },
    );
    return result.data;
  }

  @override
  Future<void> deleteProject(String id) async {
    final result = await remote.deleteProject(id);
    return result.when(
      onSuccess: (_) {},
      onError: (error) => throw ApiException(error),
    );
  }
}
