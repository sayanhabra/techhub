// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'explore_catalog_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExploreCatalogState {

 List<CatalogTool> get tools; String? get selectedCategorySlug; String get searchQuery; String get debouncedQuery; bool get isLoading; bool get isRefreshing; bool get hasLoadedOnce; ApiException? get error;
/// Create a copy of ExploreCatalogState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExploreCatalogStateCopyWith<ExploreCatalogState> get copyWith => _$ExploreCatalogStateCopyWithImpl<ExploreCatalogState>(this as ExploreCatalogState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExploreCatalogState&&const DeepCollectionEquality().equals(other.tools, tools)&&(identical(other.selectedCategorySlug, selectedCategorySlug) || other.selectedCategorySlug == selectedCategorySlug)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.debouncedQuery, debouncedQuery) || other.debouncedQuery == debouncedQuery)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.hasLoadedOnce, hasLoadedOnce) || other.hasLoadedOnce == hasLoadedOnce)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(tools),selectedCategorySlug,searchQuery,debouncedQuery,isLoading,isRefreshing,hasLoadedOnce,error);

@override
String toString() {
  return 'ExploreCatalogState(tools: $tools, selectedCategorySlug: $selectedCategorySlug, searchQuery: $searchQuery, debouncedQuery: $debouncedQuery, isLoading: $isLoading, isRefreshing: $isRefreshing, hasLoadedOnce: $hasLoadedOnce, error: $error)';
}


}

/// @nodoc
abstract mixin class $ExploreCatalogStateCopyWith<$Res>  {
  factory $ExploreCatalogStateCopyWith(ExploreCatalogState value, $Res Function(ExploreCatalogState) _then) = _$ExploreCatalogStateCopyWithImpl;
@useResult
$Res call({
 List<CatalogTool> tools, String? selectedCategorySlug, String searchQuery, String debouncedQuery, bool isLoading, bool isRefreshing, bool hasLoadedOnce, ApiException? error
});




}
/// @nodoc
class _$ExploreCatalogStateCopyWithImpl<$Res>
    implements $ExploreCatalogStateCopyWith<$Res> {
  _$ExploreCatalogStateCopyWithImpl(this._self, this._then);

  final ExploreCatalogState _self;
  final $Res Function(ExploreCatalogState) _then;

/// Create a copy of ExploreCatalogState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tools = null,Object? selectedCategorySlug = freezed,Object? searchQuery = null,Object? debouncedQuery = null,Object? isLoading = null,Object? isRefreshing = null,Object? hasLoadedOnce = null,Object? error = freezed,}) {
  return _then(ExploreCatalogState(
tools: null == tools ? _self.tools : tools // ignore: cast_nullable_to_non_nullable
as List<CatalogTool>,selectedCategorySlug: freezed == selectedCategorySlug ? _self.selectedCategorySlug : selectedCategorySlug // ignore: cast_nullable_to_non_nullable
as String?,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,debouncedQuery: null == debouncedQuery ? _self.debouncedQuery : debouncedQuery // ignore: cast_nullable_to_non_nullable
as String,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,hasLoadedOnce: null == hasLoadedOnce ? _self.hasLoadedOnce : hasLoadedOnce // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExploreCatalogState].
extension ExploreCatalogStatePatterns on ExploreCatalogState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExploreCatalogState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExploreCatalogState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExploreCatalogState value)  $default,){
final _that = this;
switch (_that) {
case _ExploreCatalogState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExploreCatalogState value)?  $default,){
final _that = this;
switch (_that) {
case _ExploreCatalogState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CatalogTool> tools,  String? selectedCategorySlug,  String searchQuery,  String debouncedQuery,  bool isLoading,  bool isRefreshing,  bool hasLoadedOnce,  ApiException? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExploreCatalogState() when $default != null:
return $default(_that.tools,_that.selectedCategorySlug,_that.searchQuery,_that.debouncedQuery,_that.isLoading,_that.isRefreshing,_that.hasLoadedOnce,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CatalogTool> tools,  String? selectedCategorySlug,  String searchQuery,  String debouncedQuery,  bool isLoading,  bool isRefreshing,  bool hasLoadedOnce,  ApiException? error)  $default,) {final _that = this;
switch (_that) {
case _ExploreCatalogState():
return $default(_that.tools,_that.selectedCategorySlug,_that.searchQuery,_that.debouncedQuery,_that.isLoading,_that.isRefreshing,_that.hasLoadedOnce,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CatalogTool> tools,  String? selectedCategorySlug,  String searchQuery,  String debouncedQuery,  bool isLoading,  bool isRefreshing,  bool hasLoadedOnce,  ApiException? error)?  $default,) {final _that = this;
switch (_that) {
case _ExploreCatalogState() when $default != null:
return $default(_that.tools,_that.selectedCategorySlug,_that.searchQuery,_that.debouncedQuery,_that.isLoading,_that.isRefreshing,_that.hasLoadedOnce,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _ExploreCatalogState extends ExploreCatalogState {
  const _ExploreCatalogState({ List<CatalogTool> tools = const <CatalogTool>[], this.selectedCategorySlug, this.searchQuery = '', this.debouncedQuery = '', this.isLoading = true, this.isRefreshing = false, this.hasLoadedOnce = false, this.error}): _tools = tools,super._();
  

 final  List<CatalogTool> _tools;
@override@JsonKey() List<CatalogTool> get tools {
  if (_tools is EqualUnmodifiableListView) return _tools;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tools);
}

@override final  String? selectedCategorySlug;
@override@JsonKey() final  String searchQuery;
@override@JsonKey() final  String debouncedQuery;
@override@JsonKey() final  bool isLoading;
@override@JsonKey() final  bool isRefreshing;
@override@JsonKey() final  bool hasLoadedOnce;
@override final  ApiException? error;

/// Create a copy of ExploreCatalogState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExploreCatalogStateCopyWith<_ExploreCatalogState> get copyWith => __$ExploreCatalogStateCopyWithImpl<_ExploreCatalogState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExploreCatalogState&&const DeepCollectionEquality().equals(other._tools, _tools)&&(identical(other.selectedCategorySlug, selectedCategorySlug) || other.selectedCategorySlug == selectedCategorySlug)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.debouncedQuery, debouncedQuery) || other.debouncedQuery == debouncedQuery)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.hasLoadedOnce, hasLoadedOnce) || other.hasLoadedOnce == hasLoadedOnce)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_tools),selectedCategorySlug,searchQuery,debouncedQuery,isLoading,isRefreshing,hasLoadedOnce,error);

@override
String toString() {
  return 'ExploreCatalogState(tools: $tools, selectedCategorySlug: $selectedCategorySlug, searchQuery: $searchQuery, debouncedQuery: $debouncedQuery, isLoading: $isLoading, isRefreshing: $isRefreshing, hasLoadedOnce: $hasLoadedOnce, error: $error)';
}


}

/// @nodoc
abstract mixin class _$ExploreCatalogStateCopyWith<$Res> implements $ExploreCatalogStateCopyWith<$Res> {
  factory _$ExploreCatalogStateCopyWith(_ExploreCatalogState value, $Res Function(_ExploreCatalogState) _then) = __$ExploreCatalogStateCopyWithImpl;
@override @useResult
$Res call({
 List<CatalogTool> tools, String? selectedCategorySlug, String searchQuery, String debouncedQuery, bool isLoading, bool isRefreshing, bool hasLoadedOnce, ApiException? error
});




}
/// @nodoc
class __$ExploreCatalogStateCopyWithImpl<$Res>
    implements _$ExploreCatalogStateCopyWith<$Res> {
  __$ExploreCatalogStateCopyWithImpl(this._self, this._then);

  final _ExploreCatalogState _self;
  final $Res Function(_ExploreCatalogState) _then;

/// Create a copy of ExploreCatalogState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tools = null,Object? selectedCategorySlug = freezed,Object? searchQuery = null,Object? debouncedQuery = null,Object? isLoading = null,Object? isRefreshing = null,Object? hasLoadedOnce = null,Object? error = freezed,}) {
  return _then(_ExploreCatalogState(
tools: null == tools ? _self._tools : tools // ignore: cast_nullable_to_non_nullable
as List<CatalogTool>,selectedCategorySlug: freezed == selectedCategorySlug ? _self.selectedCategorySlug : selectedCategorySlug // ignore: cast_nullable_to_non_nullable
as String?,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,debouncedQuery: null == debouncedQuery ? _self.debouncedQuery : debouncedQuery // ignore: cast_nullable_to_non_nullable
as String,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,hasLoadedOnce: null == hasLoadedOnce ? _self.hasLoadedOnce : hasLoadedOnce // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}


}

// dart format on
