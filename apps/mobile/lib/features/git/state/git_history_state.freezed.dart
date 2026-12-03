// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'git_history_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GitHistoryFailure {

 GitHistoryFailureKind get kind; String get message;
/// Create a copy of GitHistoryFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GitHistoryFailureCopyWith<GitHistoryFailure> get copyWith => _$GitHistoryFailureCopyWithImpl<GitHistoryFailure>(this as GitHistoryFailure, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GitHistoryFailure;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GitHistoryFailure&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.message, _this.message) || other.message == _this.message));
}


@override
int get hashCode {
  final _this = this as GitHistoryFailure;
  return Object.hash(runtimeType,_this.kind,_this.message);
}

@override
String toString() {
  final _this = this as GitHistoryFailure;
  return 'GitHistoryFailure(kind: ${_this.kind}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $GitHistoryFailureCopyWith<$Res>  {
  factory $GitHistoryFailureCopyWith(GitHistoryFailure value, $Res Function(GitHistoryFailure) _then) = _$GitHistoryFailureCopyWithImpl;
@useResult
$Res call({
 GitHistoryFailureKind kind, String message
});




}
/// @nodoc
class _$GitHistoryFailureCopyWithImpl<$Res>
    implements $GitHistoryFailureCopyWith<$Res> {
  _$GitHistoryFailureCopyWithImpl(this._self, this._then);

  final GitHistoryFailure _self;
  final $Res Function(GitHistoryFailure) _then;

/// Create a copy of GitHistoryFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? message = null,}) {
  return _then(GitHistoryFailure(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as GitHistoryFailureKind,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GitHistoryFailure].
extension GitHistoryFailurePatterns on GitHistoryFailure {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GitHistoryFailure value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GitHistoryFailure() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GitHistoryFailure value)  $default,){
final _that = this;
switch (_that) {
case _GitHistoryFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GitHistoryFailure value)?  $default,){
final _that = this;
switch (_that) {
case _GitHistoryFailure() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GitHistoryFailureKind kind,  String message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GitHistoryFailure() when $default != null:
return $default(_that.kind,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GitHistoryFailureKind kind,  String message)  $default,) {final _that = this;
switch (_that) {
case _GitHistoryFailure():
return $default(_that.kind,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GitHistoryFailureKind kind,  String message)?  $default,) {final _that = this;
switch (_that) {
case _GitHistoryFailure() when $default != null:
return $default(_that.kind,_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _GitHistoryFailure implements GitHistoryFailure {
  const _GitHistoryFailure({required this.kind, this.message = ''});
  

@override final  GitHistoryFailureKind kind;
@override@JsonKey() final  String message;

/// Create a copy of GitHistoryFailure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GitHistoryFailureCopyWith<_GitHistoryFailure> get copyWith => __$GitHistoryFailureCopyWithImpl<_GitHistoryFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GitHistoryFailure&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,message);
}

@override
String toString() {
    return 'GitHistoryFailure(kind: $kind, message: $message)';
}


}

/// @nodoc
abstract mixin class _$GitHistoryFailureCopyWith<$Res> implements $GitHistoryFailureCopyWith<$Res> {
  factory _$GitHistoryFailureCopyWith(_GitHistoryFailure value, $Res Function(_GitHistoryFailure) _then) = __$GitHistoryFailureCopyWithImpl;
@override @useResult
$Res call({
 GitHistoryFailureKind kind, String message
});




}
/// @nodoc
class __$GitHistoryFailureCopyWithImpl<$Res>
    implements _$GitHistoryFailureCopyWith<$Res> {
  __$GitHistoryFailureCopyWithImpl(this._self, this._then);

  final _GitHistoryFailure _self;
  final $Res Function(_GitHistoryFailure) _then;

/// Create a copy of GitHistoryFailure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? message = null,}) {
  return _then(_GitHistoryFailure(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as GitHistoryFailureKind,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$GitHistoryState {

/// The first page is being (re)loaded.
 bool get loading;/// An older page is being appended.
 bool get loadingMore;/// A successful first page has been applied at least once.
 bool get loaded; List<GitLogCommit> get commits; bool get hasMore;/// Failure of the latest request. The loaded commits stay visible.
 GitHistoryFailure? get failure;
/// Create a copy of GitHistoryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GitHistoryStateCopyWith<GitHistoryState> get copyWith => _$GitHistoryStateCopyWithImpl<GitHistoryState>(this as GitHistoryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GitHistoryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GitHistoryState&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.loadingMore, _this.loadingMore) || other.loadingMore == _this.loadingMore)&&(identical(other.loaded, _this.loaded) || other.loaded == _this.loaded)&&const DeepCollectionEquality().equals(other.commits, _this.commits)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as GitHistoryState;
  return Object.hash(runtimeType,_this.loading,_this.loadingMore,_this.loaded,const DeepCollectionEquality().hash(_this.commits),_this.hasMore,_this.failure);
}

@override
String toString() {
  final _this = this as GitHistoryState;
  return 'GitHistoryState(loading: ${_this.loading}, loadingMore: ${_this.loadingMore}, loaded: ${_this.loaded}, commits: ${_this.commits}, hasMore: ${_this.hasMore}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $GitHistoryStateCopyWith<$Res>  {
  factory $GitHistoryStateCopyWith(GitHistoryState value, $Res Function(GitHistoryState) _then) = _$GitHistoryStateCopyWithImpl;
@useResult
$Res call({
 bool loading, bool loadingMore, bool loaded, List<GitLogCommit> commits, bool hasMore, GitHistoryFailure? failure
});


$GitHistoryFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$GitHistoryStateCopyWithImpl<$Res>
    implements $GitHistoryStateCopyWith<$Res> {
  _$GitHistoryStateCopyWithImpl(this._self, this._then);

  final GitHistoryState _self;
  final $Res Function(GitHistoryState) _then;

/// Create a copy of GitHistoryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loading = null,Object? loadingMore = null,Object? loaded = null,Object? commits = null,Object? hasMore = null,Object? failure = freezed,}) {
  return _then(GitHistoryState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,commits: null == commits ? _self.commits : commits // ignore: cast_nullable_to_non_nullable
as List<GitLogCommit>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as GitHistoryFailure?,
  ));
}
/// Create a copy of GitHistoryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GitHistoryFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $GitHistoryFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}


/// Adds pattern-matching-related methods to [GitHistoryState].
extension GitHistoryStatePatterns on GitHistoryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GitHistoryState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GitHistoryState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GitHistoryState value)  $default,){
final _that = this;
switch (_that) {
case _GitHistoryState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GitHistoryState value)?  $default,){
final _that = this;
switch (_that) {
case _GitHistoryState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loading,  bool loadingMore,  bool loaded,  List<GitLogCommit> commits,  bool hasMore,  GitHistoryFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GitHistoryState() when $default != null:
return $default(_that.loading,_that.loadingMore,_that.loaded,_that.commits,_that.hasMore,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loading,  bool loadingMore,  bool loaded,  List<GitLogCommit> commits,  bool hasMore,  GitHistoryFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _GitHistoryState():
return $default(_that.loading,_that.loadingMore,_that.loaded,_that.commits,_that.hasMore,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loading,  bool loadingMore,  bool loaded,  List<GitLogCommit> commits,  bool hasMore,  GitHistoryFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _GitHistoryState() when $default != null:
return $default(_that.loading,_that.loadingMore,_that.loaded,_that.commits,_that.hasMore,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _GitHistoryState implements GitHistoryState {
  const _GitHistoryState({this.loading = false, this.loadingMore = false, this.loaded = false,  List<GitLogCommit> commits = const [], this.hasMore = false, this.failure}): _commits = commits;
  

/// The first page is being (re)loaded.
@override@JsonKey() final  bool loading;
/// An older page is being appended.
@override@JsonKey() final  bool loadingMore;
/// A successful first page has been applied at least once.
@override@JsonKey() final  bool loaded;
 final  List<GitLogCommit> _commits;
@override@JsonKey() List<GitLogCommit> get commits {
  if (_commits is EqualUnmodifiableListView) return _commits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_commits);
}

@override@JsonKey() final  bool hasMore;
/// Failure of the latest request. The loaded commits stay visible.
@override final  GitHistoryFailure? failure;

/// Create a copy of GitHistoryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GitHistoryStateCopyWith<_GitHistoryState> get copyWith => __$GitHistoryStateCopyWithImpl<_GitHistoryState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GitHistoryState&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.loaded, loaded) || other.loaded == loaded)&&const DeepCollectionEquality().equals(other.commits, _commits)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loading,loadingMore,loaded,const DeepCollectionEquality().hash(_commits),hasMore,failure);
}

@override
String toString() {
    return 'GitHistoryState(loading: $loading, loadingMore: $loadingMore, loaded: $loaded, commits: $commits, hasMore: $hasMore, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$GitHistoryStateCopyWith<$Res> implements $GitHistoryStateCopyWith<$Res> {
  factory _$GitHistoryStateCopyWith(_GitHistoryState value, $Res Function(_GitHistoryState) _then) = __$GitHistoryStateCopyWithImpl;
@override @useResult
$Res call({
 bool loading, bool loadingMore, bool loaded, List<GitLogCommit> commits, bool hasMore, GitHistoryFailure? failure
});


@override $GitHistoryFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$GitHistoryStateCopyWithImpl<$Res>
    implements _$GitHistoryStateCopyWith<$Res> {
  __$GitHistoryStateCopyWithImpl(this._self, this._then);

  final _GitHistoryState _self;
  final $Res Function(_GitHistoryState) _then;

/// Create a copy of GitHistoryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loading = null,Object? loadingMore = null,Object? loaded = null,Object? commits = null,Object? hasMore = null,Object? failure = freezed,}) {
  return _then(_GitHistoryState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,commits: null == commits ? _self._commits : commits // ignore: cast_nullable_to_non_nullable
as List<GitLogCommit>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as GitHistoryFailure?,
  ));
}

/// Create a copy of GitHistoryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GitHistoryFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $GitHistoryFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

/// @nodoc
mixin _$GitCommitDiffState {

 bool get loading;/// Unified diff; null until loaded.
 String? get diff; GitHistoryFailure? get failure;
/// Create a copy of GitCommitDiffState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GitCommitDiffStateCopyWith<GitCommitDiffState> get copyWith => _$GitCommitDiffStateCopyWithImpl<GitCommitDiffState>(this as GitCommitDiffState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GitCommitDiffState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GitCommitDiffState&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.diff, _this.diff) || other.diff == _this.diff)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as GitCommitDiffState;
  return Object.hash(runtimeType,_this.loading,_this.diff,_this.failure);
}

@override
String toString() {
  final _this = this as GitCommitDiffState;
  return 'GitCommitDiffState(loading: ${_this.loading}, diff: ${_this.diff}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $GitCommitDiffStateCopyWith<$Res>  {
  factory $GitCommitDiffStateCopyWith(GitCommitDiffState value, $Res Function(GitCommitDiffState) _then) = _$GitCommitDiffStateCopyWithImpl;
@useResult
$Res call({
 bool loading, String? diff, GitHistoryFailure? failure
});


$GitHistoryFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$GitCommitDiffStateCopyWithImpl<$Res>
    implements $GitCommitDiffStateCopyWith<$Res> {
  _$GitCommitDiffStateCopyWithImpl(this._self, this._then);

  final GitCommitDiffState _self;
  final $Res Function(GitCommitDiffState) _then;

/// Create a copy of GitCommitDiffState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loading = null,Object? diff = freezed,Object? failure = freezed,}) {
  return _then(GitCommitDiffState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,diff: freezed == diff ? _self.diff : diff // ignore: cast_nullable_to_non_nullable
as String?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as GitHistoryFailure?,
  ));
}
/// Create a copy of GitCommitDiffState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GitHistoryFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $GitHistoryFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}


/// Adds pattern-matching-related methods to [GitCommitDiffState].
extension GitCommitDiffStatePatterns on GitCommitDiffState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GitCommitDiffState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GitCommitDiffState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GitCommitDiffState value)  $default,){
final _that = this;
switch (_that) {
case _GitCommitDiffState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GitCommitDiffState value)?  $default,){
final _that = this;
switch (_that) {
case _GitCommitDiffState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loading,  String? diff,  GitHistoryFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GitCommitDiffState() when $default != null:
return $default(_that.loading,_that.diff,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loading,  String? diff,  GitHistoryFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _GitCommitDiffState():
return $default(_that.loading,_that.diff,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loading,  String? diff,  GitHistoryFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _GitCommitDiffState() when $default != null:
return $default(_that.loading,_that.diff,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _GitCommitDiffState implements GitCommitDiffState {
  const _GitCommitDiffState({this.loading = true, this.diff, this.failure});
  

@override@JsonKey() final  bool loading;
/// Unified diff; null until loaded.
@override final  String? diff;
@override final  GitHistoryFailure? failure;

/// Create a copy of GitCommitDiffState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GitCommitDiffStateCopyWith<_GitCommitDiffState> get copyWith => __$GitCommitDiffStateCopyWithImpl<_GitCommitDiffState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GitCommitDiffState&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.diff, diff) || other.diff == diff)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loading,diff,failure);
}

@override
String toString() {
    return 'GitCommitDiffState(loading: $loading, diff: $diff, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$GitCommitDiffStateCopyWith<$Res> implements $GitCommitDiffStateCopyWith<$Res> {
  factory _$GitCommitDiffStateCopyWith(_GitCommitDiffState value, $Res Function(_GitCommitDiffState) _then) = __$GitCommitDiffStateCopyWithImpl;
@override @useResult
$Res call({
 bool loading, String? diff, GitHistoryFailure? failure
});


@override $GitHistoryFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$GitCommitDiffStateCopyWithImpl<$Res>
    implements _$GitCommitDiffStateCopyWith<$Res> {
  __$GitCommitDiffStateCopyWithImpl(this._self, this._then);

  final _GitCommitDiffState _self;
  final $Res Function(_GitCommitDiffState) _then;

/// Create a copy of GitCommitDiffState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loading = null,Object? diff = freezed,Object? failure = freezed,}) {
  return _then(_GitCommitDiffState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,diff: freezed == diff ? _self.diff : diff // ignore: cast_nullable_to_non_nullable
as String?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as GitHistoryFailure?,
  ));
}

/// Create a copy of GitCommitDiffState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GitHistoryFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $GitHistoryFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

// dart format on
