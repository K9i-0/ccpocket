// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_settings_files_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AiSettingsFilesState {

 bool get loading; List<AiSettingsRoot> get roots; AiSettingsFilesFailure? get failure; String get failureMessage;
/// Create a copy of AiSettingsFilesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiSettingsFilesStateCopyWith<AiSettingsFilesState> get copyWith => _$AiSettingsFilesStateCopyWithImpl<AiSettingsFilesState>(this as AiSettingsFilesState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AiSettingsFilesState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiSettingsFilesState&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&const DeepCollectionEquality().equals(other.roots, _this.roots)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.failureMessage, _this.failureMessage) || other.failureMessage == _this.failureMessage));
}


@override
int get hashCode {
  final _this = this as AiSettingsFilesState;
  return Object.hash(runtimeType,_this.loading,const DeepCollectionEquality().hash(_this.roots),_this.failure,_this.failureMessage);
}

@override
String toString() {
  final _this = this as AiSettingsFilesState;
  return 'AiSettingsFilesState(loading: ${_this.loading}, roots: ${_this.roots}, failure: ${_this.failure}, failureMessage: ${_this.failureMessage})';
}


}

/// @nodoc
abstract mixin class $AiSettingsFilesStateCopyWith<$Res>  {
  factory $AiSettingsFilesStateCopyWith(AiSettingsFilesState value, $Res Function(AiSettingsFilesState) _then) = _$AiSettingsFilesStateCopyWithImpl;
@useResult
$Res call({
 bool loading, List<AiSettingsRoot> roots, AiSettingsFilesFailure? failure, String failureMessage
});




}
/// @nodoc
class _$AiSettingsFilesStateCopyWithImpl<$Res>
    implements $AiSettingsFilesStateCopyWith<$Res> {
  _$AiSettingsFilesStateCopyWithImpl(this._self, this._then);

  final AiSettingsFilesState _self;
  final $Res Function(AiSettingsFilesState) _then;

/// Create a copy of AiSettingsFilesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loading = null,Object? roots = null,Object? failure = freezed,Object? failureMessage = null,}) {
  return _then(AiSettingsFilesState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,roots: null == roots ? _self.roots : roots // ignore: cast_nullable_to_non_nullable
as List<AiSettingsRoot>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AiSettingsFilesFailure?,failureMessage: null == failureMessage ? _self.failureMessage : failureMessage // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AiSettingsFilesState].
extension AiSettingsFilesStatePatterns on AiSettingsFilesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiSettingsFilesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiSettingsFilesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiSettingsFilesState value)  $default,){
final _that = this;
switch (_that) {
case _AiSettingsFilesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiSettingsFilesState value)?  $default,){
final _that = this;
switch (_that) {
case _AiSettingsFilesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loading,  List<AiSettingsRoot> roots,  AiSettingsFilesFailure? failure,  String failureMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiSettingsFilesState() when $default != null:
return $default(_that.loading,_that.roots,_that.failure,_that.failureMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loading,  List<AiSettingsRoot> roots,  AiSettingsFilesFailure? failure,  String failureMessage)  $default,) {final _that = this;
switch (_that) {
case _AiSettingsFilesState():
return $default(_that.loading,_that.roots,_that.failure,_that.failureMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loading,  List<AiSettingsRoot> roots,  AiSettingsFilesFailure? failure,  String failureMessage)?  $default,) {final _that = this;
switch (_that) {
case _AiSettingsFilesState() when $default != null:
return $default(_that.loading,_that.roots,_that.failure,_that.failureMessage);case _:
  return null;

}
}

}

/// @nodoc


class _AiSettingsFilesState implements AiSettingsFilesState {
  const _AiSettingsFilesState({this.loading = true,  List<AiSettingsRoot> roots = const [], this.failure, this.failureMessage = ''}): _roots = roots;
  

@override@JsonKey() final  bool loading;
 final  List<AiSettingsRoot> _roots;
@override@JsonKey() List<AiSettingsRoot> get roots {
  if (_roots is EqualUnmodifiableListView) return _roots;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_roots);
}

@override final  AiSettingsFilesFailure? failure;
@override@JsonKey() final  String failureMessage;

/// Create a copy of AiSettingsFilesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiSettingsFilesStateCopyWith<_AiSettingsFilesState> get copyWith => __$AiSettingsFilesStateCopyWithImpl<_AiSettingsFilesState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiSettingsFilesState&&(identical(other.loading, loading) || other.loading == loading)&&const DeepCollectionEquality().equals(other.roots, _roots)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.failureMessage, failureMessage) || other.failureMessage == failureMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loading,const DeepCollectionEquality().hash(_roots),failure,failureMessage);
}

@override
String toString() {
    return 'AiSettingsFilesState(loading: $loading, roots: $roots, failure: $failure, failureMessage: $failureMessage)';
}


}

/// @nodoc
abstract mixin class _$AiSettingsFilesStateCopyWith<$Res> implements $AiSettingsFilesStateCopyWith<$Res> {
  factory _$AiSettingsFilesStateCopyWith(_AiSettingsFilesState value, $Res Function(_AiSettingsFilesState) _then) = __$AiSettingsFilesStateCopyWithImpl;
@override @useResult
$Res call({
 bool loading, List<AiSettingsRoot> roots, AiSettingsFilesFailure? failure, String failureMessage
});




}
/// @nodoc
class __$AiSettingsFilesStateCopyWithImpl<$Res>
    implements _$AiSettingsFilesStateCopyWith<$Res> {
  __$AiSettingsFilesStateCopyWithImpl(this._self, this._then);

  final _AiSettingsFilesState _self;
  final $Res Function(_AiSettingsFilesState) _then;

/// Create a copy of AiSettingsFilesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loading = null,Object? roots = null,Object? failure = freezed,Object? failureMessage = null,}) {
  return _then(_AiSettingsFilesState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,roots: null == roots ? _self._roots : roots // ignore: cast_nullable_to_non_nullable
as List<AiSettingsRoot>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AiSettingsFilesFailure?,failureMessage: null == failureMessage ? _self.failureMessage : failureMessage // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
