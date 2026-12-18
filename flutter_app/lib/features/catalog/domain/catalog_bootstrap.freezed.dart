// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog_bootstrap.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CatalogBootstrap {

 List<CatalogCategory> get categories; List<CatalogTool> get tools; Map<String, bool> get featureFlags; Map<String, String> get themePalette;
/// Create a copy of CatalogBootstrap
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogBootstrapCopyWith<CatalogBootstrap> get copyWith => _$CatalogBootstrapCopyWithImpl<CatalogBootstrap>(this as CatalogBootstrap, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogBootstrap&&const DeepCollectionEquality().equals(other.categories, categories)&&const DeepCollectionEquality().equals(other.tools, tools)&&const DeepCollectionEquality().equals(other.featureFlags, featureFlags)&&const DeepCollectionEquality().equals(other.themePalette, themePalette));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(categories),const DeepCollectionEquality().hash(tools),const DeepCollectionEquality().hash(featureFlags),const DeepCollectionEquality().hash(themePalette));

@override
String toString() {
  return 'CatalogBootstrap(categories: $categories, tools: $tools, featureFlags: $featureFlags, themePalette: $themePalette)';
}


}

/// @nodoc
abstract mixin class $CatalogBootstrapCopyWith<$Res>  {
  factory $CatalogBootstrapCopyWith(CatalogBootstrap value, $Res Function(CatalogBootstrap) _then) = _$CatalogBootstrapCopyWithImpl;
@useResult
$Res call({
 List<CatalogCategory> categories, List<CatalogTool> tools, Map<String, bool> featureFlags, Map<String, String> themePalette
});




}
/// @nodoc
class _$CatalogBootstrapCopyWithImpl<$Res>
    implements $CatalogBootstrapCopyWith<$Res> {
  _$CatalogBootstrapCopyWithImpl(this._self, this._then);

  final CatalogBootstrap _self;
  final $Res Function(CatalogBootstrap) _then;

/// Create a copy of CatalogBootstrap
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? categories = null,Object? tools = null,Object? featureFlags = null,Object? themePalette = null,}) {
  return _then(CatalogBootstrap(
categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<CatalogCategory>,tools: null == tools ? _self.tools : tools // ignore: cast_nullable_to_non_nullable
as List<CatalogTool>,featureFlags: null == featureFlags ? _self.featureFlags : featureFlags // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,themePalette: null == themePalette ? _self.themePalette : themePalette // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogBootstrap].
extension CatalogBootstrapPatterns on CatalogBootstrap {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogBootstrap value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogBootstrap() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogBootstrap value)  $default,){
final _that = this;
switch (_that) {
case _CatalogBootstrap():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogBootstrap value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogBootstrap() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CatalogCategory> categories,  List<CatalogTool> tools,  Map<String, bool> featureFlags,  Map<String, String> themePalette)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogBootstrap() when $default != null:
return $default(_that.categories,_that.tools,_that.featureFlags,_that.themePalette);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CatalogCategory> categories,  List<CatalogTool> tools,  Map<String, bool> featureFlags,  Map<String, String> themePalette)  $default,) {final _that = this;
switch (_that) {
case _CatalogBootstrap():
return $default(_that.categories,_that.tools,_that.featureFlags,_that.themePalette);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CatalogCategory> categories,  List<CatalogTool> tools,  Map<String, bool> featureFlags,  Map<String, String> themePalette)?  $default,) {final _that = this;
switch (_that) {
case _CatalogBootstrap() when $default != null:
return $default(_that.categories,_that.tools,_that.featureFlags,_that.themePalette);case _:
  return null;

}
}

}

/// @nodoc


class _CatalogBootstrap extends CatalogBootstrap {
  const _CatalogBootstrap({required  List<CatalogCategory> categories, required  List<CatalogTool> tools, required  Map<String, bool> featureFlags, required  Map<String, String> themePalette}): _categories = categories,_tools = tools,_featureFlags = featureFlags,_themePalette = themePalette,super._();
  

 final  List<CatalogCategory> _categories;
@override List<CatalogCategory> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

 final  List<CatalogTool> _tools;
@override List<CatalogTool> get tools {
  if (_tools is EqualUnmodifiableListView) return _tools;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tools);
}

 final  Map<String, bool> _featureFlags;
@override Map<String, bool> get featureFlags {
  if (_featureFlags is EqualUnmodifiableMapView) return _featureFlags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_featureFlags);
}

 final  Map<String, String> _themePalette;
@override Map<String, String> get themePalette {
  if (_themePalette is EqualUnmodifiableMapView) return _themePalette;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_themePalette);
}


/// Create a copy of CatalogBootstrap
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogBootstrapCopyWith<_CatalogBootstrap> get copyWith => __$CatalogBootstrapCopyWithImpl<_CatalogBootstrap>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogBootstrap&&const DeepCollectionEquality().equals(other._categories, _categories)&&const DeepCollectionEquality().equals(other._tools, _tools)&&const DeepCollectionEquality().equals(other._featureFlags, _featureFlags)&&const DeepCollectionEquality().equals(other._themePalette, _themePalette));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_tools),const DeepCollectionEquality().hash(_featureFlags),const DeepCollectionEquality().hash(_themePalette));

@override
String toString() {
  return 'CatalogBootstrap(categories: $categories, tools: $tools, featureFlags: $featureFlags, themePalette: $themePalette)';
}


}

/// @nodoc
abstract mixin class _$CatalogBootstrapCopyWith<$Res> implements $CatalogBootstrapCopyWith<$Res> {
  factory _$CatalogBootstrapCopyWith(_CatalogBootstrap value, $Res Function(_CatalogBootstrap) _then) = __$CatalogBootstrapCopyWithImpl;
@override @useResult
$Res call({
 List<CatalogCategory> categories, List<CatalogTool> tools, Map<String, bool> featureFlags, Map<String, String> themePalette
});




}
/// @nodoc
class __$CatalogBootstrapCopyWithImpl<$Res>
    implements _$CatalogBootstrapCopyWith<$Res> {
  __$CatalogBootstrapCopyWithImpl(this._self, this._then);

  final _CatalogBootstrap _self;
  final $Res Function(_CatalogBootstrap) _then;

/// Create a copy of CatalogBootstrap
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? categories = null,Object? tools = null,Object? featureFlags = null,Object? themePalette = null,}) {
  return _then(_CatalogBootstrap(
categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<CatalogCategory>,tools: null == tools ? _self._tools : tools // ignore: cast_nullable_to_non_nullable
as List<CatalogTool>,featureFlags: null == featureFlags ? _self._featureFlags : featureFlags // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,themePalette: null == themePalette ? _self._themePalette : themePalette // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}

// dart format on
