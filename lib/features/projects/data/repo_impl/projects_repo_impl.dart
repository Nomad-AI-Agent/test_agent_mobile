import 'package:test_agent_mobile/core/data/fetch_strategy.dart';
import 'package:test_agent_mobile/features/projects/data/models/project_model.dart';
import 'package:test_agent_mobile/core/network/errors/api_exception.dart';
import 'package:test_agent_mobile/features/projects/data/datasources/project_local_data_source.dart';
import 'package:test_agent_mobile/features/projects/data/datasources/project_remote_data_source.dart';
import 'package:test_agent_mobile/features/projects/data/models/create_project_model.dart';
import 'package:test_agent_mobile/features/projects/domain/entities/projects_result.dart'
    show ProjectsResult, ProjectsSource;
import 'package:test_agent_mobile/features/projects/domain/repo/projects_repo.dart';

class ProjectsRepoImpl extends ProjectsRepo {
  final ProjectRemoteDataSource remote;
  final ProjectLocalDataSource local;
  final FetchStrategy networkFirst;
  final FetchStrategy cacheFirst;

  ProjectsRepoImpl({
    required this.remote,
    required this.local,
    required this.networkFirst,
    required this.cacheFirst,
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
    final result = await networkFirst.load(
      FetchSource(
        fetch: remote.getProjects,
        save: local.cacheProjects,
        readCache: local.getAll,
        hasData: isNotEmptyList,
      ),
    );
    return ProjectsResult(
      projects: result.data,
      source: result.fromCache ? ProjectsSource.cache : ProjectsSource.network,
    );
  }

  /// One project by id. Opens instantly from the cached project list
  /// (cache first); [refresh] forces the network (network first).
  @override
  Future<ProjectModel> getProject(String id, {bool refresh = false}) async {
    final strategy = refresh ? networkFirst : cacheFirst;
    final result = await strategy.load<ProjectModel>(
      FetchSource(
        fetch: () => remote.getProject(id),
        save: (_) async {}, // the list cache is refreshed by getProjects
        readCache: () async {
          for (final p in await local.getAll()) {
            if (p.id == id) return p;
          }
          return null;
        },
      ),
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
