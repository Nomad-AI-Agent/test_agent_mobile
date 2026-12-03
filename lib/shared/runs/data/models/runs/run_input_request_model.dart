import 'package:freezed_annotation/freezed_annotation.dart';

part 'run_input_request_model.freezed.dart';
part 'run_input_request_model.g.dart';

/// The agent paused and asks the user for a value (credentials, an OTP code,
/// a search term…). Sent as the `input_request` live event, and while it's
/// pending also on `GET /runs/{id}` (`waiting_for_input` + `input_request`).
@freezed
abstract class RunInputRequestModel with _$RunInputRequestModel {
  const RunInputRequestModel._();

  const factory RunInputRequestModel({
    @Default('Please provide a value') String prompt,
    @JsonKey(name: 'input_type') @Default('text') String inputType,

    /// CSS selector of the field the value is for.
    String? target,
    @JsonKey(name: 'context_action') String? contextAction,
    String? description,
  }) = _RunInputRequestModel;

  factory RunInputRequestModel.fromJson(Map<String, dynamic> json) =>
      _$RunInputRequestModelFromJson(json);

  String get _hints => '$inputType $prompt ${target ?? ''}'.toLowerCase();

  /// Hide what's typed (passwords, PINs…).
  bool get isSecret =>
      _hints.contains('password') ||
      _hints.contains('passcode') ||
      _hints.contains('secret') ||
      RegExp(r'\bpin\b').hasMatch(_hints);

  bool get isEmail => _hints.contains('email') || _hints.contains('e-mail');

  /// Same question (used to ignore a replayed, already-answered request).
  bool sameQuestionAs(RunInputRequestModel other) =>
      prompt == other.prompt && target == other.target;
}
