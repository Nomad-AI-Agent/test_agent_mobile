import 'package:test_agent_mobile/features/projects/data/models/project_model.dart';
import 'package:test_agent_mobile/features/projects/domain/repo/projects_repo.dart';

class GetProjectUseCase {
  final ProjectsRepo projectsRepo;

  GetProjectUseCase({required this.projectsRepo});

  Future<ProjectModel> execute(String id, {bool refresh = false}) =>
      projectsRepo.getProject(id, refresh: refresh);
}
