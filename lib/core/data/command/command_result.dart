import 'package:test_agent_mobile/core/data/command/app_command.dart';

/// What running a command produced.
sealed class CommandResult<T> {
  const CommandResult(this.command);

  final AppCommand<T> command;

  bool get isSuccess => this is CommandSuccess<T>;
}

class CommandSuccess<T> extends CommandResult<T> {
  const CommandSuccess(super.command, this.value);

  final T value;
}

class CommandFailure<T> extends CommandResult<T> {
  const CommandFailure(super.command, this.message, this.error);

  /// What to tell the user: the server's reason, or the command's fallback.
  final String message;
  final Object error;
}

/// The same key was already running, so this run was ignored.
class CommandSkipped<T> extends CommandResult<T> {
  const CommandSkipped(super.command);
}
