import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:test_agent_mobile/core/security/sensitive_text.dart';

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

  /// Hide what's typed (passwords, PINs…), and never offer the reply box
  /// in a notification.
  bool get isSecret => SensitiveText.isSecret(_hints);

  /// A one-time code (OTP / 2FA): number keyboard and SMS-code autofill.
  bool get isOneTimeCode => !isSecret && SensitiveText.isOneTimeCode(_hints);

  /// Either: the keyboard mustn't learn or suggest it.
  bool get isSensitive => isSecret || isOneTimeCode;

  bool get isEmail => _hints.contains('email') || _hints.contains('e-mail');

  /// Same question (used to ignore a replayed, already-answered request).
  bool sameQuestionAs(RunInputRequestModel other) =>
      prompt == other.prompt && target == other.target;
}
