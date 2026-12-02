/// Command pattern for user actions (things that change data: start a run,
/// accept an invitation, delete a project…).
///
/// Each action is a small object with everything needed to perform it, so
/// one [CommandRunner] can run any of them the same way: track that it's
/// running, log it, turn failures into a message for the user, and offer
/// Undo where possible. Reads (lists, details) stay plain use cases.
abstract class AppCommand<T> {
  const AppCommand();

  /// Identifies this action on this item, e.g. `pause_run:abc`. While it
  /// runs, the same key can't run again (double taps are ignored), and
  /// widgets can show a spinner for it.
  String get key;

  /// Shown when it fails and the server gave no reason.
  String get failureMessage;

  /// Optional confirmation shown when it succeeds.
  String? get successMessage => null;

  /// Whether it needs the server. If so and the device is offline, the
  /// runner doesn't try (no long timeout) and says the user is offline.
  /// Local-only actions (e.g. marking notifications read) override this.
  bool get requiresNetwork => true;

  Future<T> execute();
}

/// A command that can be taken back right after it ran.
abstract class UndoableCommand<T> extends AppCommand<T> {
  const UndoableCommand();

  /// Reverts what [execute] did. Only called after it succeeded.
  Future<void> undo();
}
