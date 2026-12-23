// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tool_execution_controllers.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ToolRunState<TOutput extends ToolOutput> {

 bool get isRunning; TOutput? get output; ToolValidationCode? get errorCode;
/// Create a copy of ToolRunState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ToolRunStateCopyWith<TOutput, ToolRunState<TOutput>> get copyWith => _$ToolRunStateCopyWithImpl<TOutput, ToolRunState<TOutput>>(this as ToolRunState<TOutput>, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ToolRunState<TOutput>&&(identical(other.isRunning, isRunning) || other.isRunning == isRunning)&&const DeepCollectionEquality().equals(other.output, output)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode));
}


@override
int get hashCode => Object.hash(runtimeType,isRunning,const DeepCollectionEquality().hash(output),errorCode);

@override
String toString() {
  return 'ToolRunState<$TOutput>(isRunning: $isRunning, output: $output, errorCode: $errorCode)';
}


}

/// @nodoc
abstract mixin class $ToolRunStateCopyWith<TOutput extends ToolOutput,$Res>  {
  factory $ToolRunStateCopyWith(ToolRunState<TOutput> value, $Res Function(ToolRunState<TOutput>) _then) = _$ToolRunStateCopyWithImpl;
@useResult
$Res call({
 bool isRunning, TOutput? output, ToolValidationCode? errorCode
});




}
/// @nodoc
class _$ToolRunStateCopyWithImpl<TOutput extends ToolOutput,$Res>
    implements $ToolRunStateCopyWith<TOutput, $Res> {
  _$ToolRunStateCopyWithImpl(this._self, this._then);

  final ToolRunState<TOutput> _self;
  final $Res Function(ToolRunState<TOutput>) _then;

/// Create a copy of ToolRunState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isRunning = null,Object? output = freezed,Object? errorCode = freezed,}) {
  return _then(ToolRunState(
isRunning: null == isRunning ? _self.isRunning : isRunning // ignore: cast_nullable_to_non_nullable
as bool,output: freezed == output ? _self.output : output // ignore: cast_nullable_to_non_nullable
as TOutput?,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as ToolValidationCode?,
  ));
}

}


/// Adds pattern-matching-related methods to [ToolRunState].
extension ToolRunStatePatterns<TOutput extends ToolOutput> on ToolRunState<TOutput> {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ToolRunState<TOutput> value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ToolRunState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ToolRunState<TOutput> value)  $default,){
final _that = this;
switch (_that) {
case _ToolRunState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ToolRunState<TOutput> value)?  $default,){
final _that = this;
switch (_that) {
case _ToolRunState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isRunning,  TOutput? output,  ToolValidationCode? errorCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ToolRunState() when $default != null:
return $default(_that.isRunning,_that.output,_that.errorCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isRunning,  TOutput? output,  ToolValidationCode? errorCode)  $default,) {final _that = this;
switch (_that) {
case _ToolRunState():
return $default(_that.isRunning,_that.output,_that.errorCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isRunning,  TOutput? output,  ToolValidationCode? errorCode)?  $default,) {final _that = this;
switch (_that) {
case _ToolRunState() when $default != null:
return $default(_that.isRunning,_that.output,_that.errorCode);case _:
  return null;

}
}

}

/// @nodoc


class _ToolRunState<TOutput extends ToolOutput> implements ToolRunState<TOutput> {
  const _ToolRunState({this.isRunning = false, this.output, this.errorCode});
  

@override@JsonKey() final  bool isRunning;
@override final  TOutput? output;
@override final  ToolValidationCode? errorCode;

/// Create a copy of ToolRunState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ToolRunStateCopyWith<TOutput, _ToolRunState<TOutput>> get copyWith => __$ToolRunStateCopyWithImpl<TOutput, _ToolRunState<TOutput>>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ToolRunState<TOutput>&&(identical(other.isRunning, isRunning) || other.isRunning == isRunning)&&const DeepCollectionEquality().equals(other.output, output)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode));
}


@override
int get hashCode => Object.hash(runtimeType,isRunning,const DeepCollectionEquality().hash(output),errorCode);

@override
String toString() {
  return 'ToolRunState<$TOutput>(isRunning: $isRunning, output: $output, errorCode: $errorCode)';
}


}

/// @nodoc
abstract mixin class _$ToolRunStateCopyWith<TOutput extends ToolOutput,$Res> implements $ToolRunStateCopyWith<TOutput, $Res> {
  factory _$ToolRunStateCopyWith(_ToolRunState<TOutput> value, $Res Function(_ToolRunState<TOutput>) _then) = __$ToolRunStateCopyWithImpl;
@override @useResult
$Res call({
 bool isRunning, TOutput? output, ToolValidationCode? errorCode
});




}
/// @nodoc
class __$ToolRunStateCopyWithImpl<TOutput extends ToolOutput,$Res>
    implements _$ToolRunStateCopyWith<TOutput, $Res> {
  __$ToolRunStateCopyWithImpl(this._self, this._then);

  final _ToolRunState<TOutput> _self;
  final $Res Function(_ToolRunState<TOutput>) _then;

/// Create a copy of ToolRunState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isRunning = null,Object? output = freezed,Object? errorCode = freezed,}) {
  return _then(_ToolRunState<TOutput>(
isRunning: null == isRunning ? _self.isRunning : isRunning // ignore: cast_nullable_to_non_nullable
as bool,output: freezed == output ? _self.output : output // ignore: cast_nullable_to_non_nullable
as TOutput?,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as ToolValidationCode?,
  ));
}


}

/// @nodoc
mixin _$ImageBatchState {

 bool get isRunning; bool get isCancelled; int get completedCount; int get totalCount; List<ImageBatchItemResult> get results;
/// Create a copy of ImageBatchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageBatchStateCopyWith<ImageBatchState> get copyWith => _$ImageBatchStateCopyWithImpl<ImageBatchState>(this as ImageBatchState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageBatchState&&(identical(other.isRunning, isRunning) || other.isRunning == isRunning)&&(identical(other.isCancelled, isCancelled) || other.isCancelled == isCancelled)&&(identical(other.completedCount, completedCount) || other.completedCount == completedCount)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&const DeepCollectionEquality().equals(other.results, results));
}


@override
int get hashCode => Object.hash(runtimeType,isRunning,isCancelled,completedCount,totalCount,const DeepCollectionEquality().hash(results));

@override
String toString() {
  return 'ImageBatchState(isRunning: $isRunning, isCancelled: $isCancelled, completedCount: $completedCount, totalCount: $totalCount, results: $results)';
}


}

/// @nodoc
abstract mixin class $ImageBatchStateCopyWith<$Res>  {
  factory $ImageBatchStateCopyWith(ImageBatchState value, $Res Function(ImageBatchState) _then) = _$ImageBatchStateCopyWithImpl;
@useResult
$Res call({
 bool isRunning, bool isCancelled, int completedCount, int totalCount, List<ImageBatchItemResult> results
});




}
/// @nodoc
class _$ImageBatchStateCopyWithImpl<$Res>
    implements $ImageBatchStateCopyWith<$Res> {
  _$ImageBatchStateCopyWithImpl(this._self, this._then);

  final ImageBatchState _self;
  final $Res Function(ImageBatchState) _then;

/// Create a copy of ImageBatchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isRunning = null,Object? isCancelled = null,Object? completedCount = null,Object? totalCount = null,Object? results = null,}) {
  return _then(ImageBatchState(
isRunning: null == isRunning ? _self.isRunning : isRunning // ignore: cast_nullable_to_non_nullable
as bool,isCancelled: null == isCancelled ? _self.isCancelled : isCancelled // ignore: cast_nullable_to_non_nullable
as bool,completedCount: null == completedCount ? _self.completedCount : completedCount // ignore: cast_nullable_to_non_nullable
as int,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as List<ImageBatchItemResult>,
  ));
}

}


/// Adds pattern-matching-related methods to [ImageBatchState].
extension ImageBatchStatePatterns on ImageBatchState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImageBatchState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImageBatchState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImageBatchState value)  $default,){
final _that = this;
switch (_that) {
case _ImageBatchState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImageBatchState value)?  $default,){
final _that = this;
switch (_that) {
case _ImageBatchState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isRunning,  bool isCancelled,  int completedCount,  int totalCount,  List<ImageBatchItemResult> results)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImageBatchState() when $default != null:
return $default(_that.isRunning,_that.isCancelled,_that.completedCount,_that.totalCount,_that.results);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isRunning,  bool isCancelled,  int completedCount,  int totalCount,  List<ImageBatchItemResult> results)  $default,) {final _that = this;
switch (_that) {
case _ImageBatchState():
return $default(_that.isRunning,_that.isCancelled,_that.completedCount,_that.totalCount,_that.results);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isRunning,  bool isCancelled,  int completedCount,  int totalCount,  List<ImageBatchItemResult> results)?  $default,) {final _that = this;
switch (_that) {
case _ImageBatchState() when $default != null:
return $default(_that.isRunning,_that.isCancelled,_that.completedCount,_that.totalCount,_that.results);case _:
  return null;

}
}

}

/// @nodoc


class _ImageBatchState implements ImageBatchState {
  const _ImageBatchState({this.isRunning = false, this.isCancelled = false, this.completedCount = 0, this.totalCount = 0,  List<ImageBatchItemResult> results = const []}): _results = results;
  

@override@JsonKey() final  bool isRunning;
@override@JsonKey() final  bool isCancelled;
@override@JsonKey() final  int completedCount;
@override@JsonKey() final  int totalCount;
 final  List<ImageBatchItemResult> _results;
@override@JsonKey() List<ImageBatchItemResult> get results {
  if (_results is EqualUnmodifiableListView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_results);
}


/// Create a copy of ImageBatchState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImageBatchStateCopyWith<_ImageBatchState> get copyWith => __$ImageBatchStateCopyWithImpl<_ImageBatchState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageBatchState&&(identical(other.isRunning, isRunning) || other.isRunning == isRunning)&&(identical(other.isCancelled, isCancelled) || other.isCancelled == isCancelled)&&(identical(other.completedCount, completedCount) || other.completedCount == completedCount)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&const DeepCollectionEquality().equals(other._results, _results));
}


@override
int get hashCode => Object.hash(runtimeType,isRunning,isCancelled,completedCount,totalCount,const DeepCollectionEquality().hash(_results));

@override
String toString() {
  return 'ImageBatchState(isRunning: $isRunning, isCancelled: $isCancelled, completedCount: $completedCount, totalCount: $totalCount, results: $results)';
}


}

/// @nodoc
abstract mixin class _$ImageBatchStateCopyWith<$Res> implements $ImageBatchStateCopyWith<$Res> {
  factory _$ImageBatchStateCopyWith(_ImageBatchState value, $Res Function(_ImageBatchState) _then) = __$ImageBatchStateCopyWithImpl;
@override @useResult
$Res call({
 bool isRunning, bool isCancelled, int completedCount, int totalCount, List<ImageBatchItemResult> results
});




}
/// @nodoc
class __$ImageBatchStateCopyWithImpl<$Res>
    implements _$ImageBatchStateCopyWith<$Res> {
  __$ImageBatchStateCopyWithImpl(this._self, this._then);

  final _ImageBatchState _self;
  final $Res Function(_ImageBatchState) _then;

/// Create a copy of ImageBatchState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isRunning = null,Object? isCancelled = null,Object? completedCount = null,Object? totalCount = null,Object? results = null,}) {
  return _then(_ImageBatchState(
isRunning: null == isRunning ? _self.isRunning : isRunning // ignore: cast_nullable_to_non_nullable
as bool,isCancelled: null == isCancelled ? _self.isCancelled : isCancelled // ignore: cast_nullable_to_non_nullable
as bool,completedCount: null == completedCount ? _self.completedCount : completedCount // ignore: cast_nullable_to_non_nullable
as int,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as List<ImageBatchItemResult>,
  ));
}


}

/// @nodoc
mixin _$ImageExportState {

 bool get isSaving; bool get isSharing; String? get savedFileName;
/// Create a copy of ImageExportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageExportStateCopyWith<ImageExportState> get copyWith => _$ImageExportStateCopyWithImpl<ImageExportState>(this as ImageExportState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageExportState&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving)&&(identical(other.isSharing, isSharing) || other.isSharing == isSharing)&&(identical(other.savedFileName, savedFileName) || other.savedFileName == savedFileName));
}


@override
int get hashCode => Object.hash(runtimeType,isSaving,isSharing,savedFileName);

@override
String toString() {
  return 'ImageExportState(isSaving: $isSaving, isSharing: $isSharing, savedFileName: $savedFileName)';
}


}

/// @nodoc
abstract mixin class $ImageExportStateCopyWith<$Res>  {
  factory $ImageExportStateCopyWith(ImageExportState value, $Res Function(ImageExportState) _then) = _$ImageExportStateCopyWithImpl;
@useResult
$Res call({
 bool isSaving, bool isSharing, String? savedFileName
});




}
/// @nodoc
class _$ImageExportStateCopyWithImpl<$Res>
    implements $ImageExportStateCopyWith<$Res> {
  _$ImageExportStateCopyWithImpl(this._self, this._then);

  final ImageExportState _self;
  final $Res Function(ImageExportState) _then;

/// Create a copy of ImageExportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isSaving = null,Object? isSharing = null,Object? savedFileName = freezed,}) {
  return _then(ImageExportState(
isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,isSharing: null == isSharing ? _self.isSharing : isSharing // ignore: cast_nullable_to_non_nullable
as bool,savedFileName: freezed == savedFileName ? _self.savedFileName : savedFileName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ImageExportState].
extension ImageExportStatePatterns on ImageExportState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImageExportState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImageExportState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImageExportState value)  $default,){
final _that = this;
switch (_that) {
case _ImageExportState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImageExportState value)?  $default,){
final _that = this;
switch (_that) {
case _ImageExportState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isSaving,  bool isSharing,  String? savedFileName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImageExportState() when $default != null:
return $default(_that.isSaving,_that.isSharing,_that.savedFileName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isSaving,  bool isSharing,  String? savedFileName)  $default,) {final _that = this;
switch (_that) {
case _ImageExportState():
return $default(_that.isSaving,_that.isSharing,_that.savedFileName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isSaving,  bool isSharing,  String? savedFileName)?  $default,) {final _that = this;
switch (_that) {
case _ImageExportState() when $default != null:
return $default(_that.isSaving,_that.isSharing,_that.savedFileName);case _:
  return null;

}
}

}

/// @nodoc


class _ImageExportState implements ImageExportState {
  const _ImageExportState({this.isSaving = false, this.isSharing = false, this.savedFileName});
  

@override@JsonKey() final  bool isSaving;
@override@JsonKey() final  bool isSharing;
@override final  String? savedFileName;

/// Create a copy of ImageExportState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImageExportStateCopyWith<_ImageExportState> get copyWith => __$ImageExportStateCopyWithImpl<_ImageExportState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageExportState&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving)&&(identical(other.isSharing, isSharing) || other.isSharing == isSharing)&&(identical(other.savedFileName, savedFileName) || other.savedFileName == savedFileName));
}


@override
int get hashCode => Object.hash(runtimeType,isSaving,isSharing,savedFileName);

@override
String toString() {
  return 'ImageExportState(isSaving: $isSaving, isSharing: $isSharing, savedFileName: $savedFileName)';
}


}

/// @nodoc
abstract mixin class _$ImageExportStateCopyWith<$Res> implements $ImageExportStateCopyWith<$Res> {
  factory _$ImageExportStateCopyWith(_ImageExportState value, $Res Function(_ImageExportState) _then) = __$ImageExportStateCopyWithImpl;
@override @useResult
$Res call({
 bool isSaving, bool isSharing, String? savedFileName
});




}
/// @nodoc
class __$ImageExportStateCopyWithImpl<$Res>
    implements _$ImageExportStateCopyWith<$Res> {
  __$ImageExportStateCopyWithImpl(this._self, this._then);

  final _ImageExportState _self;
  final $Res Function(_ImageExportState) _then;

/// Create a copy of ImageExportState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isSaving = null,Object? isSharing = null,Object? savedFileName = freezed,}) {
  return _then(_ImageExportState(
isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,isSharing: null == isSharing ? _self.isSharing : isSharing // ignore: cast_nullable_to_non_nullable
as bool,savedFileName: freezed == savedFileName ? _self.savedFileName : savedFileName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
