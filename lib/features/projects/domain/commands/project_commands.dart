import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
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
  String get failureMessage => LocaleKeys.projects_commands_createFailed.tr();

  @override
  String get successMessage => LocaleKeys.projects_commands_createSuccess.tr(
    namedArgs: {'name': project.name},
  );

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
  String get failureMessage => LocaleKeys.projects_commands_deleteFailed.tr();

  @override
  String get successMessage =>
      LocaleKeys.projects_commands_deleteSuccess.tr(namedArgs: {'name': name});

  @override
  Future<void> execute() => _deleteProject.execute(projectId);
}
