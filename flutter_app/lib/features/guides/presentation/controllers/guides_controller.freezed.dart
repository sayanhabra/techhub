// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'guides_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GuidesListState {

 List<GuideEntity> get guides; GuidePlatform? get selectedPlatform; String get searchQuery; bool get bookmarkedOnly; bool get isLoading; bool get isFromCache; DateTime? get lastUpdatedAt; ApiException? get error;
/// Create a copy of GuidesListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuidesListStateCopyWith<GuidesListState> get copyWith => _$GuidesListStateCopyWithImpl<GuidesListState>(this as GuidesListState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GuidesListState&&const DeepCollectionEquality().equals(other.guides, guides)&&(identical(other.selectedPlatform, selectedPlatform) || other.selectedPlatform == selectedPlatform)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.bookmarkedOnly, bookmarkedOnly) || other.bookmarkedOnly == bookmarkedOnly)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isFromCache, isFromCache) || other.isFromCache == isFromCache)&&(identical(other.lastUpdatedAt, lastUpdatedAt) || other.lastUpdatedAt == lastUpdatedAt)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(guides),selectedPlatform,searchQuery,bookmarkedOnly,isLoading,isFromCache,lastUpdatedAt,error);

@override
String toString() {
  return 'GuidesListState(guides: $guides, selectedPlatform: $selectedPlatform, searchQuery: $searchQuery, bookmarkedOnly: $bookmarkedOnly, isLoading: $isLoading, isFromCache: $isFromCache, lastUpdatedAt: $lastUpdatedAt, error: $error)';
}


}

/// @nodoc
abstract mixin class $GuidesListStateCopyWith<$Res>  {
  factory $GuidesListStateCopyWith(GuidesListState value, $Res Function(GuidesListState) _then) = _$GuidesListStateCopyWithImpl;
@useResult
$Res call({
 List<GuideEntity> guides, GuidePlatform? selectedPlatform, String searchQuery, bool bookmarkedOnly, bool isLoading, bool isFromCache, DateTime? lastUpdatedAt, ApiException? error
});




}
/// @nodoc
class _$GuidesListStateCopyWithImpl<$Res>
    implements $GuidesListStateCopyWith<$Res> {
  _$GuidesListStateCopyWithImpl(this._self, this._then);

  final GuidesListState _self;
  final $Res Function(GuidesListState) _then;

/// Create a copy of GuidesListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? guides = null,Object? selectedPlatform = freezed,Object? searchQuery = null,Object? bookmarkedOnly = null,Object? isLoading = null,Object? isFromCache = null,Object? lastUpdatedAt = freezed,Object? error = freezed,}) {
  return _then(GuidesListState(
guides: null == guides ? _self.guides : guides // ignore: cast_nullable_to_non_nullable
as List<GuideEntity>,selectedPlatform: freezed == selectedPlatform ? _self.selectedPlatform : selectedPlatform // ignore: cast_nullable_to_non_nullable
as GuidePlatform?,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,bookmarkedOnly: null == bookmarkedOnly ? _self.bookmarkedOnly : bookmarkedOnly // ignore: cast_nullable_to_non_nullable
as bool,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isFromCache: null == isFromCache ? _self.isFromCache : isFromCache // ignore: cast_nullable_to_non_nullable
as bool,lastUpdatedAt: freezed == lastUpdatedAt ? _self.lastUpdatedAt : lastUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}

}


/// Adds pattern-matching-related methods to [GuidesListState].
extension GuidesListStatePatterns on GuidesListState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GuidesListState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GuidesListState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GuidesListState value)  $default,){
final _that = this;
switch (_that) {
case _GuidesListState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GuidesListState value)?  $default,){
final _that = this;
switch (_that) {
case _GuidesListState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<GuideEntity> guides,  GuidePlatform? selectedPlatform,  String searchQuery,  bool bookmarkedOnly,  bool isLoading,  bool isFromCache,  DateTime? lastUpdatedAt,  ApiException? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GuidesListState() when $default != null:
return $default(_that.guides,_that.selectedPlatform,_that.searchQuery,_that.bookmarkedOnly,_that.isLoading,_that.isFromCache,_that.lastUpdatedAt,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<GuideEntity> guides,  GuidePlatform? selectedPlatform,  String searchQuery,  bool bookmarkedOnly,  bool isLoading,  bool isFromCache,  DateTime? lastUpdatedAt,  ApiException? error)  $default,) {final _that = this;
switch (_that) {
case _GuidesListState():
return $default(_that.guides,_that.selectedPlatform,_that.searchQuery,_that.bookmarkedOnly,_that.isLoading,_that.isFromCache,_that.lastUpdatedAt,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<GuideEntity> guides,  GuidePlatform? selectedPlatform,  String searchQuery,  bool bookmarkedOnly,  bool isLoading,  bool isFromCache,  DateTime? lastUpdatedAt,  ApiException? error)?  $default,) {final _that = this;
switch (_that) {
case _GuidesListState() when $default != null:
return $default(_that.guides,_that.selectedPlatform,_that.searchQuery,_that.bookmarkedOnly,_that.isLoading,_that.isFromCache,_that.lastUpdatedAt,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _GuidesListState extends GuidesListState {
  const _GuidesListState({ List<GuideEntity> guides = const <GuideEntity>[], this.selectedPlatform, this.searchQuery = '', this.bookmarkedOnly = false, this.isLoading = false, this.isFromCache = false, this.lastUpdatedAt, this.error}): _guides = guides,super._();
  

 final  List<GuideEntity> _guides;
@override@JsonKey() List<GuideEntity> get guides {
  if (_guides is EqualUnmodifiableListView) return _guides;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_guides);
}

@override final  GuidePlatform? selectedPlatform;
@override@JsonKey() final  String searchQuery;
@override@JsonKey() final  bool bookmarkedOnly;
@override@JsonKey() final  bool isLoading;
@override@JsonKey() final  bool isFromCache;
@override final  DateTime? lastUpdatedAt;
@override final  ApiException? error;

/// Create a copy of GuidesListState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GuidesListStateCopyWith<_GuidesListState> get copyWith => __$GuidesListStateCopyWithImpl<_GuidesListState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GuidesListState&&const DeepCollectionEquality().equals(other._guides, _guides)&&(identical(other.selectedPlatform, selectedPlatform) || other.selectedPlatform == selectedPlatform)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.bookmarkedOnly, bookmarkedOnly) || other.bookmarkedOnly == bookmarkedOnly)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isFromCache, isFromCache) || other.isFromCache == isFromCache)&&(identical(other.lastUpdatedAt, lastUpdatedAt) || other.lastUpdatedAt == lastUpdatedAt)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_guides),selectedPlatform,searchQuery,bookmarkedOnly,isLoading,isFromCache,lastUpdatedAt,error);

@override
String toString() {
  return 'GuidesListState(guides: $guides, selectedPlatform: $selectedPlatform, searchQuery: $searchQuery, bookmarkedOnly: $bookmarkedOnly, isLoading: $isLoading, isFromCache: $isFromCache, lastUpdatedAt: $lastUpdatedAt, error: $error)';
}


}

/// @nodoc
abstract mixin class _$GuidesListStateCopyWith<$Res> implements $GuidesListStateCopyWith<$Res> {
  factory _$GuidesListStateCopyWith(_GuidesListState value, $Res Function(_GuidesListState) _then) = __$GuidesListStateCopyWithImpl;
@override @useResult
$Res call({
 List<GuideEntity> guides, GuidePlatform? selectedPlatform, String searchQuery, bool bookmarkedOnly, bool isLoading, bool isFromCache, DateTime? lastUpdatedAt, ApiException? error
});




}
/// @nodoc
class __$GuidesListStateCopyWithImpl<$Res>
    implements _$GuidesListStateCopyWith<$Res> {
  __$GuidesListStateCopyWithImpl(this._self, this._then);

  final _GuidesListState _self;
  final $Res Function(_GuidesListState) _then;

/// Create a copy of GuidesListState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? guides = null,Object? selectedPlatform = freezed,Object? searchQuery = null,Object? bookmarkedOnly = null,Object? isLoading = null,Object? isFromCache = null,Object? lastUpdatedAt = freezed,Object? error = freezed,}) {
  return _then(_GuidesListState(
guides: null == guides ? _self._guides : guides // ignore: cast_nullable_to_non_nullable
as List<GuideEntity>,selectedPlatform: freezed == selectedPlatform ? _self.selectedPlatform : selectedPlatform // ignore: cast_nullable_to_non_nullable
as GuidePlatform?,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,bookmarkedOnly: null == bookmarkedOnly ? _self.bookmarkedOnly : bookmarkedOnly // ignore: cast_nullable_to_non_nullable
as bool,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isFromCache: null == isFromCache ? _self.isFromCache : isFromCache // ignore: cast_nullable_to_non_nullable
as bool,lastUpdatedAt: freezed == lastUpdatedAt ? _self.lastUpdatedAt : lastUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}


}

// dart format on
