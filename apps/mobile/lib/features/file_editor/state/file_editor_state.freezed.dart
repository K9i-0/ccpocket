// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'file_editor_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FileEditorFailure {

 FileEditorFailureKind get kind; String get message;
/// Create a copy of FileEditorFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FileEditorFailureCopyWith<FileEditorFailure> get copyWith => _$FileEditorFailureCopyWithImpl<FileEditorFailure>(this as FileEditorFailure, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FileEditorFailure;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FileEditorFailure&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.message, _this.message) || other.message == _this.message));
}


@override
int get hashCode {
  final _this = this as FileEditorFailure;
  return Object.hash(runtimeType,_this.kind,_this.message);
}

@override
String toString() {
  final _this = this as FileEditorFailure;
  return 'FileEditorFailure(kind: ${_this.kind}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $FileEditorFailureCopyWith<$Res>  {
  factory $FileEditorFailureCopyWith(FileEditorFailure value, $Res Function(FileEditorFailure) _then) = _$FileEditorFailureCopyWithImpl;
@useResult
$Res call({
 FileEditorFailureKind kind, String message
});




}
/// @nodoc
class _$FileEditorFailureCopyWithImpl<$Res>
    implements $FileEditorFailureCopyWith<$Res> {
  _$FileEditorFailureCopyWithImpl(this._self, this._then);

  final FileEditorFailure _self;
  final $Res Function(FileEditorFailure) _then;

/// Create a copy of FileEditorFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? message = null,}) {
  return _then(FileEditorFailure(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as FileEditorFailureKind,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FileEditorFailure].
extension FileEditorFailurePatterns on FileEditorFailure {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FileEditorFailure value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FileEditorFailure() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FileEditorFailure value)  $default,){
final _that = this;
switch (_that) {
case _FileEditorFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FileEditorFailure value)?  $default,){
final _that = this;
switch (_that) {
case _FileEditorFailure() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( FileEditorFailureKind kind,  String message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FileEditorFailure() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( FileEditorFailureKind kind,  String message)  $default,) {final _that = this;
switch (_that) {
case _FileEditorFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( FileEditorFailureKind kind,  String message)?  $default,) {final _that = this;
switch (_that) {
case _FileEditorFailure() when $default != null:
return $default(_that.kind,_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _FileEditorFailure implements FileEditorFailure {
  const _FileEditorFailure({required this.kind, this.message = ''});
  

@override final  FileEditorFailureKind kind;
@override@JsonKey() final  String message;

/// Create a copy of FileEditorFailure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FileEditorFailureCopyWith<_FileEditorFailure> get copyWith => __$FileEditorFailureCopyWithImpl<_FileEditorFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FileEditorFailure&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,message);
}

@override
String toString() {
    return 'FileEditorFailure(kind: $kind, message: $message)';
}


}

/// @nodoc
abstract mixin class _$FileEditorFailureCopyWith<$Res> implements $FileEditorFailureCopyWith<$Res> {
  factory _$FileEditorFailureCopyWith(_FileEditorFailure value, $Res Function(_FileEditorFailure) _then) = __$FileEditorFailureCopyWithImpl;
@override @useResult
$Res call({
 FileEditorFailureKind kind, String message
});




}
/// @nodoc
class __$FileEditorFailureCopyWithImpl<$Res>
    implements _$FileEditorFailureCopyWith<$Res> {
  __$FileEditorFailureCopyWithImpl(this._self, this._then);

  final _FileEditorFailure _self;
  final $Res Function(_FileEditorFailure) _then;

/// Create a copy of FileEditorFailure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? message = null,}) {
  return _then(_FileEditorFailure(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as FileEditorFailureKind,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$FileEditorState {

 bool get loading; bool get saving;/// Text as last loaded or saved, with `\n` line ends when [crlf] is set.
 String? get baseText;/// Hash of the bytes on disk that [baseText] came from.
 String? get baseSha256;/// The file uses CRLF line ends; they are restored when saving.
 bool get crlf;/// Bumped on every load, so the screen replaces the typed text.
 int get loadCount;/// Bumped on every successful save.
 int get saveCount;/// A save was sent at least once. Its answer may have been lost, so the
/// file may have changed even when [saveCount] is still 0.
 bool get saveAttempted; FileEditorFailure? get loadFailure; FileEditorFailure? get saveFailure;/// Hash on disk when a save was refused because the file had changed.
 String? get conflictSha256;
/// Create a copy of FileEditorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FileEditorStateCopyWith<FileEditorState> get copyWith => _$FileEditorStateCopyWithImpl<FileEditorState>(this as FileEditorState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FileEditorState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FileEditorState&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.saving, _this.saving) || other.saving == _this.saving)&&(identical(other.baseText, _this.baseText) || other.baseText == _this.baseText)&&(identical(other.baseSha256, _this.baseSha256) || other.baseSha256 == _this.baseSha256)&&(identical(other.crlf, _this.crlf) || other.crlf == _this.crlf)&&(identical(other.loadCount, _this.loadCount) || other.loadCount == _this.loadCount)&&(identical(other.saveCount, _this.saveCount) || other.saveCount == _this.saveCount)&&(identical(other.saveAttempted, _this.saveAttempted) || other.saveAttempted == _this.saveAttempted)&&(identical(other.loadFailure, _this.loadFailure) || other.loadFailure == _this.loadFailure)&&(identical(other.saveFailure, _this.saveFailure) || other.saveFailure == _this.saveFailure)&&(identical(other.conflictSha256, _this.conflictSha256) || other.conflictSha256 == _this.conflictSha256));
}


@override
int get hashCode {
  final _this = this as FileEditorState;
  return Object.hash(runtimeType,_this.loading,_this.saving,_this.baseText,_this.baseSha256,_this.crlf,_this.loadCount,_this.saveCount,_this.saveAttempted,_this.loadFailure,_this.saveFailure,_this.conflictSha256);
}

@override
String toString() {
  final _this = this as FileEditorState;
  return 'FileEditorState(loading: ${_this.loading}, saving: ${_this.saving}, baseText: ${_this.baseText}, baseSha256: ${_this.baseSha256}, crlf: ${_this.crlf}, loadCount: ${_this.loadCount}, saveCount: ${_this.saveCount}, saveAttempted: ${_this.saveAttempted}, loadFailure: ${_this.loadFailure}, saveFailure: ${_this.saveFailure}, conflictSha256: ${_this.conflictSha256})';
}


}

/// @nodoc
abstract mixin class $FileEditorStateCopyWith<$Res>  {
  factory $FileEditorStateCopyWith(FileEditorState value, $Res Function(FileEditorState) _then) = _$FileEditorStateCopyWithImpl;
@useResult
$Res call({
 bool loading, bool saving, String? baseText, String? baseSha256, bool crlf, int loadCount, int saveCount, bool saveAttempted, FileEditorFailure? loadFailure, FileEditorFailure? saveFailure, String? conflictSha256
});


$FileEditorFailureCopyWith<$Res>? get loadFailure;$FileEditorFailureCopyWith<$Res>? get saveFailure;

}
/// @nodoc
class _$FileEditorStateCopyWithImpl<$Res>
    implements $FileEditorStateCopyWith<$Res> {
  _$FileEditorStateCopyWithImpl(this._self, this._then);

  final FileEditorState _self;
  final $Res Function(FileEditorState) _then;

/// Create a copy of FileEditorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loading = null,Object? saving = null,Object? baseText = freezed,Object? baseSha256 = freezed,Object? crlf = null,Object? loadCount = null,Object? saveCount = null,Object? saveAttempted = null,Object? loadFailure = freezed,Object? saveFailure = freezed,Object? conflictSha256 = freezed,}) {
  return _then(FileEditorState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,baseText: freezed == baseText ? _self.baseText : baseText // ignore: cast_nullable_to_non_nullable
as String?,baseSha256: freezed == baseSha256 ? _self.baseSha256 : baseSha256 // ignore: cast_nullable_to_non_nullable
as String?,crlf: null == crlf ? _self.crlf : crlf // ignore: cast_nullable_to_non_nullable
as bool,loadCount: null == loadCount ? _self.loadCount : loadCount // ignore: cast_nullable_to_non_nullable
as int,saveCount: null == saveCount ? _self.saveCount : saveCount // ignore: cast_nullable_to_non_nullable
as int,saveAttempted: null == saveAttempted ? _self.saveAttempted : saveAttempted // ignore: cast_nullable_to_non_nullable
as bool,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as FileEditorFailure?,saveFailure: freezed == saveFailure ? _self.saveFailure : saveFailure // ignore: cast_nullable_to_non_nullable
as FileEditorFailure?,conflictSha256: freezed == conflictSha256 ? _self.conflictSha256 : conflictSha256 // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of FileEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FileEditorFailureCopyWith<$Res>? get loadFailure {
    if (_self.loadFailure == null) {
    return null;
  }

  return $FileEditorFailureCopyWith<$Res>(_self.loadFailure!, (value) {
    return _then(_self.copyWith(loadFailure: value));
  });
}/// Create a copy of FileEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FileEditorFailureCopyWith<$Res>? get saveFailure {
    if (_self.saveFailure == null) {
    return null;
  }

  return $FileEditorFailureCopyWith<$Res>(_self.saveFailure!, (value) {
    return _then(_self.copyWith(saveFailure: value));
  });
}
}


/// Adds pattern-matching-related methods to [FileEditorState].
extension FileEditorStatePatterns on FileEditorState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FileEditorState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FileEditorState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FileEditorState value)  $default,){
final _that = this;
switch (_that) {
case _FileEditorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FileEditorState value)?  $default,){
final _that = this;
switch (_that) {
case _FileEditorState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loading,  bool saving,  String? baseText,  String? baseSha256,  bool crlf,  int loadCount,  int saveCount,  bool saveAttempted,  FileEditorFailure? loadFailure,  FileEditorFailure? saveFailure,  String? conflictSha256)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FileEditorState() when $default != null:
return $default(_that.loading,_that.saving,_that.baseText,_that.baseSha256,_that.crlf,_that.loadCount,_that.saveCount,_that.saveAttempted,_that.loadFailure,_that.saveFailure,_that.conflictSha256);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loading,  bool saving,  String? baseText,  String? baseSha256,  bool crlf,  int loadCount,  int saveCount,  bool saveAttempted,  FileEditorFailure? loadFailure,  FileEditorFailure? saveFailure,  String? conflictSha256)  $default,) {final _that = this;
switch (_that) {
case _FileEditorState():
return $default(_that.loading,_that.saving,_that.baseText,_that.baseSha256,_that.crlf,_that.loadCount,_that.saveCount,_that.saveAttempted,_that.loadFailure,_that.saveFailure,_that.conflictSha256);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loading,  bool saving,  String? baseText,  String? baseSha256,  bool crlf,  int loadCount,  int saveCount,  bool saveAttempted,  FileEditorFailure? loadFailure,  FileEditorFailure? saveFailure,  String? conflictSha256)?  $default,) {final _that = this;
switch (_that) {
case _FileEditorState() when $default != null:
return $default(_that.loading,_that.saving,_that.baseText,_that.baseSha256,_that.crlf,_that.loadCount,_that.saveCount,_that.saveAttempted,_that.loadFailure,_that.saveFailure,_that.conflictSha256);case _:
  return null;

}
}

}

/// @nodoc


class _FileEditorState extends FileEditorState {
  const _FileEditorState({this.loading = true, this.saving = false, this.baseText, this.baseSha256, this.crlf = false, this.loadCount = 0, this.saveCount = 0, this.saveAttempted = false, this.loadFailure, this.saveFailure, this.conflictSha256}): super._();
  

@override@JsonKey() final  bool loading;
@override@JsonKey() final  bool saving;
/// Text as last loaded or saved, with `\n` line ends when [crlf] is set.
@override final  String? baseText;
/// Hash of the bytes on disk that [baseText] came from.
@override final  String? baseSha256;
/// The file uses CRLF line ends; they are restored when saving.
@override@JsonKey() final  bool crlf;
/// Bumped on every load, so the screen replaces the typed text.
@override@JsonKey() final  int loadCount;
/// Bumped on every successful save.
@override@JsonKey() final  int saveCount;
/// A save was sent at least once. Its answer may have been lost, so the
/// file may have changed even when [saveCount] is still 0.
@override@JsonKey() final  bool saveAttempted;
@override final  FileEditorFailure? loadFailure;
@override final  FileEditorFailure? saveFailure;
/// Hash on disk when a save was refused because the file had changed.
@override final  String? conflictSha256;

/// Create a copy of FileEditorState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FileEditorStateCopyWith<_FileEditorState> get copyWith => __$FileEditorStateCopyWithImpl<_FileEditorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FileEditorState&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.saving, saving) || other.saving == saving)&&(identical(other.baseText, baseText) || other.baseText == baseText)&&(identical(other.baseSha256, baseSha256) || other.baseSha256 == baseSha256)&&(identical(other.crlf, crlf) || other.crlf == crlf)&&(identical(other.loadCount, loadCount) || other.loadCount == loadCount)&&(identical(other.saveCount, saveCount) || other.saveCount == saveCount)&&(identical(other.saveAttempted, saveAttempted) || other.saveAttempted == saveAttempted)&&(identical(other.loadFailure, loadFailure) || other.loadFailure == loadFailure)&&(identical(other.saveFailure, saveFailure) || other.saveFailure == saveFailure)&&(identical(other.conflictSha256, conflictSha256) || other.conflictSha256 == conflictSha256));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loading,saving,baseText,baseSha256,crlf,loadCount,saveCount,saveAttempted,loadFailure,saveFailure,conflictSha256);
}

@override
String toString() {
    return 'FileEditorState(loading: $loading, saving: $saving, baseText: $baseText, baseSha256: $baseSha256, crlf: $crlf, loadCount: $loadCount, saveCount: $saveCount, saveAttempted: $saveAttempted, loadFailure: $loadFailure, saveFailure: $saveFailure, conflictSha256: $conflictSha256)';
}


}

/// @nodoc
abstract mixin class _$FileEditorStateCopyWith<$Res> implements $FileEditorStateCopyWith<$Res> {
  factory _$FileEditorStateCopyWith(_FileEditorState value, $Res Function(_FileEditorState) _then) = __$FileEditorStateCopyWithImpl;
@override @useResult
$Res call({
 bool loading, bool saving, String? baseText, String? baseSha256, bool crlf, int loadCount, int saveCount, bool saveAttempted, FileEditorFailure? loadFailure, FileEditorFailure? saveFailure, String? conflictSha256
});


@override $FileEditorFailureCopyWith<$Res>? get loadFailure;@override $FileEditorFailureCopyWith<$Res>? get saveFailure;

}
/// @nodoc
class __$FileEditorStateCopyWithImpl<$Res>
    implements _$FileEditorStateCopyWith<$Res> {
  __$FileEditorStateCopyWithImpl(this._self, this._then);

  final _FileEditorState _self;
  final $Res Function(_FileEditorState) _then;

/// Create a copy of FileEditorState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loading = null,Object? saving = null,Object? baseText = freezed,Object? baseSha256 = freezed,Object? crlf = null,Object? loadCount = null,Object? saveCount = null,Object? saveAttempted = null,Object? loadFailure = freezed,Object? saveFailure = freezed,Object? conflictSha256 = freezed,}) {
  return _then(_FileEditorState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,baseText: freezed == baseText ? _self.baseText : baseText // ignore: cast_nullable_to_non_nullable
as String?,baseSha256: freezed == baseSha256 ? _self.baseSha256 : baseSha256 // ignore: cast_nullable_to_non_nullable
as String?,crlf: null == crlf ? _self.crlf : crlf // ignore: cast_nullable_to_non_nullable
as bool,loadCount: null == loadCount ? _self.loadCount : loadCount // ignore: cast_nullable_to_non_nullable
as int,saveCount: null == saveCount ? _self.saveCount : saveCount // ignore: cast_nullable_to_non_nullable
as int,saveAttempted: null == saveAttempted ? _self.saveAttempted : saveAttempted // ignore: cast_nullable_to_non_nullable
as bool,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as FileEditorFailure?,saveFailure: freezed == saveFailure ? _self.saveFailure : saveFailure // ignore: cast_nullable_to_non_nullable
as FileEditorFailure?,conflictSha256: freezed == conflictSha256 ? _self.conflictSha256 : conflictSha256 // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of FileEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FileEditorFailureCopyWith<$Res>? get loadFailure {
    if (_self.loadFailure == null) {
    return null;
  }

  return $FileEditorFailureCopyWith<$Res>(_self.loadFailure!, (value) {
    return _then(_self.copyWith(loadFailure: value));
  });
}/// Create a copy of FileEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FileEditorFailureCopyWith<$Res>? get saveFailure {
    if (_self.saveFailure == null) {
    return null;
  }

  return $FileEditorFailureCopyWith<$Res>(_self.saveFailure!, (value) {
    return _then(_self.copyWith(saveFailure: value));
  });
}
}

// dart format on
