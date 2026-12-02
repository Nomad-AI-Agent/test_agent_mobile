import 'package:test_agent_mobile/features/projects/domain/repo/projects_repo.dart';

class DeleteProjectUseCase {
  final ProjectsRepo projectsRepo;

  DeleteProjectUseCase({required this.projectsRepo});

  Future<void> execute(String id) => projectsRepo.deleteProject(id);
}
