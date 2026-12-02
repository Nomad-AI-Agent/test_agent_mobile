// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_run_response_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateRunResponseModel {

@JsonKey(name: 'run_id') String get runId;
/// Create a copy of CreateRunResponseModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateRunResponseModelCopyWith<CreateRunResponseModel> get copyWith => _$CreateRunResponseModelCopyWithImpl<CreateRunResponseModel>(this as CreateRunResponseModel, _$identity);

  /// Serializes this CreateRunResponseModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateRunResponseModel&&(identical(other.runId, runId) || other.runId == runId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,runId);

@override
String toString() {
  return 'CreateRunResponseModel(runId: $runId)';
}


}

/// @nodoc
abstract mixin class $CreateRunResponseModelCopyWith<$Res>  {
  factory $CreateRunResponseModelCopyWith(CreateRunResponseModel value, $Res Function(CreateRunResponseModel) _then) = _$CreateRunResponseModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'run_id') String runId
});




}
/// @nodoc
class _$CreateRunResponseModelCopyWithImpl<$Res>
    implements $CreateRunResponseModelCopyWith<$Res> {
  _$CreateRunResponseModelCopyWithImpl(this._self, this._then);

  final CreateRunResponseModel _self;
  final $Res Function(CreateRunResponseModel) _then;

/// Create a copy of CreateRunResponseModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? runId = null,}) {
  return _then(_self.copyWith(
runId: null == runId ? _self.runId : runId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateRunResponseModel].
extension CreateRunResponseModelPatterns on CreateRunResponseModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateRunResponseModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateRunResponseModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateRunResponseModel value)  $default,){
final _that = this;
switch (_that) {
case _CreateRunResponseModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateRunResponseModel value)?  $default,){
final _that = this;
switch (_that) {
case _CreateRunResponseModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'run_id')  String runId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateRunResponseModel() when $default != null:
return $default(_that.runId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'run_id')  String runId)  $default,) {final _that = this;
switch (_that) {
case _CreateRunResponseModel():
return $default(_that.runId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'run_id')  String runId)?  $default,) {final _that = this;
switch (_that) {
case _CreateRunResponseModel() when $default != null:
return $default(_that.runId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateRunResponseModel implements CreateRunResponseModel {
  const _CreateRunResponseModel({@JsonKey(name: 'run_id') required this.runId});
  factory _CreateRunResponseModel.fromJson(Map<String, dynamic> json) => _$CreateRunResponseModelFromJson(json);

@override@JsonKey(name: 'run_id') final  String runId;

/// Create a copy of CreateRunResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateRunResponseModelCopyWith<_CreateRunResponseModel> get copyWith => __$CreateRunResponseModelCopyWithImpl<_CreateRunResponseModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateRunResponseModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateRunResponseModel&&(identical(other.runId, runId) || other.runId == runId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,runId);

@override
String toString() {
  return 'CreateRunResponseModel(runId: $runId)';
}


}

/// @nodoc
abstract mixin class _$CreateRunResponseModelCopyWith<$Res> implements $CreateRunResponseModelCopyWith<$Res> {
  factory _$CreateRunResponseModelCopyWith(_CreateRunResponseModel value, $Res Function(_CreateRunResponseModel) _then) = __$CreateRunResponseModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'run_id') String runId
});




}
/// @nodoc
class __$CreateRunResponseModelCopyWithImpl<$Res>
    implements _$CreateRunResponseModelCopyWith<$Res> {
  __$CreateRunResponseModelCopyWithImpl(this._self, this._then);

  final _CreateRunResponseModel _self;
  final $Res Function(_CreateRunResponseModel) _then;

/// Create a copy of CreateRunResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? runId = null,}) {
  return _then(_CreateRunResponseModel(
runId: null == runId ? _self.runId : runId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
