import 'package:test_agent_mobile/core/data/command/app_command.dart';
import 'package:test_agent_mobile/features/projects/data/models/create_project_model.dart';
import 'package:test_agent_mobile/features/projects/domain/use_cases/create_project_use_case.dart';
import 'package:test_agent_mobile/features/projects/domain/use_cases/delete_project_use_case.dart';

class CreateProjectCommand extends AppCommand<void> {
  const CreateProjectCommand(this._createProject, this.project);

  final CreateProjectUseCase _createProject;
  final CreateProjectModel project;

  @override
  String get key => 'create_project';

  @override
  String get failureMessage => "Couldn't create the project. Please try again.";

  @override
  String get successMessage => 'Project "${project.name}" created';

  @override
  Future<void> execute() => _createProject.execute(project);
}

class DeleteProjectCommand extends AppCommand<void> {
  const DeleteProjectCommand(this._deleteProject, this.projectId, this.name);

  final DeleteProjectUseCase _deleteProject;
  final String projectId;
  final String name;

  @override
  String get key => 'delete_project:$projectId';

  @override
  String get failureMessage => "Couldn't delete the project. Please try again.";

  @override
  String get successMessage => 'Deleted "$name"';

  @override
  Future<void> execute() => _deleteProject.execute(projectId);
}
