// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CatalogCategoryDto {

 String get id; String get slug; String get name; String get description;@JsonKey(name: 'icon_name') String get iconName;@JsonKey(name: 'accent_hex') String get accentHex;@JsonKey(name: 'sort_order') int get sortOrder;@JsonKey(name: 'is_active') bool get isActive;
/// Create a copy of CatalogCategoryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogCategoryDtoCopyWith<CatalogCategoryDto> get copyWith => _$CatalogCategoryDtoCopyWithImpl<CatalogCategoryDto>(this as CatalogCategoryDto, _$identity);

  /// Serializes this CatalogCategoryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogCategoryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.iconName, iconName) || other.iconName == iconName)&&(identical(other.accentHex, accentHex) || other.accentHex == accentHex)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,name,description,iconName,accentHex,sortOrder,isActive);

@override
String toString() {
  return 'CatalogCategoryDto(id: $id, slug: $slug, name: $name, description: $description, iconName: $iconName, accentHex: $accentHex, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $CatalogCategoryDtoCopyWith<$Res>  {
  factory $CatalogCategoryDtoCopyWith(CatalogCategoryDto value, $Res Function(CatalogCategoryDto) _then) = _$CatalogCategoryDtoCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String name, String description,@JsonKey(name: 'icon_name') String iconName,@JsonKey(name: 'accent_hex') String accentHex,@JsonKey(name: 'sort_order') int sortOrder,@JsonKey(name: 'is_active') bool isActive
});




}
/// @nodoc
class _$CatalogCategoryDtoCopyWithImpl<$Res>
    implements $CatalogCategoryDtoCopyWith<$Res> {
  _$CatalogCategoryDtoCopyWithImpl(this._self, this._then);

  final CatalogCategoryDto _self;
  final $Res Function(CatalogCategoryDto) _then;

/// Create a copy of CatalogCategoryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? description = null,Object? iconName = null,Object? accentHex = null,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(CatalogCategoryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,iconName: null == iconName ? _self.iconName : iconName // ignore: cast_nullable_to_non_nullable
as String,accentHex: null == accentHex ? _self.accentHex : accentHex // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogCategoryDto].
extension CatalogCategoryDtoPatterns on CatalogCategoryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogCategoryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogCategoryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogCategoryDto value)  $default,){
final _that = this;
switch (_that) {
case _CatalogCategoryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogCategoryDto value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogCategoryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  String description, @JsonKey(name: 'icon_name')  String iconName, @JsonKey(name: 'accent_hex')  String accentHex, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'is_active')  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogCategoryDto() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.description,_that.iconName,_that.accentHex,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  String description, @JsonKey(name: 'icon_name')  String iconName, @JsonKey(name: 'accent_hex')  String accentHex, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'is_active')  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _CatalogCategoryDto():
return $default(_that.id,_that.slug,_that.name,_that.description,_that.iconName,_that.accentHex,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String name,  String description, @JsonKey(name: 'icon_name')  String iconName, @JsonKey(name: 'accent_hex')  String accentHex, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'is_active')  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _CatalogCategoryDto() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.description,_that.iconName,_that.accentHex,_that.sortOrder,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CatalogCategoryDto implements CatalogCategoryDto {
  const _CatalogCategoryDto({required this.id, required this.slug, required this.name, required this.description, @JsonKey(name: 'icon_name') required this.iconName, @JsonKey(name: 'accent_hex') required this.accentHex, @JsonKey(name: 'sort_order') required this.sortOrder, @JsonKey(name: 'is_active') required this.isActive});
  factory _CatalogCategoryDto.fromJson(Map<String, dynamic> json) => _$CatalogCategoryDtoFromJson(json);

@override final  String id;
@override final  String slug;
@override final  String name;
@override final  String description;
@override@JsonKey(name: 'icon_name') final  String iconName;
@override@JsonKey(name: 'accent_hex') final  String accentHex;
@override@JsonKey(name: 'sort_order') final  int sortOrder;
@override@JsonKey(name: 'is_active') final  bool isActive;

/// Create a copy of CatalogCategoryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogCategoryDtoCopyWith<_CatalogCategoryDto> get copyWith => __$CatalogCategoryDtoCopyWithImpl<_CatalogCategoryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CatalogCategoryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogCategoryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.iconName, iconName) || other.iconName == iconName)&&(identical(other.accentHex, accentHex) || other.accentHex == accentHex)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,name,description,iconName,accentHex,sortOrder,isActive);

@override
String toString() {
  return 'CatalogCategoryDto(id: $id, slug: $slug, name: $name, description: $description, iconName: $iconName, accentHex: $accentHex, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$CatalogCategoryDtoCopyWith<$Res> implements $CatalogCategoryDtoCopyWith<$Res> {
  factory _$CatalogCategoryDtoCopyWith(_CatalogCategoryDto value, $Res Function(_CatalogCategoryDto) _then) = __$CatalogCategoryDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String name, String description,@JsonKey(name: 'icon_name') String iconName,@JsonKey(name: 'accent_hex') String accentHex,@JsonKey(name: 'sort_order') int sortOrder,@JsonKey(name: 'is_active') bool isActive
});




}
/// @nodoc
class __$CatalogCategoryDtoCopyWithImpl<$Res>
    implements _$CatalogCategoryDtoCopyWith<$Res> {
  __$CatalogCategoryDtoCopyWithImpl(this._self, this._then);

  final _CatalogCategoryDto _self;
  final $Res Function(_CatalogCategoryDto) _then;

/// Create a copy of CatalogCategoryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? description = null,Object? iconName = null,Object? accentHex = null,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(_CatalogCategoryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,iconName: null == iconName ? _self.iconName : iconName // ignore: cast_nullable_to_non_nullable
as String,accentHex: null == accentHex ? _self.accentHex : accentHex // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$CatalogToolDto {

 String get id;@JsonKey(name: 'category_id') String get categoryId; String get slug; String get name;@JsonKey(name: 'short_description') String get shortDescription;@JsonKey(name: 'icon_name') String get iconName;@JsonKey(name: 'execution_mode') String get executionMode;@JsonKey(name: 'is_premium') bool get isPremium;@JsonKey(name: 'is_featured') bool get isFeatured;@JsonKey(name: 'is_active') bool get isActive;@JsonKey(name: 'min_app_version') String get minAppVersion;@JsonKey(name: 'sort_order') int get sortOrder;@JsonKey(name: 'config_json') Map<String, dynamic> get configJson;
/// Create a copy of CatalogToolDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogToolDtoCopyWith<CatalogToolDto> get copyWith => _$CatalogToolDtoCopyWithImpl<CatalogToolDto>(this as CatalogToolDto, _$identity);

  /// Serializes this CatalogToolDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogToolDto&&(identical(other.id, id) || other.id == id)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.shortDescription, shortDescription) || other.shortDescription == shortDescription)&&(identical(other.iconName, iconName) || other.iconName == iconName)&&(identical(other.executionMode, executionMode) || other.executionMode == executionMode)&&(identical(other.isPremium, isPremium) || other.isPremium == isPremium)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.minAppVersion, minAppVersion) || other.minAppVersion == minAppVersion)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&const DeepCollectionEquality().equals(other.configJson, configJson));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,categoryId,slug,name,shortDescription,iconName,executionMode,isPremium,isFeatured,isActive,minAppVersion,sortOrder,const DeepCollectionEquality().hash(configJson));

@override
String toString() {
  return 'CatalogToolDto(id: $id, categoryId: $categoryId, slug: $slug, name: $name, shortDescription: $shortDescription, iconName: $iconName, executionMode: $executionMode, isPremium: $isPremium, isFeatured: $isFeatured, isActive: $isActive, minAppVersion: $minAppVersion, sortOrder: $sortOrder, configJson: $configJson)';
}


}

/// @nodoc
abstract mixin class $CatalogToolDtoCopyWith<$Res>  {
  factory $CatalogToolDtoCopyWith(CatalogToolDto value, $Res Function(CatalogToolDto) _then) = _$CatalogToolDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'category_id') String categoryId, String slug, String name,@JsonKey(name: 'short_description') String shortDescription,@JsonKey(name: 'icon_name') String iconName,@JsonKey(name: 'execution_mode') String executionMode,@JsonKey(name: 'is_premium') bool isPremium,@JsonKey(name: 'is_featured') bool isFeatured,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'min_app_version') String minAppVersion,@JsonKey(name: 'sort_order') int sortOrder,@JsonKey(name: 'config_json') Map<String, dynamic> configJson
});




}
/// @nodoc
class _$CatalogToolDtoCopyWithImpl<$Res>
    implements $CatalogToolDtoCopyWith<$Res> {
  _$CatalogToolDtoCopyWithImpl(this._self, this._then);

  final CatalogToolDto _self;
  final $Res Function(CatalogToolDto) _then;

/// Create a copy of CatalogToolDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? categoryId = null,Object? slug = null,Object? name = null,Object? shortDescription = null,Object? iconName = null,Object? executionMode = null,Object? isPremium = null,Object? isFeatured = null,Object? isActive = null,Object? minAppVersion = null,Object? sortOrder = null,Object? configJson = null,}) {
  return _then(CatalogToolDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,shortDescription: null == shortDescription ? _self.shortDescription : shortDescription // ignore: cast_nullable_to_non_nullable
as String,iconName: null == iconName ? _self.iconName : iconName // ignore: cast_nullable_to_non_nullable
as String,executionMode: null == executionMode ? _self.executionMode : executionMode // ignore: cast_nullable_to_non_nullable
as String,isPremium: null == isPremium ? _self.isPremium : isPremium // ignore: cast_nullable_to_non_nullable
as bool,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,minAppVersion: null == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,configJson: null == configJson ? _self.configJson : configJson // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogToolDto].
extension CatalogToolDtoPatterns on CatalogToolDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogToolDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogToolDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogToolDto value)  $default,){
final _that = this;
switch (_that) {
case _CatalogToolDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogToolDto value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogToolDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'category_id')  String categoryId,  String slug,  String name, @JsonKey(name: 'short_description')  String shortDescription, @JsonKey(name: 'icon_name')  String iconName, @JsonKey(name: 'execution_mode')  String executionMode, @JsonKey(name: 'is_premium')  bool isPremium, @JsonKey(name: 'is_featured')  bool isFeatured, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'min_app_version')  String minAppVersion, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'config_json')  Map<String, dynamic> configJson)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogToolDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'category_id')  String categoryId,  String slug,  String name, @JsonKey(name: 'short_description')  String shortDescription, @JsonKey(name: 'icon_name')  String iconName, @JsonKey(name: 'execution_mode')  String executionMode, @JsonKey(name: 'is_premium')  bool isPremium, @JsonKey(name: 'is_featured')  bool isFeatured, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'min_app_version')  String minAppVersion, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'config_json')  Map<String, dynamic> configJson)  $default,) {final _that = this;
switch (_that) {
case _CatalogToolDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'category_id')  String categoryId,  String slug,  String name, @JsonKey(name: 'short_description')  String shortDescription, @JsonKey(name: 'icon_name')  String iconName, @JsonKey(name: 'execution_mode')  String executionMode, @JsonKey(name: 'is_premium')  bool isPremium, @JsonKey(name: 'is_featured')  bool isFeatured, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'min_app_version')  String minAppVersion, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'config_json')  Map<String, dynamic> configJson)?  $default,) {final _that = this;
switch (_that) {
case _CatalogToolDto() when $default != null:
return $default(_that.id,_that.categoryId,_that.slug,_that.name,_that.shortDescription,_that.iconName,_that.executionMode,_that.isPremium,_that.isFeatured,_that.isActive,_that.minAppVersion,_that.sortOrder,_that.configJson);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CatalogToolDto implements CatalogToolDto {
  const _CatalogToolDto({required this.id, @JsonKey(name: 'category_id') required this.categoryId, required this.slug, required this.name, @JsonKey(name: 'short_description') required this.shortDescription, @JsonKey(name: 'icon_name') required this.iconName, @JsonKey(name: 'execution_mode') required this.executionMode, @JsonKey(name: 'is_premium') required this.isPremium, @JsonKey(name: 'is_featured') required this.isFeatured, @JsonKey(name: 'is_active') required this.isActive, @JsonKey(name: 'min_app_version') required this.minAppVersion, @JsonKey(name: 'sort_order') required this.sortOrder, @JsonKey(name: 'config_json') required  Map<String, dynamic> configJson}): _configJson = configJson;
  factory _CatalogToolDto.fromJson(Map<String, dynamic> json) => _$CatalogToolDtoFromJson(json);

@override final  String id;
@override@JsonKey(name: 'category_id') final  String categoryId;
@override final  String slug;
@override final  String name;
@override@JsonKey(name: 'short_description') final  String shortDescription;
@override@JsonKey(name: 'icon_name') final  String iconName;
@override@JsonKey(name: 'execution_mode') final  String executionMode;
@override@JsonKey(name: 'is_premium') final  bool isPremium;
@override@JsonKey(name: 'is_featured') final  bool isFeatured;
@override@JsonKey(name: 'is_active') final  bool isActive;
@override@JsonKey(name: 'min_app_version') final  String minAppVersion;
@override@JsonKey(name: 'sort_order') final  int sortOrder;
 final  Map<String, dynamic> _configJson;
@override@JsonKey(name: 'config_json') Map<String, dynamic> get configJson {
  if (_configJson is EqualUnmodifiableMapView) return _configJson;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_configJson);
}


/// Create a copy of CatalogToolDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogToolDtoCopyWith<_CatalogToolDto> get copyWith => __$CatalogToolDtoCopyWithImpl<_CatalogToolDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CatalogToolDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogToolDto&&(identical(other.id, id) || other.id == id)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.shortDescription, shortDescription) || other.shortDescription == shortDescription)&&(identical(other.iconName, iconName) || other.iconName == iconName)&&(identical(other.executionMode, executionMode) || other.executionMode == executionMode)&&(identical(other.isPremium, isPremium) || other.isPremium == isPremium)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.minAppVersion, minAppVersion) || other.minAppVersion == minAppVersion)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&const DeepCollectionEquality().equals(other._configJson, _configJson));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,categoryId,slug,name,shortDescription,iconName,executionMode,isPremium,isFeatured,isActive,minAppVersion,sortOrder,const DeepCollectionEquality().hash(_configJson));

@override
String toString() {
  return 'CatalogToolDto(id: $id, categoryId: $categoryId, slug: $slug, name: $name, shortDescription: $shortDescription, iconName: $iconName, executionMode: $executionMode, isPremium: $isPremium, isFeatured: $isFeatured, isActive: $isActive, minAppVersion: $minAppVersion, sortOrder: $sortOrder, configJson: $configJson)';
}


}

/// @nodoc
abstract mixin class _$CatalogToolDtoCopyWith<$Res> implements $CatalogToolDtoCopyWith<$Res> {
  factory _$CatalogToolDtoCopyWith(_CatalogToolDto value, $Res Function(_CatalogToolDto) _then) = __$CatalogToolDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'category_id') String categoryId, String slug, String name,@JsonKey(name: 'short_description') String shortDescription,@JsonKey(name: 'icon_name') String iconName,@JsonKey(name: 'execution_mode') String executionMode,@JsonKey(name: 'is_premium') bool isPremium,@JsonKey(name: 'is_featured') bool isFeatured,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'min_app_version') String minAppVersion,@JsonKey(name: 'sort_order') int sortOrder,@JsonKey(name: 'config_json') Map<String, dynamic> configJson
});




}
/// @nodoc
class __$CatalogToolDtoCopyWithImpl<$Res>
    implements _$CatalogToolDtoCopyWith<$Res> {
  __$CatalogToolDtoCopyWithImpl(this._self, this._then);

  final _CatalogToolDto _self;
  final $Res Function(_CatalogToolDto) _then;

/// Create a copy of CatalogToolDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? categoryId = null,Object? slug = null,Object? name = null,Object? shortDescription = null,Object? iconName = null,Object? executionMode = null,Object? isPremium = null,Object? isFeatured = null,Object? isActive = null,Object? minAppVersion = null,Object? sortOrder = null,Object? configJson = null,}) {
  return _then(_CatalogToolDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,shortDescription: null == shortDescription ? _self.shortDescription : shortDescription // ignore: cast_nullable_to_non_nullable
as String,iconName: null == iconName ? _self.iconName : iconName // ignore: cast_nullable_to_non_nullable
as String,executionMode: null == executionMode ? _self.executionMode : executionMode // ignore: cast_nullable_to_non_nullable
as String,isPremium: null == isPremium ? _self.isPremium : isPremium // ignore: cast_nullable_to_non_nullable
as bool,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,minAppVersion: null == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,configJson: null == configJson ? _self._configJson : configJson // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}


}


/// @nodoc
mixin _$FeatureFlagDto {

 String get key;@JsonKey(name: 'is_enabled') bool get isEnabled; String get description;@JsonKey(name: 'payload_json') Map<String, dynamic> get payloadJson;
/// Create a copy of FeatureFlagDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeatureFlagDtoCopyWith<FeatureFlagDto> get copyWith => _$FeatureFlagDtoCopyWithImpl<FeatureFlagDto>(this as FeatureFlagDto, _$identity);

  /// Serializes this FeatureFlagDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeatureFlagDto&&(identical(other.key, key) || other.key == key)&&(identical(other.isEnabled, isEnabled) || other.isEnabled == isEnabled)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.payloadJson, payloadJson));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,isEnabled,description,const DeepCollectionEquality().hash(payloadJson));

@override
String toString() {
  return 'FeatureFlagDto(key: $key, isEnabled: $isEnabled, description: $description, payloadJson: $payloadJson)';
}


}

/// @nodoc
abstract mixin class $FeatureFlagDtoCopyWith<$Res>  {
  factory $FeatureFlagDtoCopyWith(FeatureFlagDto value, $Res Function(FeatureFlagDto) _then) = _$FeatureFlagDtoCopyWithImpl;
@useResult
$Res call({
 String key,@JsonKey(name: 'is_enabled') bool isEnabled, String description,@JsonKey(name: 'payload_json') Map<String, dynamic> payloadJson
});




}
/// @nodoc
class _$FeatureFlagDtoCopyWithImpl<$Res>
    implements $FeatureFlagDtoCopyWith<$Res> {
  _$FeatureFlagDtoCopyWithImpl(this._self, this._then);

  final FeatureFlagDto _self;
  final $Res Function(FeatureFlagDto) _then;

/// Create a copy of FeatureFlagDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? isEnabled = null,Object? description = null,Object? payloadJson = null,}) {
  return _then(FeatureFlagDto(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,isEnabled: null == isEnabled ? _self.isEnabled : isEnabled // ignore: cast_nullable_to_non_nullable
as bool,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,payloadJson: null == payloadJson ? _self.payloadJson : payloadJson // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

}


/// Adds pattern-matching-related methods to [FeatureFlagDto].
extension FeatureFlagDtoPatterns on FeatureFlagDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeatureFlagDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeatureFlagDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeatureFlagDto value)  $default,){
final _that = this;
switch (_that) {
case _FeatureFlagDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeatureFlagDto value)?  $default,){
final _that = this;
switch (_that) {
case _FeatureFlagDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key, @JsonKey(name: 'is_enabled')  bool isEnabled,  String description, @JsonKey(name: 'payload_json')  Map<String, dynamic> payloadJson)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeatureFlagDto() when $default != null:
return $default(_that.key,_that.isEnabled,_that.description,_that.payloadJson);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key, @JsonKey(name: 'is_enabled')  bool isEnabled,  String description, @JsonKey(name: 'payload_json')  Map<String, dynamic> payloadJson)  $default,) {final _that = this;
switch (_that) {
case _FeatureFlagDto():
return $default(_that.key,_that.isEnabled,_that.description,_that.payloadJson);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key, @JsonKey(name: 'is_enabled')  bool isEnabled,  String description, @JsonKey(name: 'payload_json')  Map<String, dynamic> payloadJson)?  $default,) {final _that = this;
switch (_that) {
case _FeatureFlagDto() when $default != null:
return $default(_that.key,_that.isEnabled,_that.description,_that.payloadJson);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FeatureFlagDto implements FeatureFlagDto {
  const _FeatureFlagDto({required this.key, @JsonKey(name: 'is_enabled') required this.isEnabled, required this.description, @JsonKey(name: 'payload_json') required  Map<String, dynamic> payloadJson}): _payloadJson = payloadJson;
  factory _FeatureFlagDto.fromJson(Map<String, dynamic> json) => _$FeatureFlagDtoFromJson(json);

@override final  String key;
@override@JsonKey(name: 'is_enabled') final  bool isEnabled;
@override final  String description;
 final  Map<String, dynamic> _payloadJson;
@override@JsonKey(name: 'payload_json') Map<String, dynamic> get payloadJson {
  if (_payloadJson is EqualUnmodifiableMapView) return _payloadJson;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_payloadJson);
}


/// Create a copy of FeatureFlagDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeatureFlagDtoCopyWith<_FeatureFlagDto> get copyWith => __$FeatureFlagDtoCopyWithImpl<_FeatureFlagDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FeatureFlagDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeatureFlagDto&&(identical(other.key, key) || other.key == key)&&(identical(other.isEnabled, isEnabled) || other.isEnabled == isEnabled)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other._payloadJson, _payloadJson));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,isEnabled,description,const DeepCollectionEquality().hash(_payloadJson));

@override
String toString() {
  return 'FeatureFlagDto(key: $key, isEnabled: $isEnabled, description: $description, payloadJson: $payloadJson)';
}


}

/// @nodoc
abstract mixin class _$FeatureFlagDtoCopyWith<$Res> implements $FeatureFlagDtoCopyWith<$Res> {
  factory _$FeatureFlagDtoCopyWith(_FeatureFlagDto value, $Res Function(_FeatureFlagDto) _then) = __$FeatureFlagDtoCopyWithImpl;
@override @useResult
$Res call({
 String key,@JsonKey(name: 'is_enabled') bool isEnabled, String description,@JsonKey(name: 'payload_json') Map<String, dynamic> payloadJson
});




}
/// @nodoc
class __$FeatureFlagDtoCopyWithImpl<$Res>
    implements _$FeatureFlagDtoCopyWith<$Res> {
  __$FeatureFlagDtoCopyWithImpl(this._self, this._then);

  final _FeatureFlagDto _self;
  final $Res Function(_FeatureFlagDto) _then;

/// Create a copy of FeatureFlagDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? isEnabled = null,Object? description = null,Object? payloadJson = null,}) {
  return _then(_FeatureFlagDto(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,isEnabled: null == isEnabled ? _self.isEnabled : isEnabled // ignore: cast_nullable_to_non_nullable
as bool,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,payloadJson: null == payloadJson ? _self._payloadJson : payloadJson // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}


}


/// @nodoc
mixin _$CatalogBootstrapDto {

 List<CatalogCategoryDto> get categories; List<CatalogToolDto> get tools;@JsonKey(name: 'feature_flags') Map<String, FeatureFlagDto> get featureFlags;@JsonKey(name: 'theme_palette') Map<String, String> get themePalette;
/// Create a copy of CatalogBootstrapDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogBootstrapDtoCopyWith<CatalogBootstrapDto> get copyWith => _$CatalogBootstrapDtoCopyWithImpl<CatalogBootstrapDto>(this as CatalogBootstrapDto, _$identity);

  /// Serializes this CatalogBootstrapDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogBootstrapDto&&const DeepCollectionEquality().equals(other.categories, categories)&&const DeepCollectionEquality().equals(other.tools, tools)&&const DeepCollectionEquality().equals(other.featureFlags, featureFlags)&&const DeepCollectionEquality().equals(other.themePalette, themePalette));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(categories),const DeepCollectionEquality().hash(tools),const DeepCollectionEquality().hash(featureFlags),const DeepCollectionEquality().hash(themePalette));

@override
String toString() {
  return 'CatalogBootstrapDto(categories: $categories, tools: $tools, featureFlags: $featureFlags, themePalette: $themePalette)';
}


}

/// @nodoc
abstract mixin class $CatalogBootstrapDtoCopyWith<$Res>  {
  factory $CatalogBootstrapDtoCopyWith(CatalogBootstrapDto value, $Res Function(CatalogBootstrapDto) _then) = _$CatalogBootstrapDtoCopyWithImpl;
@useResult
$Res call({
 List<CatalogCategoryDto> categories, List<CatalogToolDto> tools,@JsonKey(name: 'feature_flags') Map<String, FeatureFlagDto> featureFlags,@JsonKey(name: 'theme_palette') Map<String, String> themePalette
});




}
/// @nodoc
class _$CatalogBootstrapDtoCopyWithImpl<$Res>
    implements $CatalogBootstrapDtoCopyWith<$Res> {
  _$CatalogBootstrapDtoCopyWithImpl(this._self, this._then);

  final CatalogBootstrapDto _self;
  final $Res Function(CatalogBootstrapDto) _then;

/// Create a copy of CatalogBootstrapDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? categories = null,Object? tools = null,Object? featureFlags = null,Object? themePalette = null,}) {
  return _then(CatalogBootstrapDto(
categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<CatalogCategoryDto>,tools: null == tools ? _self.tools : tools // ignore: cast_nullable_to_non_nullable
as List<CatalogToolDto>,featureFlags: null == featureFlags ? _self.featureFlags : featureFlags // ignore: cast_nullable_to_non_nullable
as Map<String, FeatureFlagDto>,themePalette: null == themePalette ? _self.themePalette : themePalette // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogBootstrapDto].
extension CatalogBootstrapDtoPatterns on CatalogBootstrapDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogBootstrapDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogBootstrapDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogBootstrapDto value)  $default,){
final _that = this;
switch (_that) {
case _CatalogBootstrapDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogBootstrapDto value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogBootstrapDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CatalogCategoryDto> categories,  List<CatalogToolDto> tools, @JsonKey(name: 'feature_flags')  Map<String, FeatureFlagDto> featureFlags, @JsonKey(name: 'theme_palette')  Map<String, String> themePalette)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogBootstrapDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CatalogCategoryDto> categories,  List<CatalogToolDto> tools, @JsonKey(name: 'feature_flags')  Map<String, FeatureFlagDto> featureFlags, @JsonKey(name: 'theme_palette')  Map<String, String> themePalette)  $default,) {final _that = this;
switch (_that) {
case _CatalogBootstrapDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CatalogCategoryDto> categories,  List<CatalogToolDto> tools, @JsonKey(name: 'feature_flags')  Map<String, FeatureFlagDto> featureFlags, @JsonKey(name: 'theme_palette')  Map<String, String> themePalette)?  $default,) {final _that = this;
switch (_that) {
case _CatalogBootstrapDto() when $default != null:
return $default(_that.categories,_that.tools,_that.featureFlags,_that.themePalette);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CatalogBootstrapDto implements CatalogBootstrapDto {
  const _CatalogBootstrapDto({required  List<CatalogCategoryDto> categories, required  List<CatalogToolDto> tools, @JsonKey(name: 'feature_flags') required  Map<String, FeatureFlagDto> featureFlags, @JsonKey(name: 'theme_palette') required  Map<String, String> themePalette}): _categories = categories,_tools = tools,_featureFlags = featureFlags,_themePalette = themePalette;
  factory _CatalogBootstrapDto.fromJson(Map<String, dynamic> json) => _$CatalogBootstrapDtoFromJson(json);

 final  List<CatalogCategoryDto> _categories;
@override List<CatalogCategoryDto> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

 final  List<CatalogToolDto> _tools;
@override List<CatalogToolDto> get tools {
  if (_tools is EqualUnmodifiableListView) return _tools;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tools);
}

 final  Map<String, FeatureFlagDto> _featureFlags;
@override@JsonKey(name: 'feature_flags') Map<String, FeatureFlagDto> get featureFlags {
  if (_featureFlags is EqualUnmodifiableMapView) return _featureFlags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_featureFlags);
}

 final  Map<String, String> _themePalette;
@override@JsonKey(name: 'theme_palette') Map<String, String> get themePalette {
  if (_themePalette is EqualUnmodifiableMapView) return _themePalette;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_themePalette);
}


/// Create a copy of CatalogBootstrapDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogBootstrapDtoCopyWith<_CatalogBootstrapDto> get copyWith => __$CatalogBootstrapDtoCopyWithImpl<_CatalogBootstrapDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CatalogBootstrapDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogBootstrapDto&&const DeepCollectionEquality().equals(other._categories, _categories)&&const DeepCollectionEquality().equals(other._tools, _tools)&&const DeepCollectionEquality().equals(other._featureFlags, _featureFlags)&&const DeepCollectionEquality().equals(other._themePalette, _themePalette));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_tools),const DeepCollectionEquality().hash(_featureFlags),const DeepCollectionEquality().hash(_themePalette));

@override
String toString() {
  return 'CatalogBootstrapDto(categories: $categories, tools: $tools, featureFlags: $featureFlags, themePalette: $themePalette)';
}


}

/// @nodoc
abstract mixin class _$CatalogBootstrapDtoCopyWith<$Res> implements $CatalogBootstrapDtoCopyWith<$Res> {
  factory _$CatalogBootstrapDtoCopyWith(_CatalogBootstrapDto value, $Res Function(_CatalogBootstrapDto) _then) = __$CatalogBootstrapDtoCopyWithImpl;
@override @useResult
$Res call({
 List<CatalogCategoryDto> categories, List<CatalogToolDto> tools,@JsonKey(name: 'feature_flags') Map<String, FeatureFlagDto> featureFlags,@JsonKey(name: 'theme_palette') Map<String, String> themePalette
});




}
/// @nodoc
class __$CatalogBootstrapDtoCopyWithImpl<$Res>
    implements _$CatalogBootstrapDtoCopyWith<$Res> {
  __$CatalogBootstrapDtoCopyWithImpl(this._self, this._then);

  final _CatalogBootstrapDto _self;
  final $Res Function(_CatalogBootstrapDto) _then;

/// Create a copy of CatalogBootstrapDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? categories = null,Object? tools = null,Object? featureFlags = null,Object? themePalette = null,}) {
  return _then(_CatalogBootstrapDto(
categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<CatalogCategoryDto>,tools: null == tools ? _self._tools : tools // ignore: cast_nullable_to_non_nullable
as List<CatalogToolDto>,featureFlags: null == featureFlags ? _self._featureFlags : featureFlags // ignore: cast_nullable_to_non_nullable
as Map<String, FeatureFlagDto>,themePalette: null == themePalette ? _self._themePalette : themePalette // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}


/// @nodoc
mixin _$GuideStepDto {

@JsonKey(name: 'step_number') int get stepNumber; String get title; String get instruction;@JsonKey(name: 'android_settings_action') String? get androidSettingsAction;
/// Create a copy of GuideStepDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuideStepDtoCopyWith<GuideStepDto> get copyWith => _$GuideStepDtoCopyWithImpl<GuideStepDto>(this as GuideStepDto, _$identity);

  /// Serializes this GuideStepDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GuideStepDto&&(identical(other.stepNumber, stepNumber) || other.stepNumber == stepNumber)&&(identical(other.title, title) || other.title == title)&&(identical(other.instruction, instruction) || other.instruction == instruction)&&(identical(other.androidSettingsAction, androidSettingsAction) || other.androidSettingsAction == androidSettingsAction));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,stepNumber,title,instruction,androidSettingsAction);

@override
String toString() {
  return 'GuideStepDto(stepNumber: $stepNumber, title: $title, instruction: $instruction, androidSettingsAction: $androidSettingsAction)';
}


}

/// @nodoc
abstract mixin class $GuideStepDtoCopyWith<$Res>  {
  factory $GuideStepDtoCopyWith(GuideStepDto value, $Res Function(GuideStepDto) _then) = _$GuideStepDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'step_number') int stepNumber, String title, String instruction,@JsonKey(name: 'android_settings_action') String? androidSettingsAction
});




}
/// @nodoc
class _$GuideStepDtoCopyWithImpl<$Res>
    implements $GuideStepDtoCopyWith<$Res> {
  _$GuideStepDtoCopyWithImpl(this._self, this._then);

  final GuideStepDto _self;
  final $Res Function(GuideStepDto) _then;

/// Create a copy of GuideStepDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stepNumber = null,Object? title = null,Object? instruction = null,Object? androidSettingsAction = freezed,}) {
  return _then(GuideStepDto(
stepNumber: null == stepNumber ? _self.stepNumber : stepNumber // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,instruction: null == instruction ? _self.instruction : instruction // ignore: cast_nullable_to_non_nullable
as String,androidSettingsAction: freezed == androidSettingsAction ? _self.androidSettingsAction : androidSettingsAction // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GuideStepDto].
extension GuideStepDtoPatterns on GuideStepDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GuideStepDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GuideStepDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GuideStepDto value)  $default,){
final _that = this;
switch (_that) {
case _GuideStepDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GuideStepDto value)?  $default,){
final _that = this;
switch (_that) {
case _GuideStepDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'step_number')  int stepNumber,  String title,  String instruction, @JsonKey(name: 'android_settings_action')  String? androidSettingsAction)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GuideStepDto() when $default != null:
return $default(_that.stepNumber,_that.title,_that.instruction,_that.androidSettingsAction);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'step_number')  int stepNumber,  String title,  String instruction, @JsonKey(name: 'android_settings_action')  String? androidSettingsAction)  $default,) {final _that = this;
switch (_that) {
case _GuideStepDto():
return $default(_that.stepNumber,_that.title,_that.instruction,_that.androidSettingsAction);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'step_number')  int stepNumber,  String title,  String instruction, @JsonKey(name: 'android_settings_action')  String? androidSettingsAction)?  $default,) {final _that = this;
switch (_that) {
case _GuideStepDto() when $default != null:
return $default(_that.stepNumber,_that.title,_that.instruction,_that.androidSettingsAction);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GuideStepDto implements GuideStepDto {
  const _GuideStepDto({@JsonKey(name: 'step_number') required this.stepNumber, required this.title, required this.instruction, @JsonKey(name: 'android_settings_action') this.androidSettingsAction});
  factory _GuideStepDto.fromJson(Map<String, dynamic> json) => _$GuideStepDtoFromJson(json);

@override@JsonKey(name: 'step_number') final  int stepNumber;
@override final  String title;
@override final  String instruction;
@override@JsonKey(name: 'android_settings_action') final  String? androidSettingsAction;

/// Create a copy of GuideStepDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GuideStepDtoCopyWith<_GuideStepDto> get copyWith => __$GuideStepDtoCopyWithImpl<_GuideStepDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GuideStepDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GuideStepDto&&(identical(other.stepNumber, stepNumber) || other.stepNumber == stepNumber)&&(identical(other.title, title) || other.title == title)&&(identical(other.instruction, instruction) || other.instruction == instruction)&&(identical(other.androidSettingsAction, androidSettingsAction) || other.androidSettingsAction == androidSettingsAction));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,stepNumber,title,instruction,androidSettingsAction);

@override
String toString() {
  return 'GuideStepDto(stepNumber: $stepNumber, title: $title, instruction: $instruction, androidSettingsAction: $androidSettingsAction)';
}


}

/// @nodoc
abstract mixin class _$GuideStepDtoCopyWith<$Res> implements $GuideStepDtoCopyWith<$Res> {
  factory _$GuideStepDtoCopyWith(_GuideStepDto value, $Res Function(_GuideStepDto) _then) = __$GuideStepDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'step_number') int stepNumber, String title, String instruction,@JsonKey(name: 'android_settings_action') String? androidSettingsAction
});




}
/// @nodoc
class __$GuideStepDtoCopyWithImpl<$Res>
    implements _$GuideStepDtoCopyWith<$Res> {
  __$GuideStepDtoCopyWithImpl(this._self, this._then);

  final _GuideStepDto _self;
  final $Res Function(_GuideStepDto) _then;

/// Create a copy of GuideStepDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stepNumber = null,Object? title = null,Object? instruction = null,Object? androidSettingsAction = freezed,}) {
  return _then(_GuideStepDto(
stepNumber: null == stepNumber ? _self.stepNumber : stepNumber // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,instruction: null == instruction ? _self.instruction : instruction // ignore: cast_nullable_to_non_nullable
as String,androidSettingsAction: freezed == androidSettingsAction ? _self.androidSettingsAction : androidSettingsAction // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$RecoveryGuideDto {

 String get id; String get slug; String get platform;@JsonKey(name: 'category_slug') String get categorySlug;@JsonKey(name: 'category_name') String get categoryName; String get title; String get summary; String get disclaimer; String get difficulty;@JsonKey(name: 'estimated_read_minutes') int get estimatedReadMinutes;@JsonKey(name: 'is_featured') bool get isFeatured;@JsonKey(name: 'cover_image_ref') String? get coverImageRef;@JsonKey(name: 'steps_json') List<GuideStepDto> get stepsJson;@JsonKey(name: 'warnings_json') List<String> get warningsJson;@JsonKey(name: 'prerequisites_json') List<String> get prerequisitesJson;@JsonKey(name: 'related_slugs_json') List<String> get relatedSlugsJson;@JsonKey(name: 'android_min_sdk') int get androidMinSdk;@JsonKey(name: 'sort_order') int get sortOrder;@JsonKey(name: 'requested_language') String get requestedLanguage;@JsonKey(name: 'actual_language') String get actualLanguage;@JsonKey(name: 'is_fallback_language') bool get isFallbackLanguage;@JsonKey(name: 'available_languages') List<String> get availableLanguages;@JsonKey(name: 'updated_at') DateTime get updatedAt;
/// Create a copy of RecoveryGuideDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecoveryGuideDtoCopyWith<RecoveryGuideDto> get copyWith => _$RecoveryGuideDtoCopyWithImpl<RecoveryGuideDto>(this as RecoveryGuideDto, _$identity);

  /// Serializes this RecoveryGuideDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecoveryGuideDto&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.categorySlug, categorySlug) || other.categorySlug == categorySlug)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.title, title) || other.title == title)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.disclaimer, disclaimer) || other.disclaimer == disclaimer)&&(identical(other.difficulty, difficulty) || other.difficulty == difficulty)&&(identical(other.estimatedReadMinutes, estimatedReadMinutes) || other.estimatedReadMinutes == estimatedReadMinutes)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.coverImageRef, coverImageRef) || other.coverImageRef == coverImageRef)&&const DeepCollectionEquality().equals(other.stepsJson, stepsJson)&&const DeepCollectionEquality().equals(other.warningsJson, warningsJson)&&const DeepCollectionEquality().equals(other.prerequisitesJson, prerequisitesJson)&&const DeepCollectionEquality().equals(other.relatedSlugsJson, relatedSlugsJson)&&(identical(other.androidMinSdk, androidMinSdk) || other.androidMinSdk == androidMinSdk)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.requestedLanguage, requestedLanguage) || other.requestedLanguage == requestedLanguage)&&(identical(other.actualLanguage, actualLanguage) || other.actualLanguage == actualLanguage)&&(identical(other.isFallbackLanguage, isFallbackLanguage) || other.isFallbackLanguage == isFallbackLanguage)&&const DeepCollectionEquality().equals(other.availableLanguages, availableLanguages)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,slug,platform,categorySlug,categoryName,title,summary,disclaimer,difficulty,estimatedReadMinutes,isFeatured,coverImageRef,const DeepCollectionEquality().hash(stepsJson),const DeepCollectionEquality().hash(warningsJson),const DeepCollectionEquality().hash(prerequisitesJson),const DeepCollectionEquality().hash(relatedSlugsJson),androidMinSdk,sortOrder,requestedLanguage,actualLanguage,isFallbackLanguage,const DeepCollectionEquality().hash(availableLanguages),updatedAt]);

@override
String toString() {
  return 'RecoveryGuideDto(id: $id, slug: $slug, platform: $platform, categorySlug: $categorySlug, categoryName: $categoryName, title: $title, summary: $summary, disclaimer: $disclaimer, difficulty: $difficulty, estimatedReadMinutes: $estimatedReadMinutes, isFeatured: $isFeatured, coverImageRef: $coverImageRef, stepsJson: $stepsJson, warningsJson: $warningsJson, prerequisitesJson: $prerequisitesJson, relatedSlugsJson: $relatedSlugsJson, androidMinSdk: $androidMinSdk, sortOrder: $sortOrder, requestedLanguage: $requestedLanguage, actualLanguage: $actualLanguage, isFallbackLanguage: $isFallbackLanguage, availableLanguages: $availableLanguages, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $RecoveryGuideDtoCopyWith<$Res>  {
  factory $RecoveryGuideDtoCopyWith(RecoveryGuideDto value, $Res Function(RecoveryGuideDto) _then) = _$RecoveryGuideDtoCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String platform,@JsonKey(name: 'category_slug') String categorySlug,@JsonKey(name: 'category_name') String categoryName, String title, String summary, String disclaimer, String difficulty,@JsonKey(name: 'estimated_read_minutes') int estimatedReadMinutes,@JsonKey(name: 'is_featured') bool isFeatured,@JsonKey(name: 'cover_image_ref') String? coverImageRef,@JsonKey(name: 'steps_json') List<GuideStepDto> stepsJson,@JsonKey(name: 'warnings_json') List<String> warningsJson,@JsonKey(name: 'prerequisites_json') List<String> prerequisitesJson,@JsonKey(name: 'related_slugs_json') List<String> relatedSlugsJson,@JsonKey(name: 'android_min_sdk') int androidMinSdk,@JsonKey(name: 'sort_order') int sortOrder,@JsonKey(name: 'requested_language') String requestedLanguage,@JsonKey(name: 'actual_language') String actualLanguage,@JsonKey(name: 'is_fallback_language') bool isFallbackLanguage,@JsonKey(name: 'available_languages') List<String> availableLanguages,@JsonKey(name: 'updated_at') DateTime updatedAt
});




}
/// @nodoc
class _$RecoveryGuideDtoCopyWithImpl<$Res>
    implements $RecoveryGuideDtoCopyWith<$Res> {
  _$RecoveryGuideDtoCopyWithImpl(this._self, this._then);

  final RecoveryGuideDto _self;
  final $Res Function(RecoveryGuideDto) _then;

/// Create a copy of RecoveryGuideDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? platform = null,Object? categorySlug = null,Object? categoryName = null,Object? title = null,Object? summary = null,Object? disclaimer = null,Object? difficulty = null,Object? estimatedReadMinutes = null,Object? isFeatured = null,Object? coverImageRef = freezed,Object? stepsJson = null,Object? warningsJson = null,Object? prerequisitesJson = null,Object? relatedSlugsJson = null,Object? androidMinSdk = null,Object? sortOrder = null,Object? requestedLanguage = null,Object? actualLanguage = null,Object? isFallbackLanguage = null,Object? availableLanguages = null,Object? updatedAt = null,}) {
  return _then(RecoveryGuideDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as String,categorySlug: null == categorySlug ? _self.categorySlug : categorySlug // ignore: cast_nullable_to_non_nullable
as String,categoryName: null == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,disclaimer: null == disclaimer ? _self.disclaimer : disclaimer // ignore: cast_nullable_to_non_nullable
as String,difficulty: null == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as String,estimatedReadMinutes: null == estimatedReadMinutes ? _self.estimatedReadMinutes : estimatedReadMinutes // ignore: cast_nullable_to_non_nullable
as int,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,coverImageRef: freezed == coverImageRef ? _self.coverImageRef : coverImageRef // ignore: cast_nullable_to_non_nullable
as String?,stepsJson: null == stepsJson ? _self.stepsJson : stepsJson // ignore: cast_nullable_to_non_nullable
as List<GuideStepDto>,warningsJson: null == warningsJson ? _self.warningsJson : warningsJson // ignore: cast_nullable_to_non_nullable
as List<String>,prerequisitesJson: null == prerequisitesJson ? _self.prerequisitesJson : prerequisitesJson // ignore: cast_nullable_to_non_nullable
as List<String>,relatedSlugsJson: null == relatedSlugsJson ? _self.relatedSlugsJson : relatedSlugsJson // ignore: cast_nullable_to_non_nullable
as List<String>,androidMinSdk: null == androidMinSdk ? _self.androidMinSdk : androidMinSdk // ignore: cast_nullable_to_non_nullable
as int,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,requestedLanguage: null == requestedLanguage ? _self.requestedLanguage : requestedLanguage // ignore: cast_nullable_to_non_nullable
as String,actualLanguage: null == actualLanguage ? _self.actualLanguage : actualLanguage // ignore: cast_nullable_to_non_nullable
as String,isFallbackLanguage: null == isFallbackLanguage ? _self.isFallbackLanguage : isFallbackLanguage // ignore: cast_nullable_to_non_nullable
as bool,availableLanguages: null == availableLanguages ? _self.availableLanguages : availableLanguages // ignore: cast_nullable_to_non_nullable
as List<String>,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [RecoveryGuideDto].
extension RecoveryGuideDtoPatterns on RecoveryGuideDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecoveryGuideDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecoveryGuideDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecoveryGuideDto value)  $default,){
final _that = this;
switch (_that) {
case _RecoveryGuideDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecoveryGuideDto value)?  $default,){
final _that = this;
switch (_that) {
case _RecoveryGuideDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String platform, @JsonKey(name: 'category_slug')  String categorySlug, @JsonKey(name: 'category_name')  String categoryName,  String title,  String summary,  String disclaimer,  String difficulty, @JsonKey(name: 'estimated_read_minutes')  int estimatedReadMinutes, @JsonKey(name: 'is_featured')  bool isFeatured, @JsonKey(name: 'cover_image_ref')  String? coverImageRef, @JsonKey(name: 'steps_json')  List<GuideStepDto> stepsJson, @JsonKey(name: 'warnings_json')  List<String> warningsJson, @JsonKey(name: 'prerequisites_json')  List<String> prerequisitesJson, @JsonKey(name: 'related_slugs_json')  List<String> relatedSlugsJson, @JsonKey(name: 'android_min_sdk')  int androidMinSdk, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'requested_language')  String requestedLanguage, @JsonKey(name: 'actual_language')  String actualLanguage, @JsonKey(name: 'is_fallback_language')  bool isFallbackLanguage, @JsonKey(name: 'available_languages')  List<String> availableLanguages, @JsonKey(name: 'updated_at')  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecoveryGuideDto() when $default != null:
return $default(_that.id,_that.slug,_that.platform,_that.categorySlug,_that.categoryName,_that.title,_that.summary,_that.disclaimer,_that.difficulty,_that.estimatedReadMinutes,_that.isFeatured,_that.coverImageRef,_that.stepsJson,_that.warningsJson,_that.prerequisitesJson,_that.relatedSlugsJson,_that.androidMinSdk,_that.sortOrder,_that.requestedLanguage,_that.actualLanguage,_that.isFallbackLanguage,_that.availableLanguages,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String platform, @JsonKey(name: 'category_slug')  String categorySlug, @JsonKey(name: 'category_name')  String categoryName,  String title,  String summary,  String disclaimer,  String difficulty, @JsonKey(name: 'estimated_read_minutes')  int estimatedReadMinutes, @JsonKey(name: 'is_featured')  bool isFeatured, @JsonKey(name: 'cover_image_ref')  String? coverImageRef, @JsonKey(name: 'steps_json')  List<GuideStepDto> stepsJson, @JsonKey(name: 'warnings_json')  List<String> warningsJson, @JsonKey(name: 'prerequisites_json')  List<String> prerequisitesJson, @JsonKey(name: 'related_slugs_json')  List<String> relatedSlugsJson, @JsonKey(name: 'android_min_sdk')  int androidMinSdk, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'requested_language')  String requestedLanguage, @JsonKey(name: 'actual_language')  String actualLanguage, @JsonKey(name: 'is_fallback_language')  bool isFallbackLanguage, @JsonKey(name: 'available_languages')  List<String> availableLanguages, @JsonKey(name: 'updated_at')  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _RecoveryGuideDto():
return $default(_that.id,_that.slug,_that.platform,_that.categorySlug,_that.categoryName,_that.title,_that.summary,_that.disclaimer,_that.difficulty,_that.estimatedReadMinutes,_that.isFeatured,_that.coverImageRef,_that.stepsJson,_that.warningsJson,_that.prerequisitesJson,_that.relatedSlugsJson,_that.androidMinSdk,_that.sortOrder,_that.requestedLanguage,_that.actualLanguage,_that.isFallbackLanguage,_that.availableLanguages,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String platform, @JsonKey(name: 'category_slug')  String categorySlug, @JsonKey(name: 'category_name')  String categoryName,  String title,  String summary,  String disclaimer,  String difficulty, @JsonKey(name: 'estimated_read_minutes')  int estimatedReadMinutes, @JsonKey(name: 'is_featured')  bool isFeatured, @JsonKey(name: 'cover_image_ref')  String? coverImageRef, @JsonKey(name: 'steps_json')  List<GuideStepDto> stepsJson, @JsonKey(name: 'warnings_json')  List<String> warningsJson, @JsonKey(name: 'prerequisites_json')  List<String> prerequisitesJson, @JsonKey(name: 'related_slugs_json')  List<String> relatedSlugsJson, @JsonKey(name: 'android_min_sdk')  int androidMinSdk, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'requested_language')  String requestedLanguage, @JsonKey(name: 'actual_language')  String actualLanguage, @JsonKey(name: 'is_fallback_language')  bool isFallbackLanguage, @JsonKey(name: 'available_languages')  List<String> availableLanguages, @JsonKey(name: 'updated_at')  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _RecoveryGuideDto() when $default != null:
return $default(_that.id,_that.slug,_that.platform,_that.categorySlug,_that.categoryName,_that.title,_that.summary,_that.disclaimer,_that.difficulty,_that.estimatedReadMinutes,_that.isFeatured,_that.coverImageRef,_that.stepsJson,_that.warningsJson,_that.prerequisitesJson,_that.relatedSlugsJson,_that.androidMinSdk,_that.sortOrder,_that.requestedLanguage,_that.actualLanguage,_that.isFallbackLanguage,_that.availableLanguages,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecoveryGuideDto implements RecoveryGuideDto {
  const _RecoveryGuideDto({required this.id, required this.slug, required this.platform, @JsonKey(name: 'category_slug') this.categorySlug = 'android-data-recovery', @JsonKey(name: 'category_name') this.categoryName = 'Android Data Recovery', required this.title, required this.summary, required this.disclaimer, this.difficulty = 'beginner', @JsonKey(name: 'estimated_read_minutes') this.estimatedReadMinutes = 4, @JsonKey(name: 'is_featured') this.isFeatured = false, @JsonKey(name: 'cover_image_ref') this.coverImageRef, @JsonKey(name: 'steps_json') required  List<GuideStepDto> stepsJson, @JsonKey(name: 'warnings_json')  List<String> warningsJson = const <String>[], @JsonKey(name: 'prerequisites_json')  List<String> prerequisitesJson = const <String>[], @JsonKey(name: 'related_slugs_json')  List<String> relatedSlugsJson = const <String>[], @JsonKey(name: 'android_min_sdk') required this.androidMinSdk, @JsonKey(name: 'sort_order') required this.sortOrder, @JsonKey(name: 'requested_language') this.requestedLanguage = 'en', @JsonKey(name: 'actual_language') this.actualLanguage = 'en', @JsonKey(name: 'is_fallback_language') this.isFallbackLanguage = false, @JsonKey(name: 'available_languages')  List<String> availableLanguages = const <String>['en'], @JsonKey(name: 'updated_at') required this.updatedAt}): _stepsJson = stepsJson,_warningsJson = warningsJson,_prerequisitesJson = prerequisitesJson,_relatedSlugsJson = relatedSlugsJson,_availableLanguages = availableLanguages;
  factory _RecoveryGuideDto.fromJson(Map<String, dynamic> json) => _$RecoveryGuideDtoFromJson(json);

@override final  String id;
@override final  String slug;
@override final  String platform;
@override@JsonKey(name: 'category_slug') final  String categorySlug;
@override@JsonKey(name: 'category_name') final  String categoryName;
@override final  String title;
@override final  String summary;
@override final  String disclaimer;
@override@JsonKey() final  String difficulty;
@override@JsonKey(name: 'estimated_read_minutes') final  int estimatedReadMinutes;
@override@JsonKey(name: 'is_featured') final  bool isFeatured;
@override@JsonKey(name: 'cover_image_ref') final  String? coverImageRef;
 final  List<GuideStepDto> _stepsJson;
@override@JsonKey(name: 'steps_json') List<GuideStepDto> get stepsJson {
  if (_stepsJson is EqualUnmodifiableListView) return _stepsJson;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stepsJson);
}

 final  List<String> _warningsJson;
@override@JsonKey(name: 'warnings_json') List<String> get warningsJson {
  if (_warningsJson is EqualUnmodifiableListView) return _warningsJson;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_warningsJson);
}

 final  List<String> _prerequisitesJson;
@override@JsonKey(name: 'prerequisites_json') List<String> get prerequisitesJson {
  if (_prerequisitesJson is EqualUnmodifiableListView) return _prerequisitesJson;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_prerequisitesJson);
}

 final  List<String> _relatedSlugsJson;
@override@JsonKey(name: 'related_slugs_json') List<String> get relatedSlugsJson {
  if (_relatedSlugsJson is EqualUnmodifiableListView) return _relatedSlugsJson;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_relatedSlugsJson);
}

@override@JsonKey(name: 'android_min_sdk') final  int androidMinSdk;
@override@JsonKey(name: 'sort_order') final  int sortOrder;
@override@JsonKey(name: 'requested_language') final  String requestedLanguage;
@override@JsonKey(name: 'actual_language') final  String actualLanguage;
@override@JsonKey(name: 'is_fallback_language') final  bool isFallbackLanguage;
 final  List<String> _availableLanguages;
@override@JsonKey(name: 'available_languages') List<String> get availableLanguages {
  if (_availableLanguages is EqualUnmodifiableListView) return _availableLanguages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_availableLanguages);
}

@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;

/// Create a copy of RecoveryGuideDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecoveryGuideDtoCopyWith<_RecoveryGuideDto> get copyWith => __$RecoveryGuideDtoCopyWithImpl<_RecoveryGuideDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecoveryGuideDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecoveryGuideDto&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.categorySlug, categorySlug) || other.categorySlug == categorySlug)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.title, title) || other.title == title)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.disclaimer, disclaimer) || other.disclaimer == disclaimer)&&(identical(other.difficulty, difficulty) || other.difficulty == difficulty)&&(identical(other.estimatedReadMinutes, estimatedReadMinutes) || other.estimatedReadMinutes == estimatedReadMinutes)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.coverImageRef, coverImageRef) || other.coverImageRef == coverImageRef)&&const DeepCollectionEquality().equals(other._stepsJson, _stepsJson)&&const DeepCollectionEquality().equals(other._warningsJson, _warningsJson)&&const DeepCollectionEquality().equals(other._prerequisitesJson, _prerequisitesJson)&&const DeepCollectionEquality().equals(other._relatedSlugsJson, _relatedSlugsJson)&&(identical(other.androidMinSdk, androidMinSdk) || other.androidMinSdk == androidMinSdk)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.requestedLanguage, requestedLanguage) || other.requestedLanguage == requestedLanguage)&&(identical(other.actualLanguage, actualLanguage) || other.actualLanguage == actualLanguage)&&(identical(other.isFallbackLanguage, isFallbackLanguage) || other.isFallbackLanguage == isFallbackLanguage)&&const DeepCollectionEquality().equals(other._availableLanguages, _availableLanguages)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,slug,platform,categorySlug,categoryName,title,summary,disclaimer,difficulty,estimatedReadMinutes,isFeatured,coverImageRef,const DeepCollectionEquality().hash(_stepsJson),const DeepCollectionEquality().hash(_warningsJson),const DeepCollectionEquality().hash(_prerequisitesJson),const DeepCollectionEquality().hash(_relatedSlugsJson),androidMinSdk,sortOrder,requestedLanguage,actualLanguage,isFallbackLanguage,const DeepCollectionEquality().hash(_availableLanguages),updatedAt]);

@override
String toString() {
  return 'RecoveryGuideDto(id: $id, slug: $slug, platform: $platform, categorySlug: $categorySlug, categoryName: $categoryName, title: $title, summary: $summary, disclaimer: $disclaimer, difficulty: $difficulty, estimatedReadMinutes: $estimatedReadMinutes, isFeatured: $isFeatured, coverImageRef: $coverImageRef, stepsJson: $stepsJson, warningsJson: $warningsJson, prerequisitesJson: $prerequisitesJson, relatedSlugsJson: $relatedSlugsJson, androidMinSdk: $androidMinSdk, sortOrder: $sortOrder, requestedLanguage: $requestedLanguage, actualLanguage: $actualLanguage, isFallbackLanguage: $isFallbackLanguage, availableLanguages: $availableLanguages, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$RecoveryGuideDtoCopyWith<$Res> implements $RecoveryGuideDtoCopyWith<$Res> {
  factory _$RecoveryGuideDtoCopyWith(_RecoveryGuideDto value, $Res Function(_RecoveryGuideDto) _then) = __$RecoveryGuideDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String platform,@JsonKey(name: 'category_slug') String categorySlug,@JsonKey(name: 'category_name') String categoryName, String title, String summary, String disclaimer, String difficulty,@JsonKey(name: 'estimated_read_minutes') int estimatedReadMinutes,@JsonKey(name: 'is_featured') bool isFeatured,@JsonKey(name: 'cover_image_ref') String? coverImageRef,@JsonKey(name: 'steps_json') List<GuideStepDto> stepsJson,@JsonKey(name: 'warnings_json') List<String> warningsJson,@JsonKey(name: 'prerequisites_json') List<String> prerequisitesJson,@JsonKey(name: 'related_slugs_json') List<String> relatedSlugsJson,@JsonKey(name: 'android_min_sdk') int androidMinSdk,@JsonKey(name: 'sort_order') int sortOrder,@JsonKey(name: 'requested_language') String requestedLanguage,@JsonKey(name: 'actual_language') String actualLanguage,@JsonKey(name: 'is_fallback_language') bool isFallbackLanguage,@JsonKey(name: 'available_languages') List<String> availableLanguages,@JsonKey(name: 'updated_at') DateTime updatedAt
});




}
/// @nodoc
class __$RecoveryGuideDtoCopyWithImpl<$Res>
    implements _$RecoveryGuideDtoCopyWith<$Res> {
  __$RecoveryGuideDtoCopyWithImpl(this._self, this._then);

  final _RecoveryGuideDto _self;
  final $Res Function(_RecoveryGuideDto) _then;

/// Create a copy of RecoveryGuideDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? platform = null,Object? categorySlug = null,Object? categoryName = null,Object? title = null,Object? summary = null,Object? disclaimer = null,Object? difficulty = null,Object? estimatedReadMinutes = null,Object? isFeatured = null,Object? coverImageRef = freezed,Object? stepsJson = null,Object? warningsJson = null,Object? prerequisitesJson = null,Object? relatedSlugsJson = null,Object? androidMinSdk = null,Object? sortOrder = null,Object? requestedLanguage = null,Object? actualLanguage = null,Object? isFallbackLanguage = null,Object? availableLanguages = null,Object? updatedAt = null,}) {
  return _then(_RecoveryGuideDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as String,categorySlug: null == categorySlug ? _self.categorySlug : categorySlug // ignore: cast_nullable_to_non_nullable
as String,categoryName: null == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,disclaimer: null == disclaimer ? _self.disclaimer : disclaimer // ignore: cast_nullable_to_non_nullable
as String,difficulty: null == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as String,estimatedReadMinutes: null == estimatedReadMinutes ? _self.estimatedReadMinutes : estimatedReadMinutes // ignore: cast_nullable_to_non_nullable
as int,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,coverImageRef: freezed == coverImageRef ? _self.coverImageRef : coverImageRef // ignore: cast_nullable_to_non_nullable
as String?,stepsJson: null == stepsJson ? _self._stepsJson : stepsJson // ignore: cast_nullable_to_non_nullable
as List<GuideStepDto>,warningsJson: null == warningsJson ? _self._warningsJson : warningsJson // ignore: cast_nullable_to_non_nullable
as List<String>,prerequisitesJson: null == prerequisitesJson ? _self._prerequisitesJson : prerequisitesJson // ignore: cast_nullable_to_non_nullable
as List<String>,relatedSlugsJson: null == relatedSlugsJson ? _self._relatedSlugsJson : relatedSlugsJson // ignore: cast_nullable_to_non_nullable
as List<String>,androidMinSdk: null == androidMinSdk ? _self.androidMinSdk : androidMinSdk // ignore: cast_nullable_to_non_nullable
as int,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,requestedLanguage: null == requestedLanguage ? _self.requestedLanguage : requestedLanguage // ignore: cast_nullable_to_non_nullable
as String,actualLanguage: null == actualLanguage ? _self.actualLanguage : actualLanguage // ignore: cast_nullable_to_non_nullable
as String,isFallbackLanguage: null == isFallbackLanguage ? _self.isFallbackLanguage : isFallbackLanguage // ignore: cast_nullable_to_non_nullable
as bool,availableLanguages: null == availableLanguages ? _self._availableLanguages : availableLanguages // ignore: cast_nullable_to_non_nullable
as List<String>,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
