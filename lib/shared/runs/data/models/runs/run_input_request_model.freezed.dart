// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'run_input_request_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RunInputRequestModel {

 String get prompt;@JsonKey(name: 'input_type') String get inputType;/// CSS selector of the field the value is for.
 String? get target;@JsonKey(name: 'context_action') String? get contextAction; String? get description;
/// Create a copy of RunInputRequestModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RunInputRequestModelCopyWith<RunInputRequestModel> get copyWith => _$RunInputRequestModelCopyWithImpl<RunInputRequestModel>(this as RunInputRequestModel, _$identity);

  /// Serializes this RunInputRequestModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RunInputRequestModel&&(identical(other.prompt, prompt) || other.prompt == prompt)&&(identical(other.inputType, inputType) || other.inputType == inputType)&&(identical(other.target, target) || other.target == target)&&(identical(other.contextAction, contextAction) || other.contextAction == contextAction)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,prompt,inputType,target,contextAction,description);

@override
String toString() {
  return 'RunInputRequestModel(prompt: $prompt, inputType: $inputType, target: $target, contextAction: $contextAction, description: $description)';
}


}

/// @nodoc
abstract mixin class $RunInputRequestModelCopyWith<$Res>  {
  factory $RunInputRequestModelCopyWith(RunInputRequestModel value, $Res Function(RunInputRequestModel) _then) = _$RunInputRequestModelCopyWithImpl;
@useResult
$Res call({
 String prompt,@JsonKey(name: 'input_type') String inputType, String? target,@JsonKey(name: 'context_action') String? contextAction, String? description
});




}
/// @nodoc
class _$RunInputRequestModelCopyWithImpl<$Res>
    implements $RunInputRequestModelCopyWith<$Res> {
  _$RunInputRequestModelCopyWithImpl(this._self, this._then);

  final RunInputRequestModel _self;
  final $Res Function(RunInputRequestModel) _then;

/// Create a copy of RunInputRequestModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? prompt = null,Object? inputType = null,Object? target = freezed,Object? contextAction = freezed,Object? description = freezed,}) {
  return _then(_self.copyWith(
prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as String,inputType: null == inputType ? _self.inputType : inputType // ignore: cast_nullable_to_non_nullable
as String,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String?,contextAction: freezed == contextAction ? _self.contextAction : contextAction // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RunInputRequestModel].
extension RunInputRequestModelPatterns on RunInputRequestModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RunInputRequestModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RunInputRequestModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RunInputRequestModel value)  $default,){
final _that = this;
switch (_that) {
case _RunInputRequestModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RunInputRequestModel value)?  $default,){
final _that = this;
switch (_that) {
case _RunInputRequestModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String prompt, @JsonKey(name: 'input_type')  String inputType,  String? target, @JsonKey(name: 'context_action')  String? contextAction,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RunInputRequestModel() when $default != null:
return $default(_that.prompt,_that.inputType,_that.target,_that.contextAction,_that.description);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String prompt, @JsonKey(name: 'input_type')  String inputType,  String? target, @JsonKey(name: 'context_action')  String? contextAction,  String? description)  $default,) {final _that = this;
switch (_that) {
case _RunInputRequestModel():
return $default(_that.prompt,_that.inputType,_that.target,_that.contextAction,_that.description);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String prompt, @JsonKey(name: 'input_type')  String inputType,  String? target, @JsonKey(name: 'context_action')  String? contextAction,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _RunInputRequestModel() when $default != null:
return $default(_that.prompt,_that.inputType,_that.target,_that.contextAction,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RunInputRequestModel extends RunInputRequestModel {
  const _RunInputRequestModel({this.prompt = 'Please provide a value', @JsonKey(name: 'input_type') this.inputType = 'text', this.target, @JsonKey(name: 'context_action') this.contextAction, this.description}): super._();
  factory _RunInputRequestModel.fromJson(Map<String, dynamic> json) => _$RunInputRequestModelFromJson(json);

@override@JsonKey() final  String prompt;
@override@JsonKey(name: 'input_type') final  String inputType;
/// CSS selector of the field the value is for.
@override final  String? target;
@override@JsonKey(name: 'context_action') final  String? contextAction;
@override final  String? description;

/// Create a copy of RunInputRequestModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RunInputRequestModelCopyWith<_RunInputRequestModel> get copyWith => __$RunInputRequestModelCopyWithImpl<_RunInputRequestModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RunInputRequestModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RunInputRequestModel&&(identical(other.prompt, prompt) || other.prompt == prompt)&&(identical(other.inputType, inputType) || other.inputType == inputType)&&(identical(other.target, target) || other.target == target)&&(identical(other.contextAction, contextAction) || other.contextAction == contextAction)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,prompt,inputType,target,contextAction,description);

@override
String toString() {
  return 'RunInputRequestModel(prompt: $prompt, inputType: $inputType, target: $target, contextAction: $contextAction, description: $description)';
}


}

/// @nodoc
abstract mixin class _$RunInputRequestModelCopyWith<$Res> implements $RunInputRequestModelCopyWith<$Res> {
  factory _$RunInputRequestModelCopyWith(_RunInputRequestModel value, $Res Function(_RunInputRequestModel) _then) = __$RunInputRequestModelCopyWithImpl;
@override @useResult
$Res call({
 String prompt,@JsonKey(name: 'input_type') String inputType, String? target,@JsonKey(name: 'context_action') String? contextAction, String? description
});




}
/// @nodoc
class __$RunInputRequestModelCopyWithImpl<$Res>
    implements _$RunInputRequestModelCopyWith<$Res> {
  __$RunInputRequestModelCopyWithImpl(this._self, this._then);

  final _RunInputRequestModel _self;
  final $Res Function(_RunInputRequestModel) _then;

/// Create a copy of RunInputRequestModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? prompt = null,Object? inputType = null,Object? target = freezed,Object? contextAction = freezed,Object? description = freezed,}) {
  return _then(_RunInputRequestModel(
prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as String,inputType: null == inputType ? _self.inputType : inputType // ignore: cast_nullable_to_non_nullable
as String,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String?,contextAction: freezed == contextAction ? _self.contextAction : contextAction // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
