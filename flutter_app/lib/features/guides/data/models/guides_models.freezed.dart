// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'guides_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GuideCategoryDto {

 String get slug; String get name;@JsonKey(name: 'guide_count') int get guideCount;
/// Create a copy of GuideCategoryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuideCategoryDtoCopyWith<GuideCategoryDto> get copyWith => _$GuideCategoryDtoCopyWithImpl<GuideCategoryDto>(this as GuideCategoryDto, _$identity);

  /// Serializes this GuideCategoryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GuideCategoryDto&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.guideCount, guideCount) || other.guideCount == guideCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,slug,name,guideCount);

@override
String toString() {
  return 'GuideCategoryDto(slug: $slug, name: $name, guideCount: $guideCount)';
}


}

/// @nodoc
abstract mixin class $GuideCategoryDtoCopyWith<$Res>  {
  factory $GuideCategoryDtoCopyWith(GuideCategoryDto value, $Res Function(GuideCategoryDto) _then) = _$GuideCategoryDtoCopyWithImpl;
@useResult
$Res call({
 String slug, String name,@JsonKey(name: 'guide_count') int guideCount
});




}
/// @nodoc
class _$GuideCategoryDtoCopyWithImpl<$Res>
    implements $GuideCategoryDtoCopyWith<$Res> {
  _$GuideCategoryDtoCopyWithImpl(this._self, this._then);

  final GuideCategoryDto _self;
  final $Res Function(GuideCategoryDto) _then;

/// Create a copy of GuideCategoryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? slug = null,Object? name = null,Object? guideCount = null,}) {
  return _then(GuideCategoryDto(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,guideCount: null == guideCount ? _self.guideCount : guideCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [GuideCategoryDto].
extension GuideCategoryDtoPatterns on GuideCategoryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GuideCategoryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GuideCategoryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GuideCategoryDto value)  $default,){
final _that = this;
switch (_that) {
case _GuideCategoryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GuideCategoryDto value)?  $default,){
final _that = this;
switch (_that) {
case _GuideCategoryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String slug,  String name, @JsonKey(name: 'guide_count')  int guideCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GuideCategoryDto() when $default != null:
return $default(_that.slug,_that.name,_that.guideCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String slug,  String name, @JsonKey(name: 'guide_count')  int guideCount)  $default,) {final _that = this;
switch (_that) {
case _GuideCategoryDto():
return $default(_that.slug,_that.name,_that.guideCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String slug,  String name, @JsonKey(name: 'guide_count')  int guideCount)?  $default,) {final _that = this;
switch (_that) {
case _GuideCategoryDto() when $default != null:
return $default(_that.slug,_that.name,_that.guideCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GuideCategoryDto implements GuideCategoryDto {
  const _GuideCategoryDto({required this.slug, required this.name, @JsonKey(name: 'guide_count') required this.guideCount});
  factory _GuideCategoryDto.fromJson(Map<String, dynamic> json) => _$GuideCategoryDtoFromJson(json);

@override final  String slug;
@override final  String name;
@override@JsonKey(name: 'guide_count') final  int guideCount;

/// Create a copy of GuideCategoryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GuideCategoryDtoCopyWith<_GuideCategoryDto> get copyWith => __$GuideCategoryDtoCopyWithImpl<_GuideCategoryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GuideCategoryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GuideCategoryDto&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.guideCount, guideCount) || other.guideCount == guideCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,slug,name,guideCount);

@override
String toString() {
  return 'GuideCategoryDto(slug: $slug, name: $name, guideCount: $guideCount)';
}


}

/// @nodoc
abstract mixin class _$GuideCategoryDtoCopyWith<$Res> implements $GuideCategoryDtoCopyWith<$Res> {
  factory _$GuideCategoryDtoCopyWith(_GuideCategoryDto value, $Res Function(_GuideCategoryDto) _then) = __$GuideCategoryDtoCopyWithImpl;
@override @useResult
$Res call({
 String slug, String name,@JsonKey(name: 'guide_count') int guideCount
});




}
/// @nodoc
class __$GuideCategoryDtoCopyWithImpl<$Res>
    implements _$GuideCategoryDtoCopyWith<$Res> {
  __$GuideCategoryDtoCopyWithImpl(this._self, this._then);

  final _GuideCategoryDto _self;
  final $Res Function(_GuideCategoryDto) _then;

/// Create a copy of GuideCategoryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? slug = null,Object? name = null,Object? guideCount = null,}) {
  return _then(_GuideCategoryDto(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,guideCount: null == guideCount ? _self.guideCount : guideCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$GuideBookmarkDto {

 String get id;@JsonKey(name: 'guide_slug') String get guideSlug;@JsonKey(name: 'created_at') DateTime get createdAt;
/// Create a copy of GuideBookmarkDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuideBookmarkDtoCopyWith<GuideBookmarkDto> get copyWith => _$GuideBookmarkDtoCopyWithImpl<GuideBookmarkDto>(this as GuideBookmarkDto, _$identity);

  /// Serializes this GuideBookmarkDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GuideBookmarkDto&&(identical(other.id, id) || other.id == id)&&(identical(other.guideSlug, guideSlug) || other.guideSlug == guideSlug)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,guideSlug,createdAt);

@override
String toString() {
  return 'GuideBookmarkDto(id: $id, guideSlug: $guideSlug, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $GuideBookmarkDtoCopyWith<$Res>  {
  factory $GuideBookmarkDtoCopyWith(GuideBookmarkDto value, $Res Function(GuideBookmarkDto) _then) = _$GuideBookmarkDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'guide_slug') String guideSlug,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class _$GuideBookmarkDtoCopyWithImpl<$Res>
    implements $GuideBookmarkDtoCopyWith<$Res> {
  _$GuideBookmarkDtoCopyWithImpl(this._self, this._then);

  final GuideBookmarkDto _self;
  final $Res Function(GuideBookmarkDto) _then;

/// Create a copy of GuideBookmarkDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? guideSlug = null,Object? createdAt = null,}) {
  return _then(GuideBookmarkDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,guideSlug: null == guideSlug ? _self.guideSlug : guideSlug // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [GuideBookmarkDto].
extension GuideBookmarkDtoPatterns on GuideBookmarkDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GuideBookmarkDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GuideBookmarkDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GuideBookmarkDto value)  $default,){
final _that = this;
switch (_that) {
case _GuideBookmarkDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GuideBookmarkDto value)?  $default,){
final _that = this;
switch (_that) {
case _GuideBookmarkDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'guide_slug')  String guideSlug, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GuideBookmarkDto() when $default != null:
return $default(_that.id,_that.guideSlug,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'guide_slug')  String guideSlug, @JsonKey(name: 'created_at')  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _GuideBookmarkDto():
return $default(_that.id,_that.guideSlug,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'guide_slug')  String guideSlug, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _GuideBookmarkDto() when $default != null:
return $default(_that.id,_that.guideSlug,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GuideBookmarkDto implements GuideBookmarkDto {
  const _GuideBookmarkDto({required this.id, @JsonKey(name: 'guide_slug') required this.guideSlug, @JsonKey(name: 'created_at') required this.createdAt});
  factory _GuideBookmarkDto.fromJson(Map<String, dynamic> json) => _$GuideBookmarkDtoFromJson(json);

@override final  String id;
@override@JsonKey(name: 'guide_slug') final  String guideSlug;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;

/// Create a copy of GuideBookmarkDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GuideBookmarkDtoCopyWith<_GuideBookmarkDto> get copyWith => __$GuideBookmarkDtoCopyWithImpl<_GuideBookmarkDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GuideBookmarkDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GuideBookmarkDto&&(identical(other.id, id) || other.id == id)&&(identical(other.guideSlug, guideSlug) || other.guideSlug == guideSlug)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,guideSlug,createdAt);

@override
String toString() {
  return 'GuideBookmarkDto(id: $id, guideSlug: $guideSlug, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$GuideBookmarkDtoCopyWith<$Res> implements $GuideBookmarkDtoCopyWith<$Res> {
  factory _$GuideBookmarkDtoCopyWith(_GuideBookmarkDto value, $Res Function(_GuideBookmarkDto) _then) = __$GuideBookmarkDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'guide_slug') String guideSlug,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class __$GuideBookmarkDtoCopyWithImpl<$Res>
    implements _$GuideBookmarkDtoCopyWith<$Res> {
  __$GuideBookmarkDtoCopyWithImpl(this._self, this._then);

  final _GuideBookmarkDto _self;
  final $Res Function(_GuideBookmarkDto) _then;

/// Create a copy of GuideBookmarkDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? guideSlug = null,Object? createdAt = null,}) {
  return _then(_GuideBookmarkDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,guideSlug: null == guideSlug ? _self.guideSlug : guideSlug // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$GuideProgressDto {

@JsonKey(name: 'guide_slug') String get guideSlug;@JsonKey(name: 'completed_steps') List<int> get completedSteps;@JsonKey(name: 'updated_at') DateTime get updatedAt;
/// Create a copy of GuideProgressDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuideProgressDtoCopyWith<GuideProgressDto> get copyWith => _$GuideProgressDtoCopyWithImpl<GuideProgressDto>(this as GuideProgressDto, _$identity);

  /// Serializes this GuideProgressDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GuideProgressDto&&(identical(other.guideSlug, guideSlug) || other.guideSlug == guideSlug)&&const DeepCollectionEquality().equals(other.completedSteps, completedSteps)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,guideSlug,const DeepCollectionEquality().hash(completedSteps),updatedAt);

@override
String toString() {
  return 'GuideProgressDto(guideSlug: $guideSlug, completedSteps: $completedSteps, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $GuideProgressDtoCopyWith<$Res>  {
  factory $GuideProgressDtoCopyWith(GuideProgressDto value, $Res Function(GuideProgressDto) _then) = _$GuideProgressDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'guide_slug') String guideSlug,@JsonKey(name: 'completed_steps') List<int> completedSteps,@JsonKey(name: 'updated_at') DateTime updatedAt
});




}
/// @nodoc
class _$GuideProgressDtoCopyWithImpl<$Res>
    implements $GuideProgressDtoCopyWith<$Res> {
  _$GuideProgressDtoCopyWithImpl(this._self, this._then);

  final GuideProgressDto _self;
  final $Res Function(GuideProgressDto) _then;

/// Create a copy of GuideProgressDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? guideSlug = null,Object? completedSteps = null,Object? updatedAt = null,}) {
  return _then(GuideProgressDto(
guideSlug: null == guideSlug ? _self.guideSlug : guideSlug // ignore: cast_nullable_to_non_nullable
as String,completedSteps: null == completedSteps ? _self.completedSteps : completedSteps // ignore: cast_nullable_to_non_nullable
as List<int>,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [GuideProgressDto].
extension GuideProgressDtoPatterns on GuideProgressDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GuideProgressDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GuideProgressDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GuideProgressDto value)  $default,){
final _that = this;
switch (_that) {
case _GuideProgressDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GuideProgressDto value)?  $default,){
final _that = this;
switch (_that) {
case _GuideProgressDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'guide_slug')  String guideSlug, @JsonKey(name: 'completed_steps')  List<int> completedSteps, @JsonKey(name: 'updated_at')  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GuideProgressDto() when $default != null:
return $default(_that.guideSlug,_that.completedSteps,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'guide_slug')  String guideSlug, @JsonKey(name: 'completed_steps')  List<int> completedSteps, @JsonKey(name: 'updated_at')  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _GuideProgressDto():
return $default(_that.guideSlug,_that.completedSteps,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'guide_slug')  String guideSlug, @JsonKey(name: 'completed_steps')  List<int> completedSteps, @JsonKey(name: 'updated_at')  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _GuideProgressDto() when $default != null:
return $default(_that.guideSlug,_that.completedSteps,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GuideProgressDto implements GuideProgressDto {
  const _GuideProgressDto({@JsonKey(name: 'guide_slug') required this.guideSlug, @JsonKey(name: 'completed_steps') required  List<int> completedSteps, @JsonKey(name: 'updated_at') required this.updatedAt}): _completedSteps = completedSteps;
  factory _GuideProgressDto.fromJson(Map<String, dynamic> json) => _$GuideProgressDtoFromJson(json);

@override@JsonKey(name: 'guide_slug') final  String guideSlug;
 final  List<int> _completedSteps;
@override@JsonKey(name: 'completed_steps') List<int> get completedSteps {
  if (_completedSteps is EqualUnmodifiableListView) return _completedSteps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_completedSteps);
}

@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;

/// Create a copy of GuideProgressDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GuideProgressDtoCopyWith<_GuideProgressDto> get copyWith => __$GuideProgressDtoCopyWithImpl<_GuideProgressDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GuideProgressDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GuideProgressDto&&(identical(other.guideSlug, guideSlug) || other.guideSlug == guideSlug)&&const DeepCollectionEquality().equals(other._completedSteps, _completedSteps)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,guideSlug,const DeepCollectionEquality().hash(_completedSteps),updatedAt);

@override
String toString() {
  return 'GuideProgressDto(guideSlug: $guideSlug, completedSteps: $completedSteps, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$GuideProgressDtoCopyWith<$Res> implements $GuideProgressDtoCopyWith<$Res> {
  factory _$GuideProgressDtoCopyWith(_GuideProgressDto value, $Res Function(_GuideProgressDto) _then) = __$GuideProgressDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'guide_slug') String guideSlug,@JsonKey(name: 'completed_steps') List<int> completedSteps,@JsonKey(name: 'updated_at') DateTime updatedAt
});




}
/// @nodoc
class __$GuideProgressDtoCopyWithImpl<$Res>
    implements _$GuideProgressDtoCopyWith<$Res> {
  __$GuideProgressDtoCopyWithImpl(this._self, this._then);

  final _GuideProgressDto _self;
  final $Res Function(_GuideProgressDto) _then;

/// Create a copy of GuideProgressDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? guideSlug = null,Object? completedSteps = null,Object? updatedAt = null,}) {
  return _then(_GuideProgressDto(
guideSlug: null == guideSlug ? _self.guideSlug : guideSlug // ignore: cast_nullable_to_non_nullable
as String,completedSteps: null == completedSteps ? _self._completedSteps : completedSteps // ignore: cast_nullable_to_non_nullable
as List<int>,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$GuideProgressUpdateRequestDto {

@JsonKey(name: 'completed_steps') List<int> get completedSteps;
/// Create a copy of GuideProgressUpdateRequestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuideProgressUpdateRequestDtoCopyWith<GuideProgressUpdateRequestDto> get copyWith => _$GuideProgressUpdateRequestDtoCopyWithImpl<GuideProgressUpdateRequestDto>(this as GuideProgressUpdateRequestDto, _$identity);

  /// Serializes this GuideProgressUpdateRequestDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GuideProgressUpdateRequestDto&&const DeepCollectionEquality().equals(other.completedSteps, completedSteps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(completedSteps));

@override
String toString() {
  return 'GuideProgressUpdateRequestDto(completedSteps: $completedSteps)';
}


}

/// @nodoc
abstract mixin class $GuideProgressUpdateRequestDtoCopyWith<$Res>  {
  factory $GuideProgressUpdateRequestDtoCopyWith(GuideProgressUpdateRequestDto value, $Res Function(GuideProgressUpdateRequestDto) _then) = _$GuideProgressUpdateRequestDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'completed_steps') List<int> completedSteps
});




}
/// @nodoc
class _$GuideProgressUpdateRequestDtoCopyWithImpl<$Res>
    implements $GuideProgressUpdateRequestDtoCopyWith<$Res> {
  _$GuideProgressUpdateRequestDtoCopyWithImpl(this._self, this._then);

  final GuideProgressUpdateRequestDto _self;
  final $Res Function(GuideProgressUpdateRequestDto) _then;

/// Create a copy of GuideProgressUpdateRequestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? completedSteps = null,}) {
  return _then(GuideProgressUpdateRequestDto(
completedSteps: null == completedSteps ? _self.completedSteps : completedSteps // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

}


/// Adds pattern-matching-related methods to [GuideProgressUpdateRequestDto].
extension GuideProgressUpdateRequestDtoPatterns on GuideProgressUpdateRequestDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GuideProgressUpdateRequestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GuideProgressUpdateRequestDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GuideProgressUpdateRequestDto value)  $default,){
final _that = this;
switch (_that) {
case _GuideProgressUpdateRequestDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GuideProgressUpdateRequestDto value)?  $default,){
final _that = this;
switch (_that) {
case _GuideProgressUpdateRequestDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'completed_steps')  List<int> completedSteps)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GuideProgressUpdateRequestDto() when $default != null:
return $default(_that.completedSteps);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'completed_steps')  List<int> completedSteps)  $default,) {final _that = this;
switch (_that) {
case _GuideProgressUpdateRequestDto():
return $default(_that.completedSteps);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'completed_steps')  List<int> completedSteps)?  $default,) {final _that = this;
switch (_that) {
case _GuideProgressUpdateRequestDto() when $default != null:
return $default(_that.completedSteps);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GuideProgressUpdateRequestDto implements GuideProgressUpdateRequestDto {
  const _GuideProgressUpdateRequestDto({@JsonKey(name: 'completed_steps') required  List<int> completedSteps}): _completedSteps = completedSteps;
  factory _GuideProgressUpdateRequestDto.fromJson(Map<String, dynamic> json) => _$GuideProgressUpdateRequestDtoFromJson(json);

 final  List<int> _completedSteps;
@override@JsonKey(name: 'completed_steps') List<int> get completedSteps {
  if (_completedSteps is EqualUnmodifiableListView) return _completedSteps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_completedSteps);
}


/// Create a copy of GuideProgressUpdateRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GuideProgressUpdateRequestDtoCopyWith<_GuideProgressUpdateRequestDto> get copyWith => __$GuideProgressUpdateRequestDtoCopyWithImpl<_GuideProgressUpdateRequestDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GuideProgressUpdateRequestDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GuideProgressUpdateRequestDto&&const DeepCollectionEquality().equals(other._completedSteps, _completedSteps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_completedSteps));

@override
String toString() {
  return 'GuideProgressUpdateRequestDto(completedSteps: $completedSteps)';
}


}

/// @nodoc
abstract mixin class _$GuideProgressUpdateRequestDtoCopyWith<$Res> implements $GuideProgressUpdateRequestDtoCopyWith<$Res> {
  factory _$GuideProgressUpdateRequestDtoCopyWith(_GuideProgressUpdateRequestDto value, $Res Function(_GuideProgressUpdateRequestDto) _then) = __$GuideProgressUpdateRequestDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'completed_steps') List<int> completedSteps
});




}
/// @nodoc
class __$GuideProgressUpdateRequestDtoCopyWithImpl<$Res>
    implements _$GuideProgressUpdateRequestDtoCopyWith<$Res> {
  __$GuideProgressUpdateRequestDtoCopyWithImpl(this._self, this._then);

  final _GuideProgressUpdateRequestDto _self;
  final $Res Function(_GuideProgressUpdateRequestDto) _then;

/// Create a copy of GuideProgressUpdateRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? completedSteps = null,}) {
  return _then(_GuideProgressUpdateRequestDto(
completedSteps: null == completedSteps ? _self._completedSteps : completedSteps // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}

// dart format on
