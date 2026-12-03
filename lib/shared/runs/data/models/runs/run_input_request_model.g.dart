// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'run_input_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RunInputRequestModel _$RunInputRequestModelFromJson(
  Map<String, dynamic> json,
) => _RunInputRequestModel(
  prompt: json['prompt'] as String? ?? 'Please provide a value',
  inputType: json['input_type'] as String? ?? 'text',
  target: json['target'] as String?,
  contextAction: json['context_action'] as String?,
  description: json['description'] as String?,
);

Map<String, dynamic> _$RunInputRequestModelToJson(
  _RunInputRequestModel instance,
) => <String, dynamic>{
  'prompt': instance.prompt,
  'input_type': instance.inputType,
  'target': instance.target,
  'context_action': instance.contextAction,
  'description': instance.description,
};
