import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_run_response_model.freezed.dart';
part 'create_run_response_model.g.dart';

@freezed
abstract class CreateRunResponseModel with _$CreateRunResponseModel {
  const factory CreateRunResponseModel({
    @JsonKey(name: 'run_id') required String runId,
  }) = _CreateRunResponseModel;

  factory CreateRunResponseModel.fromJson(Map<String, dynamic> json) =>
      _$CreateRunResponseModelFromJson(json);
}
