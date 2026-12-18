// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog_tool.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CatalogTool {

 String get id; String get categoryId; String get slug; String get name; String get shortDescription; String get iconName; ToolExecutionMode get executionMode; bool get isPremium; bool get isFeatured; bool get isActive; String get minAppVersion; int get sortOrder; Map<String, dynamic> get configJson;
/// Create a copy of CatalogTool
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogToolCopyWith<CatalogTool> get copyWith => _$CatalogToolCopyWithImpl<CatalogTool>(this as CatalogTool, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogTool&&(identical(other.id, id) || other.id == id)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.shortDescription, shortDescription) || other.shortDescription == shortDescription)&&(identical(other.iconName, iconName) || other.iconName == iconName)&&(identical(other.executionMode, executionMode) || other.executionMode == executionMode)&&(identical(other.isPremium, isPremium) || other.isPremium == isPremium)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.minAppVersion, minAppVersion) || other.minAppVersion == minAppVersion)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&const DeepCollectionEquality().equals(other.configJson, configJson));
}


@override
int get hashCode => Object.hash(runtimeType,id,categoryId,slug,name,shortDescription,iconName,executionMode,isPremium,isFeatured,isActive,minAppVersion,sortOrder,const DeepCollectionEquality().hash(configJson));

@override
String toString() {
  return 'CatalogTool(id: $id, categoryId: $categoryId, slug: $slug, name: $name, shortDescription: $shortDescription, iconName: $iconName, executionMode: $executionMode, isPremium: $isPremium, isFeatured: $isFeatured, isActive: $isActive, minAppVersion: $minAppVersion, sortOrder: $sortOrder, configJson: $configJson)';
}


}

/// @nodoc
abstract mixin class $CatalogToolCopyWith<$Res>  {
  factory $CatalogToolCopyWith(CatalogTool value, $Res Function(CatalogTool) _then) = _$CatalogToolCopyWithImpl;
@useResult
$Res call({
 String id, String categoryId, String slug, String name, String shortDescription, String iconName, ToolExecutionMode executionMode, bool isPremium, bool isFeatured, bool isActive, String minAppVersion, int sortOrder, Map<String, dynamic> configJson
});




}
/// @nodoc
class _$CatalogToolCopyWithImpl<$Res>
    implements $CatalogToolCopyWith<$Res> {
  _$CatalogToolCopyWithImpl(this._self, this._then);

  final CatalogTool _self;
  final $Res Function(CatalogTool) _then;

/// Create a copy of CatalogTool
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? categoryId = null,Object? slug = null,Object? name = null,Object? shortDescription = null,Object? iconName = null,Object? executionMode = null,Object? isPremium = null,Object? isFeatured = null,Object? isActive = null,Object? minAppVersion = null,Object? sortOrder = null,Object? configJson = null,}) {
  return _then(CatalogTool(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,shortDescription: null == shortDescription ? _self.shortDescription : shortDescription // ignore: cast_nullable_to_non_nullable
as String,iconName: null == iconName ? _self.iconName : iconName // ignore: cast_nullable_to_non_nullable
as String,executionMode: null == executionMode ? _self.executionMode : executionMode // ignore: cast_nullable_to_non_nullable
as ToolExecutionMode,isPremium: null == isPremium ? _self.isPremium : isPremium // ignore: cast_nullable_to_non_nullable
as bool,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,minAppVersion: null == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,configJson: null == configJson ? _self.configJson : configJson // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogTool].
extension CatalogToolPatterns on CatalogTool {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogTool value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogTool() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogTool value)  $default,){
final _that = this;
switch (_that) {
case _CatalogTool():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogTool value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogTool() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String categoryId,  String slug,  String name,  String shortDescription,  String iconName,  ToolExecutionMode executionMode,  bool isPremium,  bool isFeatured,  bool isActive,  String minAppVersion,  int sortOrder,  Map<String, dynamic> configJson)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogTool() when $default != null:
return $default(_that.id,_that.categoryId,_that.slug,_that.name,_that.shortDescription,_that.iconName,_that.executionMode,_that.isPremium,_that.isFeatured,_that.isActive,_that.minAppVersion,_that.sortOrder,_that.configJson);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String categoryId,  String slug,  String name,  String shortDescription,  String iconName,  ToolExecutionMode executionMode,  bool isPremium,  bool isFeatured,  bool isActive,  String minAppVersion,  int sortOrder,  Map<String, dynamic> configJson)  $default,) {final _that = this;
switch (_that) {
case _CatalogTool():
return $default(_that.id,_that.categoryId,_that.slug,_that.name,_that.shortDescription,_that.iconName,_that.executionMode,_that.isPremium,_that.isFeatured,_that.isActive,_that.minAppVersion,_that.sortOrder,_that.configJson);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String categoryId,  String slug,  String name,  String shortDescription,  String iconName,  ToolExecutionMode executionMode,  bool isPremium,  bool isFeatured,  bool isActive,  String minAppVersion,  int sortOrder,  Map<String, dynamic> configJson)?  $default,) {final _that = this;
switch (_that) {
case _CatalogTool() when $default != null:
return $default(_that.id,_that.categoryId,_that.slug,_that.name,_that.shortDescription,_that.iconName,_that.executionMode,_that.isPremium,_that.isFeatured,_that.isActive,_that.minAppVersion,_that.sortOrder,_that.configJson);case _:
  return null;

}
}

}

/// @nodoc


class _CatalogTool extends CatalogTool {
  const _CatalogTool({required this.id, required this.categoryId, required this.slug, required this.name, required this.shortDescription, required this.iconName, required this.executionMode, required this.isPremium, required this.isFeatured, required this.isActive, required this.minAppVersion, required this.sortOrder, required  Map<String, dynamic> configJson}): _configJson = configJson,super._();
  

@override final  String id;
@override final  String categoryId;
@override final  String slug;
@override final  String name;
@override final  String shortDescription;
@override final  String iconName;
@override final  ToolExecutionMode executionMode;
@override final  bool isPremium;
@override final  bool isFeatured;
@override final  bool isActive;
@override final  String minAppVersion;
@override final  int sortOrder;
 final  Map<String, dynamic> _configJson;
@override Map<String, dynamic> get configJson {
  if (_configJson is EqualUnmodifiableMapView) return _configJson;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_configJson);
}


/// Create a copy of CatalogTool
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogToolCopyWith<_CatalogTool> get copyWith => __$CatalogToolCopyWithImpl<_CatalogTool>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogTool&&(identical(other.id, id) || other.id == id)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.shortDescription, shortDescription) || other.shortDescription == shortDescription)&&(identical(other.iconName, iconName) || other.iconName == iconName)&&(identical(other.executionMode, executionMode) || other.executionMode == executionMode)&&(identical(other.isPremium, isPremium) || other.isPremium == isPremium)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.minAppVersion, minAppVersion) || other.minAppVersion == minAppVersion)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&const DeepCollectionEquality().equals(other._configJson, _configJson));
}


@override
int get hashCode => Object.hash(runtimeType,id,categoryId,slug,name,shortDescription,iconName,executionMode,isPremium,isFeatured,isActive,minAppVersion,sortOrder,const DeepCollectionEquality().hash(_configJson));

@override
String toString() {
  return 'CatalogTool(id: $id, categoryId: $categoryId, slug: $slug, name: $name, shortDescription: $shortDescription, iconName: $iconName, executionMode: $executionMode, isPremium: $isPremium, isFeatured: $isFeatured, isActive: $isActive, minAppVersion: $minAppVersion, sortOrder: $sortOrder, configJson: $configJson)';
}


}

/// @nodoc
abstract mixin class _$CatalogToolCopyWith<$Res> implements $CatalogToolCopyWith<$Res> {
  factory _$CatalogToolCopyWith(_CatalogTool value, $Res Function(_CatalogTool) _then) = __$CatalogToolCopyWithImpl;
@override @useResult
$Res call({
 String id, String categoryId, String slug, String name, String shortDescription, String iconName, ToolExecutionMode executionMode, bool isPremium, bool isFeatured, bool isActive, String minAppVersion, int sortOrder, Map<String, dynamic> configJson
});




}
/// @nodoc
class __$CatalogToolCopyWithImpl<$Res>
    implements _$CatalogToolCopyWith<$Res> {
  __$CatalogToolCopyWithImpl(this._self, this._then);

  final _CatalogTool _self;
  final $Res Function(_CatalogTool) _then;

/// Create a copy of CatalogTool
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? categoryId = null,Object? slug = null,Object? name = null,Object? shortDescription = null,Object? iconName = null,Object? executionMode = null,Object? isPremium = null,Object? isFeatured = null,Object? isActive = null,Object? minAppVersion = null,Object? sortOrder = null,Object? configJson = null,}) {
  return _then(_CatalogTool(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,shortDescription: null == shortDescription ? _self.shortDescription : shortDescription // ignore: cast_nullable_to_non_nullable
as String,iconName: null == iconName ? _self.iconName : iconName // ignore: cast_nullable_to_non_nullable
as String,executionMode: null == executionMode ? _self.executionMode : executionMode // ignore: cast_nullable_to_non_nullable
as ToolExecutionMode,isPremium: null == isPremium ? _self.isPremium : isPremium // ignore: cast_nullable_to_non_nullable
as bool,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,minAppVersion: null == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,configJson: null == configJson ? _self._configJson : configJson // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}


}

// dart format on
