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

 List<GuideEntity> get guides; List<GuideCategoryEntity> get categories; GuidePlatform? get selectedPlatform; String? get selectedCategorySlug; String get searchQuery; bool get featuredOnly; bool get bookmarkedOnly; String get sortBy; bool get isLoading; bool get isLoadingMore; bool get hasMore; int get total; bool get isFromCache; DateTime? get lastUpdatedAt; ApiException? get error;
/// Create a copy of GuidesListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuidesListStateCopyWith<GuidesListState> get copyWith => _$GuidesListStateCopyWithImpl<GuidesListState>(this as GuidesListState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GuidesListState&&const DeepCollectionEquality().equals(other.guides, guides)&&const DeepCollectionEquality().equals(other.categories, categories)&&(identical(other.selectedPlatform, selectedPlatform) || other.selectedPlatform == selectedPlatform)&&(identical(other.selectedCategorySlug, selectedCategorySlug) || other.selectedCategorySlug == selectedCategorySlug)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.featuredOnly, featuredOnly) || other.featuredOnly == featuredOnly)&&(identical(other.bookmarkedOnly, bookmarkedOnly) || other.bookmarkedOnly == bookmarkedOnly)&&(identical(other.sortBy, sortBy) || other.sortBy == sortBy)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.total, total) || other.total == total)&&(identical(other.isFromCache, isFromCache) || other.isFromCache == isFromCache)&&(identical(other.lastUpdatedAt, lastUpdatedAt) || other.lastUpdatedAt == lastUpdatedAt)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(guides),const DeepCollectionEquality().hash(categories),selectedPlatform,selectedCategorySlug,searchQuery,featuredOnly,bookmarkedOnly,sortBy,isLoading,isLoadingMore,hasMore,total,isFromCache,lastUpdatedAt,error);

@override
String toString() {
  return 'GuidesListState(guides: $guides, categories: $categories, selectedPlatform: $selectedPlatform, selectedCategorySlug: $selectedCategorySlug, searchQuery: $searchQuery, featuredOnly: $featuredOnly, bookmarkedOnly: $bookmarkedOnly, sortBy: $sortBy, isLoading: $isLoading, isLoadingMore: $isLoadingMore, hasMore: $hasMore, total: $total, isFromCache: $isFromCache, lastUpdatedAt: $lastUpdatedAt, error: $error)';
}


}

/// @nodoc
abstract mixin class $GuidesListStateCopyWith<$Res>  {
  factory $GuidesListStateCopyWith(GuidesListState value, $Res Function(GuidesListState) _then) = _$GuidesListStateCopyWithImpl;
@useResult
$Res call({
 List<GuideEntity> guides, List<GuideCategoryEntity> categories, GuidePlatform? selectedPlatform, String? selectedCategorySlug, String searchQuery, bool featuredOnly, bool bookmarkedOnly, String sortBy, bool isLoading, bool isLoadingMore, bool hasMore, int total, bool isFromCache, DateTime? lastUpdatedAt, ApiException? error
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
@pragma('vm:prefer-inline') @override $Res call({Object? guides = null,Object? categories = null,Object? selectedPlatform = freezed,Object? selectedCategorySlug = freezed,Object? searchQuery = null,Object? featuredOnly = null,Object? bookmarkedOnly = null,Object? sortBy = null,Object? isLoading = null,Object? isLoadingMore = null,Object? hasMore = null,Object? total = null,Object? isFromCache = null,Object? lastUpdatedAt = freezed,Object? error = freezed,}) {
  return _then(GuidesListState(
guides: null == guides ? _self.guides : guides // ignore: cast_nullable_to_non_nullable
as List<GuideEntity>,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<GuideCategoryEntity>,selectedPlatform: freezed == selectedPlatform ? _self.selectedPlatform : selectedPlatform // ignore: cast_nullable_to_non_nullable
as GuidePlatform?,selectedCategorySlug: freezed == selectedCategorySlug ? _self.selectedCategorySlug : selectedCategorySlug // ignore: cast_nullable_to_non_nullable
as String?,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,featuredOnly: null == featuredOnly ? _self.featuredOnly : featuredOnly // ignore: cast_nullable_to_non_nullable
as bool,bookmarkedOnly: null == bookmarkedOnly ? _self.bookmarkedOnly : bookmarkedOnly // ignore: cast_nullable_to_non_nullable
as bool,sortBy: null == sortBy ? _self.sortBy : sortBy // ignore: cast_nullable_to_non_nullable
as String,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,isFromCache: null == isFromCache ? _self.isFromCache : isFromCache // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<GuideEntity> guides,  List<GuideCategoryEntity> categories,  GuidePlatform? selectedPlatform,  String? selectedCategorySlug,  String searchQuery,  bool featuredOnly,  bool bookmarkedOnly,  String sortBy,  bool isLoading,  bool isLoadingMore,  bool hasMore,  int total,  bool isFromCache,  DateTime? lastUpdatedAt,  ApiException? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GuidesListState() when $default != null:
return $default(_that.guides,_that.categories,_that.selectedPlatform,_that.selectedCategorySlug,_that.searchQuery,_that.featuredOnly,_that.bookmarkedOnly,_that.sortBy,_that.isLoading,_that.isLoadingMore,_that.hasMore,_that.total,_that.isFromCache,_that.lastUpdatedAt,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<GuideEntity> guides,  List<GuideCategoryEntity> categories,  GuidePlatform? selectedPlatform,  String? selectedCategorySlug,  String searchQuery,  bool featuredOnly,  bool bookmarkedOnly,  String sortBy,  bool isLoading,  bool isLoadingMore,  bool hasMore,  int total,  bool isFromCache,  DateTime? lastUpdatedAt,  ApiException? error)  $default,) {final _that = this;
switch (_that) {
case _GuidesListState():
return $default(_that.guides,_that.categories,_that.selectedPlatform,_that.selectedCategorySlug,_that.searchQuery,_that.featuredOnly,_that.bookmarkedOnly,_that.sortBy,_that.isLoading,_that.isLoadingMore,_that.hasMore,_that.total,_that.isFromCache,_that.lastUpdatedAt,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<GuideEntity> guides,  List<GuideCategoryEntity> categories,  GuidePlatform? selectedPlatform,  String? selectedCategorySlug,  String searchQuery,  bool featuredOnly,  bool bookmarkedOnly,  String sortBy,  bool isLoading,  bool isLoadingMore,  bool hasMore,  int total,  bool isFromCache,  DateTime? lastUpdatedAt,  ApiException? error)?  $default,) {final _that = this;
switch (_that) {
case _GuidesListState() when $default != null:
return $default(_that.guides,_that.categories,_that.selectedPlatform,_that.selectedCategorySlug,_that.searchQuery,_that.featuredOnly,_that.bookmarkedOnly,_that.sortBy,_that.isLoading,_that.isLoadingMore,_that.hasMore,_that.total,_that.isFromCache,_that.lastUpdatedAt,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _GuidesListState extends GuidesListState {
  const _GuidesListState({ List<GuideEntity> guides = const <GuideEntity>[],  List<GuideCategoryEntity> categories = const <GuideCategoryEntity>[], this.selectedPlatform, this.selectedCategorySlug, this.searchQuery = '', this.featuredOnly = false, this.bookmarkedOnly = false, this.sortBy = 'order', this.isLoading = false, this.isLoadingMore = false, this.hasMore = false, this.total = 0, this.isFromCache = false, this.lastUpdatedAt, this.error}): _guides = guides,_categories = categories,super._();
  

 final  List<GuideEntity> _guides;
@override@JsonKey() List<GuideEntity> get guides {
  if (_guides is EqualUnmodifiableListView) return _guides;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_guides);
}

 final  List<GuideCategoryEntity> _categories;
@override@JsonKey() List<GuideCategoryEntity> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

@override final  GuidePlatform? selectedPlatform;
@override final  String? selectedCategorySlug;
@override@JsonKey() final  String searchQuery;
@override@JsonKey() final  bool featuredOnly;
@override@JsonKey() final  bool bookmarkedOnly;
@override@JsonKey() final  String sortBy;
@override@JsonKey() final  bool isLoading;
@override@JsonKey() final  bool isLoadingMore;
@override@JsonKey() final  bool hasMore;
@override@JsonKey() final  int total;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GuidesListState&&const DeepCollectionEquality().equals(other._guides, _guides)&&const DeepCollectionEquality().equals(other._categories, _categories)&&(identical(other.selectedPlatform, selectedPlatform) || other.selectedPlatform == selectedPlatform)&&(identical(other.selectedCategorySlug, selectedCategorySlug) || other.selectedCategorySlug == selectedCategorySlug)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.featuredOnly, featuredOnly) || other.featuredOnly == featuredOnly)&&(identical(other.bookmarkedOnly, bookmarkedOnly) || other.bookmarkedOnly == bookmarkedOnly)&&(identical(other.sortBy, sortBy) || other.sortBy == sortBy)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.total, total) || other.total == total)&&(identical(other.isFromCache, isFromCache) || other.isFromCache == isFromCache)&&(identical(other.lastUpdatedAt, lastUpdatedAt) || other.lastUpdatedAt == lastUpdatedAt)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_guides),const DeepCollectionEquality().hash(_categories),selectedPlatform,selectedCategorySlug,searchQuery,featuredOnly,bookmarkedOnly,sortBy,isLoading,isLoadingMore,hasMore,total,isFromCache,lastUpdatedAt,error);

@override
String toString() {
  return 'GuidesListState(guides: $guides, categories: $categories, selectedPlatform: $selectedPlatform, selectedCategorySlug: $selectedCategorySlug, searchQuery: $searchQuery, featuredOnly: $featuredOnly, bookmarkedOnly: $bookmarkedOnly, sortBy: $sortBy, isLoading: $isLoading, isLoadingMore: $isLoadingMore, hasMore: $hasMore, total: $total, isFromCache: $isFromCache, lastUpdatedAt: $lastUpdatedAt, error: $error)';
}


}

/// @nodoc
abstract mixin class _$GuidesListStateCopyWith<$Res> implements $GuidesListStateCopyWith<$Res> {
  factory _$GuidesListStateCopyWith(_GuidesListState value, $Res Function(_GuidesListState) _then) = __$GuidesListStateCopyWithImpl;
@override @useResult
$Res call({
 List<GuideEntity> guides, List<GuideCategoryEntity> categories, GuidePlatform? selectedPlatform, String? selectedCategorySlug, String searchQuery, bool featuredOnly, bool bookmarkedOnly, String sortBy, bool isLoading, bool isLoadingMore, bool hasMore, int total, bool isFromCache, DateTime? lastUpdatedAt, ApiException? error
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
@override @pragma('vm:prefer-inline') $Res call({Object? guides = null,Object? categories = null,Object? selectedPlatform = freezed,Object? selectedCategorySlug = freezed,Object? searchQuery = null,Object? featuredOnly = null,Object? bookmarkedOnly = null,Object? sortBy = null,Object? isLoading = null,Object? isLoadingMore = null,Object? hasMore = null,Object? total = null,Object? isFromCache = null,Object? lastUpdatedAt = freezed,Object? error = freezed,}) {
  return _then(_GuidesListState(
guides: null == guides ? _self._guides : guides // ignore: cast_nullable_to_non_nullable
as List<GuideEntity>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<GuideCategoryEntity>,selectedPlatform: freezed == selectedPlatform ? _self.selectedPlatform : selectedPlatform // ignore: cast_nullable_to_non_nullable
as GuidePlatform?,selectedCategorySlug: freezed == selectedCategorySlug ? _self.selectedCategorySlug : selectedCategorySlug // ignore: cast_nullable_to_non_nullable
as String?,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,featuredOnly: null == featuredOnly ? _self.featuredOnly : featuredOnly // ignore: cast_nullable_to_non_nullable
as bool,bookmarkedOnly: null == bookmarkedOnly ? _self.bookmarkedOnly : bookmarkedOnly // ignore: cast_nullable_to_non_nullable
as bool,sortBy: null == sortBy ? _self.sortBy : sortBy // ignore: cast_nullable_to_non_nullable
as String,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,isFromCache: null == isFromCache ? _self.isFromCache : isFromCache // ignore: cast_nullable_to_non_nullable
as bool,lastUpdatedAt: freezed == lastUpdatedAt ? _self.lastUpdatedAt : lastUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}


}

// dart format on
