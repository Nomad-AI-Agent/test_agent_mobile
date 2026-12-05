// lib/features/run/data/models/run_form_state.dart
import 'package:test_agent_mobile/features/run/data/models/target_row.dart';

class RunFormState {
  /// Longest user story accepted (the field stops there).
  static const maxStoryLength = 2000;

  final String? selectedProjectId;
  final bool multiRoleEnabled;
  final List<TargetRow> targets;
  final String url;
  final String userStory;
  final bool isSubmitting;

  /// Problem with the single URL, as a translation key (shown under it).
  final String? urlError;

  /// Problems with role targets: target id → translation key.
  final Map<String, String> targetErrors;

  const RunFormState({
    required this.targets,
    this.selectedProjectId,
    this.multiRoleEnabled = false,
    this.url = '',
    this.userStory = '',
    this.isSubmitting = false,
    this.urlError,
    this.targetErrors = const {},
  });

  bool get hasStory => userStory.trim().isNotEmpty;

  /// A URL to start from was entered (validity is checked on launch).
  bool get hasUrl => multiRoleEnabled
      ? targets.any((t) => t.url.trim().isNotEmpty)
      : url.trim().isNotEmpty;

  /// The story is required to launch; a missing or wrong URL is pointed out
  /// at the field when Launch is tapped.
  bool get canSubmit => hasStory && !isSubmitting;

  RunFormState copyWith({
    String? Function()? selectedProjectId,
    bool? multiRoleEnabled,
    List<TargetRow>? targets,
    String? url,
    String? userStory,
    bool? isSubmitting,
    String? Function()? urlError,
    Map<String, String>? targetErrors,
  }) {
    return RunFormState(
      selectedProjectId: selectedProjectId != null
          ? selectedProjectId()
          : this.selectedProjectId,
      multiRoleEnabled: multiRoleEnabled ?? this.multiRoleEnabled,
      targets: targets ?? this.targets,
      url: url ?? this.url,
      userStory: userStory ?? this.userStory,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      urlError: urlError != null ? urlError() : this.urlError,
      targetErrors: targetErrors ?? this.targetErrors,
    );
  }
}
