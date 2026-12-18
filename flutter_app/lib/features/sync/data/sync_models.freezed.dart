// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FavoriteUpsertDto {

@JsonKey(name: 'target_type') String get targetType;@JsonKey(name: 'target_id') String get targetId; String get label;
/// Create a copy of FavoriteUpsertDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoriteUpsertDtoCopyWith<FavoriteUpsertDto> get copyWith => _$FavoriteUpsertDtoCopyWithImpl<FavoriteUpsertDto>(this as FavoriteUpsertDto, _$identity);

  /// Serializes this FavoriteUpsertDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoriteUpsertDto&&(identical(other.targetType, targetType) || other.targetType == targetType)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.label, label) || other.label == label));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,targetType,targetId,label);

@override
String toString() {
  return 'FavoriteUpsertDto(targetType: $targetType, targetId: $targetId, label: $label)';
}


}

/// @nodoc
abstract mixin class $FavoriteUpsertDtoCopyWith<$Res>  {
  factory $FavoriteUpsertDtoCopyWith(FavoriteUpsertDto value, $Res Function(FavoriteUpsertDto) _then) = _$FavoriteUpsertDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'target_type') String targetType,@JsonKey(name: 'target_id') String targetId, String label
});




}
/// @nodoc
class _$FavoriteUpsertDtoCopyWithImpl<$Res>
    implements $FavoriteUpsertDtoCopyWith<$Res> {
  _$FavoriteUpsertDtoCopyWithImpl(this._self, this._then);

  final FavoriteUpsertDto _self;
  final $Res Function(FavoriteUpsertDto) _then;

/// Create a copy of FavoriteUpsertDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? targetType = null,Object? targetId = null,Object? label = null,}) {
  return _then(FavoriteUpsertDto(
targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as String,targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FavoriteUpsertDto].
extension FavoriteUpsertDtoPatterns on FavoriteUpsertDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FavoriteUpsertDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FavoriteUpsertDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FavoriteUpsertDto value)  $default,){
final _that = this;
switch (_that) {
case _FavoriteUpsertDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FavoriteUpsertDto value)?  $default,){
final _that = this;
switch (_that) {
case _FavoriteUpsertDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'target_type')  String targetType, @JsonKey(name: 'target_id')  String targetId,  String label)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FavoriteUpsertDto() when $default != null:
return $default(_that.targetType,_that.targetId,_that.label);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'target_type')  String targetType, @JsonKey(name: 'target_id')  String targetId,  String label)  $default,) {final _that = this;
switch (_that) {
case _FavoriteUpsertDto():
return $default(_that.targetType,_that.targetId,_that.label);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'target_type')  String targetType, @JsonKey(name: 'target_id')  String targetId,  String label)?  $default,) {final _that = this;
switch (_that) {
case _FavoriteUpsertDto() when $default != null:
return $default(_that.targetType,_that.targetId,_that.label);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FavoriteUpsertDto implements FavoriteUpsertDto {
  const _FavoriteUpsertDto({@JsonKey(name: 'target_type') required this.targetType, @JsonKey(name: 'target_id') required this.targetId, this.label = ''});
  factory _FavoriteUpsertDto.fromJson(Map<String, dynamic> json) => _$FavoriteUpsertDtoFromJson(json);

@override@JsonKey(name: 'target_type') final  String targetType;
@override@JsonKey(name: 'target_id') final  String targetId;
@override@JsonKey() final  String label;

/// Create a copy of FavoriteUpsertDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoriteUpsertDtoCopyWith<_FavoriteUpsertDto> get copyWith => __$FavoriteUpsertDtoCopyWithImpl<_FavoriteUpsertDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FavoriteUpsertDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoriteUpsertDto&&(identical(other.targetType, targetType) || other.targetType == targetType)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.label, label) || other.label == label));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,targetType,targetId,label);

@override
String toString() {
  return 'FavoriteUpsertDto(targetType: $targetType, targetId: $targetId, label: $label)';
}


}

/// @nodoc
abstract mixin class _$FavoriteUpsertDtoCopyWith<$Res> implements $FavoriteUpsertDtoCopyWith<$Res> {
  factory _$FavoriteUpsertDtoCopyWith(_FavoriteUpsertDto value, $Res Function(_FavoriteUpsertDto) _then) = __$FavoriteUpsertDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'target_type') String targetType,@JsonKey(name: 'target_id') String targetId, String label
});




}
/// @nodoc
class __$FavoriteUpsertDtoCopyWithImpl<$Res>
    implements _$FavoriteUpsertDtoCopyWith<$Res> {
  __$FavoriteUpsertDtoCopyWithImpl(this._self, this._then);

  final _FavoriteUpsertDto _self;
  final $Res Function(_FavoriteUpsertDto) _then;

/// Create a copy of FavoriteUpsertDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? targetType = null,Object? targetId = null,Object? label = null,}) {
  return _then(_FavoriteUpsertDto(
targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as String,targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$FavoriteOutDto {

 String get id;@JsonKey(name: 'target_type') String get targetType;@JsonKey(name: 'target_id') String get targetId; String get label;@JsonKey(name: 'created_at') DateTime get createdAt;
/// Create a copy of FavoriteOutDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoriteOutDtoCopyWith<FavoriteOutDto> get copyWith => _$FavoriteOutDtoCopyWithImpl<FavoriteOutDto>(this as FavoriteOutDto, _$identity);

  /// Serializes this FavoriteOutDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoriteOutDto&&(identical(other.id, id) || other.id == id)&&(identical(other.targetType, targetType) || other.targetType == targetType)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.label, label) || other.label == label)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,targetType,targetId,label,createdAt);

@override
String toString() {
  return 'FavoriteOutDto(id: $id, targetType: $targetType, targetId: $targetId, label: $label, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $FavoriteOutDtoCopyWith<$Res>  {
  factory $FavoriteOutDtoCopyWith(FavoriteOutDto value, $Res Function(FavoriteOutDto) _then) = _$FavoriteOutDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'target_type') String targetType,@JsonKey(name: 'target_id') String targetId, String label,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class _$FavoriteOutDtoCopyWithImpl<$Res>
    implements $FavoriteOutDtoCopyWith<$Res> {
  _$FavoriteOutDtoCopyWithImpl(this._self, this._then);

  final FavoriteOutDto _self;
  final $Res Function(FavoriteOutDto) _then;

/// Create a copy of FavoriteOutDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? targetType = null,Object? targetId = null,Object? label = null,Object? createdAt = null,}) {
  return _then(FavoriteOutDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as String,targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [FavoriteOutDto].
extension FavoriteOutDtoPatterns on FavoriteOutDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FavoriteOutDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FavoriteOutDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FavoriteOutDto value)  $default,){
final _that = this;
switch (_that) {
case _FavoriteOutDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FavoriteOutDto value)?  $default,){
final _that = this;
switch (_that) {
case _FavoriteOutDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'target_type')  String targetType, @JsonKey(name: 'target_id')  String targetId,  String label, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FavoriteOutDto() when $default != null:
return $default(_that.id,_that.targetType,_that.targetId,_that.label,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'target_type')  String targetType, @JsonKey(name: 'target_id')  String targetId,  String label, @JsonKey(name: 'created_at')  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _FavoriteOutDto():
return $default(_that.id,_that.targetType,_that.targetId,_that.label,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'target_type')  String targetType, @JsonKey(name: 'target_id')  String targetId,  String label, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _FavoriteOutDto() when $default != null:
return $default(_that.id,_that.targetType,_that.targetId,_that.label,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FavoriteOutDto implements FavoriteOutDto {
  const _FavoriteOutDto({required this.id, @JsonKey(name: 'target_type') required this.targetType, @JsonKey(name: 'target_id') required this.targetId, required this.label, @JsonKey(name: 'created_at') required this.createdAt});
  factory _FavoriteOutDto.fromJson(Map<String, dynamic> json) => _$FavoriteOutDtoFromJson(json);

@override final  String id;
@override@JsonKey(name: 'target_type') final  String targetType;
@override@JsonKey(name: 'target_id') final  String targetId;
@override final  String label;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;

/// Create a copy of FavoriteOutDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoriteOutDtoCopyWith<_FavoriteOutDto> get copyWith => __$FavoriteOutDtoCopyWithImpl<_FavoriteOutDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FavoriteOutDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoriteOutDto&&(identical(other.id, id) || other.id == id)&&(identical(other.targetType, targetType) || other.targetType == targetType)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.label, label) || other.label == label)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,targetType,targetId,label,createdAt);

@override
String toString() {
  return 'FavoriteOutDto(id: $id, targetType: $targetType, targetId: $targetId, label: $label, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$FavoriteOutDtoCopyWith<$Res> implements $FavoriteOutDtoCopyWith<$Res> {
  factory _$FavoriteOutDtoCopyWith(_FavoriteOutDto value, $Res Function(_FavoriteOutDto) _then) = __$FavoriteOutDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'target_type') String targetType,@JsonKey(name: 'target_id') String targetId, String label,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class __$FavoriteOutDtoCopyWithImpl<$Res>
    implements _$FavoriteOutDtoCopyWith<$Res> {
  __$FavoriteOutDtoCopyWithImpl(this._self, this._then);

  final _FavoriteOutDto _self;
  final $Res Function(_FavoriteOutDto) _then;

/// Create a copy of FavoriteOutDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? targetType = null,Object? targetId = null,Object? label = null,Object? createdAt = null,}) {
  return _then(_FavoriteOutDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as String,targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$NoteUpsertItemDto {

@JsonKey(name: 'client_id') String get clientId; String get title; String get content;@JsonKey(name: 'color_hex') String get colorHex;@JsonKey(name: 'is_pinned') bool get isPinned;@JsonKey(name: 'is_archived') bool get isArchived;@JsonKey(name: 'is_deleted') bool get isDeleted;
/// Create a copy of NoteUpsertItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteUpsertItemDtoCopyWith<NoteUpsertItemDto> get copyWith => _$NoteUpsertItemDtoCopyWithImpl<NoteUpsertItemDto>(this as NoteUpsertItemDto, _$identity);

  /// Serializes this NoteUpsertItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteUpsertItemDto&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.title, title) || other.title == title)&&(identical(other.content, content) || other.content == content)&&(identical(other.colorHex, colorHex) || other.colorHex == colorHex)&&(identical(other.isPinned, isPinned) || other.isPinned == isPinned)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,clientId,title,content,colorHex,isPinned,isArchived,isDeleted);

@override
String toString() {
  return 'NoteUpsertItemDto(clientId: $clientId, title: $title, content: $content, colorHex: $colorHex, isPinned: $isPinned, isArchived: $isArchived, isDeleted: $isDeleted)';
}


}

/// @nodoc
abstract mixin class $NoteUpsertItemDtoCopyWith<$Res>  {
  factory $NoteUpsertItemDtoCopyWith(NoteUpsertItemDto value, $Res Function(NoteUpsertItemDto) _then) = _$NoteUpsertItemDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'client_id') String clientId, String title, String content,@JsonKey(name: 'color_hex') String colorHex,@JsonKey(name: 'is_pinned') bool isPinned,@JsonKey(name: 'is_archived') bool isArchived,@JsonKey(name: 'is_deleted') bool isDeleted
});




}
/// @nodoc
class _$NoteUpsertItemDtoCopyWithImpl<$Res>
    implements $NoteUpsertItemDtoCopyWith<$Res> {
  _$NoteUpsertItemDtoCopyWithImpl(this._self, this._then);

  final NoteUpsertItemDto _self;
  final $Res Function(NoteUpsertItemDto) _then;

/// Create a copy of NoteUpsertItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clientId = null,Object? title = null,Object? content = null,Object? colorHex = null,Object? isPinned = null,Object? isArchived = null,Object? isDeleted = null,}) {
  return _then(NoteUpsertItemDto(
clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,colorHex: null == colorHex ? _self.colorHex : colorHex // ignore: cast_nullable_to_non_nullable
as String,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NoteUpsertItemDto].
extension NoteUpsertItemDtoPatterns on NoteUpsertItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoteUpsertItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoteUpsertItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoteUpsertItemDto value)  $default,){
final _that = this;
switch (_that) {
case _NoteUpsertItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoteUpsertItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _NoteUpsertItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'client_id')  String clientId,  String title,  String content, @JsonKey(name: 'color_hex')  String colorHex, @JsonKey(name: 'is_pinned')  bool isPinned, @JsonKey(name: 'is_archived')  bool isArchived, @JsonKey(name: 'is_deleted')  bool isDeleted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoteUpsertItemDto() when $default != null:
return $default(_that.clientId,_that.title,_that.content,_that.colorHex,_that.isPinned,_that.isArchived,_that.isDeleted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'client_id')  String clientId,  String title,  String content, @JsonKey(name: 'color_hex')  String colorHex, @JsonKey(name: 'is_pinned')  bool isPinned, @JsonKey(name: 'is_archived')  bool isArchived, @JsonKey(name: 'is_deleted')  bool isDeleted)  $default,) {final _that = this;
switch (_that) {
case _NoteUpsertItemDto():
return $default(_that.clientId,_that.title,_that.content,_that.colorHex,_that.isPinned,_that.isArchived,_that.isDeleted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'client_id')  String clientId,  String title,  String content, @JsonKey(name: 'color_hex')  String colorHex, @JsonKey(name: 'is_pinned')  bool isPinned, @JsonKey(name: 'is_archived')  bool isArchived, @JsonKey(name: 'is_deleted')  bool isDeleted)?  $default,) {final _that = this;
switch (_that) {
case _NoteUpsertItemDto() when $default != null:
return $default(_that.clientId,_that.title,_that.content,_that.colorHex,_that.isPinned,_that.isArchived,_that.isDeleted);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NoteUpsertItemDto implements NoteUpsertItemDto {
  const _NoteUpsertItemDto({@JsonKey(name: 'client_id') required this.clientId, this.title = '', this.content = '', @JsonKey(name: 'color_hex') this.colorHex = '#FFFFFF', @JsonKey(name: 'is_pinned') this.isPinned = false, @JsonKey(name: 'is_archived') this.isArchived = false, @JsonKey(name: 'is_deleted') this.isDeleted = false});
  factory _NoteUpsertItemDto.fromJson(Map<String, dynamic> json) => _$NoteUpsertItemDtoFromJson(json);

@override@JsonKey(name: 'client_id') final  String clientId;
@override@JsonKey() final  String title;
@override@JsonKey() final  String content;
@override@JsonKey(name: 'color_hex') final  String colorHex;
@override@JsonKey(name: 'is_pinned') final  bool isPinned;
@override@JsonKey(name: 'is_archived') final  bool isArchived;
@override@JsonKey(name: 'is_deleted') final  bool isDeleted;

/// Create a copy of NoteUpsertItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoteUpsertItemDtoCopyWith<_NoteUpsertItemDto> get copyWith => __$NoteUpsertItemDtoCopyWithImpl<_NoteUpsertItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NoteUpsertItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoteUpsertItemDto&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.title, title) || other.title == title)&&(identical(other.content, content) || other.content == content)&&(identical(other.colorHex, colorHex) || other.colorHex == colorHex)&&(identical(other.isPinned, isPinned) || other.isPinned == isPinned)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,clientId,title,content,colorHex,isPinned,isArchived,isDeleted);

@override
String toString() {
  return 'NoteUpsertItemDto(clientId: $clientId, title: $title, content: $content, colorHex: $colorHex, isPinned: $isPinned, isArchived: $isArchived, isDeleted: $isDeleted)';
}


}

/// @nodoc
abstract mixin class _$NoteUpsertItemDtoCopyWith<$Res> implements $NoteUpsertItemDtoCopyWith<$Res> {
  factory _$NoteUpsertItemDtoCopyWith(_NoteUpsertItemDto value, $Res Function(_NoteUpsertItemDto) _then) = __$NoteUpsertItemDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'client_id') String clientId, String title, String content,@JsonKey(name: 'color_hex') String colorHex,@JsonKey(name: 'is_pinned') bool isPinned,@JsonKey(name: 'is_archived') bool isArchived,@JsonKey(name: 'is_deleted') bool isDeleted
});




}
/// @nodoc
class __$NoteUpsertItemDtoCopyWithImpl<$Res>
    implements _$NoteUpsertItemDtoCopyWith<$Res> {
  __$NoteUpsertItemDtoCopyWithImpl(this._self, this._then);

  final _NoteUpsertItemDto _self;
  final $Res Function(_NoteUpsertItemDto) _then;

/// Create a copy of NoteUpsertItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clientId = null,Object? title = null,Object? content = null,Object? colorHex = null,Object? isPinned = null,Object? isArchived = null,Object? isDeleted = null,}) {
  return _then(_NoteUpsertItemDto(
clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,colorHex: null == colorHex ? _self.colorHex : colorHex // ignore: cast_nullable_to_non_nullable
as String,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$NoteBatchSyncRequestDto {

 List<NoteUpsertItemDto> get notes;
/// Create a copy of NoteBatchSyncRequestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteBatchSyncRequestDtoCopyWith<NoteBatchSyncRequestDto> get copyWith => _$NoteBatchSyncRequestDtoCopyWithImpl<NoteBatchSyncRequestDto>(this as NoteBatchSyncRequestDto, _$identity);

  /// Serializes this NoteBatchSyncRequestDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteBatchSyncRequestDto&&const DeepCollectionEquality().equals(other.notes, notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(notes));

@override
String toString() {
  return 'NoteBatchSyncRequestDto(notes: $notes)';
}


}

/// @nodoc
abstract mixin class $NoteBatchSyncRequestDtoCopyWith<$Res>  {
  factory $NoteBatchSyncRequestDtoCopyWith(NoteBatchSyncRequestDto value, $Res Function(NoteBatchSyncRequestDto) _then) = _$NoteBatchSyncRequestDtoCopyWithImpl;
@useResult
$Res call({
 List<NoteUpsertItemDto> notes
});




}
/// @nodoc
class _$NoteBatchSyncRequestDtoCopyWithImpl<$Res>
    implements $NoteBatchSyncRequestDtoCopyWith<$Res> {
  _$NoteBatchSyncRequestDtoCopyWithImpl(this._self, this._then);

  final NoteBatchSyncRequestDto _self;
  final $Res Function(NoteBatchSyncRequestDto) _then;

/// Create a copy of NoteBatchSyncRequestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? notes = null,}) {
  return _then(NoteBatchSyncRequestDto(
notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as List<NoteUpsertItemDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [NoteBatchSyncRequestDto].
extension NoteBatchSyncRequestDtoPatterns on NoteBatchSyncRequestDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoteBatchSyncRequestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoteBatchSyncRequestDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoteBatchSyncRequestDto value)  $default,){
final _that = this;
switch (_that) {
case _NoteBatchSyncRequestDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoteBatchSyncRequestDto value)?  $default,){
final _that = this;
switch (_that) {
case _NoteBatchSyncRequestDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<NoteUpsertItemDto> notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoteBatchSyncRequestDto() when $default != null:
return $default(_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<NoteUpsertItemDto> notes)  $default,) {final _that = this;
switch (_that) {
case _NoteBatchSyncRequestDto():
return $default(_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<NoteUpsertItemDto> notes)?  $default,) {final _that = this;
switch (_that) {
case _NoteBatchSyncRequestDto() when $default != null:
return $default(_that.notes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NoteBatchSyncRequestDto extends NoteBatchSyncRequestDto {
  const _NoteBatchSyncRequestDto({required  List<NoteUpsertItemDto> notes}): _notes = notes,super._();
  factory _NoteBatchSyncRequestDto.fromJson(Map<String, dynamic> json) => _$NoteBatchSyncRequestDtoFromJson(json);

 final  List<NoteUpsertItemDto> _notes;
@override List<NoteUpsertItemDto> get notes {
  if (_notes is EqualUnmodifiableListView) return _notes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notes);
}


/// Create a copy of NoteBatchSyncRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoteBatchSyncRequestDtoCopyWith<_NoteBatchSyncRequestDto> get copyWith => __$NoteBatchSyncRequestDtoCopyWithImpl<_NoteBatchSyncRequestDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NoteBatchSyncRequestDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoteBatchSyncRequestDto&&const DeepCollectionEquality().equals(other._notes, _notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_notes));

@override
String toString() {
  return 'NoteBatchSyncRequestDto(notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$NoteBatchSyncRequestDtoCopyWith<$Res> implements $NoteBatchSyncRequestDtoCopyWith<$Res> {
  factory _$NoteBatchSyncRequestDtoCopyWith(_NoteBatchSyncRequestDto value, $Res Function(_NoteBatchSyncRequestDto) _then) = __$NoteBatchSyncRequestDtoCopyWithImpl;
@override @useResult
$Res call({
 List<NoteUpsertItemDto> notes
});




}
/// @nodoc
class __$NoteBatchSyncRequestDtoCopyWithImpl<$Res>
    implements _$NoteBatchSyncRequestDtoCopyWith<$Res> {
  __$NoteBatchSyncRequestDtoCopyWithImpl(this._self, this._then);

  final _NoteBatchSyncRequestDto _self;
  final $Res Function(_NoteBatchSyncRequestDto) _then;

/// Create a copy of NoteBatchSyncRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? notes = null,}) {
  return _then(_NoteBatchSyncRequestDto(
notes: null == notes ? _self._notes : notes // ignore: cast_nullable_to_non_nullable
as List<NoteUpsertItemDto>,
  ));
}


}


/// @nodoc
mixin _$NoteOutDto {

 String get id;@JsonKey(name: 'client_id') String get clientId; String get title; String get content;@JsonKey(name: 'color_hex') String get colorHex;@JsonKey(name: 'is_pinned') bool get isPinned;@JsonKey(name: 'is_archived') bool get isArchived;@JsonKey(name: 'is_deleted') bool get isDeleted;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'updated_at') DateTime get updatedAt;
/// Create a copy of NoteOutDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteOutDtoCopyWith<NoteOutDto> get copyWith => _$NoteOutDtoCopyWithImpl<NoteOutDto>(this as NoteOutDto, _$identity);

  /// Serializes this NoteOutDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteOutDto&&(identical(other.id, id) || other.id == id)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.title, title) || other.title == title)&&(identical(other.content, content) || other.content == content)&&(identical(other.colorHex, colorHex) || other.colorHex == colorHex)&&(identical(other.isPinned, isPinned) || other.isPinned == isPinned)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,clientId,title,content,colorHex,isPinned,isArchived,isDeleted,createdAt,updatedAt);

@override
String toString() {
  return 'NoteOutDto(id: $id, clientId: $clientId, title: $title, content: $content, colorHex: $colorHex, isPinned: $isPinned, isArchived: $isArchived, isDeleted: $isDeleted, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $NoteOutDtoCopyWith<$Res>  {
  factory $NoteOutDtoCopyWith(NoteOutDto value, $Res Function(NoteOutDto) _then) = _$NoteOutDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'client_id') String clientId, String title, String content,@JsonKey(name: 'color_hex') String colorHex,@JsonKey(name: 'is_pinned') bool isPinned,@JsonKey(name: 'is_archived') bool isArchived,@JsonKey(name: 'is_deleted') bool isDeleted,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt
});




}
/// @nodoc
class _$NoteOutDtoCopyWithImpl<$Res>
    implements $NoteOutDtoCopyWith<$Res> {
  _$NoteOutDtoCopyWithImpl(this._self, this._then);

  final NoteOutDto _self;
  final $Res Function(NoteOutDto) _then;

/// Create a copy of NoteOutDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? clientId = null,Object? title = null,Object? content = null,Object? colorHex = null,Object? isPinned = null,Object? isArchived = null,Object? isDeleted = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(NoteOutDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,colorHex: null == colorHex ? _self.colorHex : colorHex // ignore: cast_nullable_to_non_nullable
as String,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [NoteOutDto].
extension NoteOutDtoPatterns on NoteOutDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoteOutDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoteOutDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoteOutDto value)  $default,){
final _that = this;
switch (_that) {
case _NoteOutDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoteOutDto value)?  $default,){
final _that = this;
switch (_that) {
case _NoteOutDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'client_id')  String clientId,  String title,  String content, @JsonKey(name: 'color_hex')  String colorHex, @JsonKey(name: 'is_pinned')  bool isPinned, @JsonKey(name: 'is_archived')  bool isArchived, @JsonKey(name: 'is_deleted')  bool isDeleted, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoteOutDto() when $default != null:
return $default(_that.id,_that.clientId,_that.title,_that.content,_that.colorHex,_that.isPinned,_that.isArchived,_that.isDeleted,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'client_id')  String clientId,  String title,  String content, @JsonKey(name: 'color_hex')  String colorHex, @JsonKey(name: 'is_pinned')  bool isPinned, @JsonKey(name: 'is_archived')  bool isArchived, @JsonKey(name: 'is_deleted')  bool isDeleted, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _NoteOutDto():
return $default(_that.id,_that.clientId,_that.title,_that.content,_that.colorHex,_that.isPinned,_that.isArchived,_that.isDeleted,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'client_id')  String clientId,  String title,  String content, @JsonKey(name: 'color_hex')  String colorHex, @JsonKey(name: 'is_pinned')  bool isPinned, @JsonKey(name: 'is_archived')  bool isArchived, @JsonKey(name: 'is_deleted')  bool isDeleted, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _NoteOutDto() when $default != null:
return $default(_that.id,_that.clientId,_that.title,_that.content,_that.colorHex,_that.isPinned,_that.isArchived,_that.isDeleted,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NoteOutDto implements NoteOutDto {
  const _NoteOutDto({required this.id, @JsonKey(name: 'client_id') required this.clientId, required this.title, required this.content, @JsonKey(name: 'color_hex') required this.colorHex, @JsonKey(name: 'is_pinned') required this.isPinned, @JsonKey(name: 'is_archived') required this.isArchived, @JsonKey(name: 'is_deleted') required this.isDeleted, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt});
  factory _NoteOutDto.fromJson(Map<String, dynamic> json) => _$NoteOutDtoFromJson(json);

@override final  String id;
@override@JsonKey(name: 'client_id') final  String clientId;
@override final  String title;
@override final  String content;
@override@JsonKey(name: 'color_hex') final  String colorHex;
@override@JsonKey(name: 'is_pinned') final  bool isPinned;
@override@JsonKey(name: 'is_archived') final  bool isArchived;
@override@JsonKey(name: 'is_deleted') final  bool isDeleted;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;

/// Create a copy of NoteOutDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoteOutDtoCopyWith<_NoteOutDto> get copyWith => __$NoteOutDtoCopyWithImpl<_NoteOutDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NoteOutDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoteOutDto&&(identical(other.id, id) || other.id == id)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.title, title) || other.title == title)&&(identical(other.content, content) || other.content == content)&&(identical(other.colorHex, colorHex) || other.colorHex == colorHex)&&(identical(other.isPinned, isPinned) || other.isPinned == isPinned)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,clientId,title,content,colorHex,isPinned,isArchived,isDeleted,createdAt,updatedAt);

@override
String toString() {
  return 'NoteOutDto(id: $id, clientId: $clientId, title: $title, content: $content, colorHex: $colorHex, isPinned: $isPinned, isArchived: $isArchived, isDeleted: $isDeleted, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$NoteOutDtoCopyWith<$Res> implements $NoteOutDtoCopyWith<$Res> {
  factory _$NoteOutDtoCopyWith(_NoteOutDto value, $Res Function(_NoteOutDto) _then) = __$NoteOutDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'client_id') String clientId, String title, String content,@JsonKey(name: 'color_hex') String colorHex,@JsonKey(name: 'is_pinned') bool isPinned,@JsonKey(name: 'is_archived') bool isArchived,@JsonKey(name: 'is_deleted') bool isDeleted,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt
});




}
/// @nodoc
class __$NoteOutDtoCopyWithImpl<$Res>
    implements _$NoteOutDtoCopyWith<$Res> {
  __$NoteOutDtoCopyWithImpl(this._self, this._then);

  final _NoteOutDto _self;
  final $Res Function(_NoteOutDto) _then;

/// Create a copy of NoteOutDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clientId = null,Object? title = null,Object? content = null,Object? colorHex = null,Object? isPinned = null,Object? isArchived = null,Object? isDeleted = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_NoteOutDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,colorHex: null == colorHex ? _self.colorHex : colorHex // ignore: cast_nullable_to_non_nullable
as String,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$ToolHistoryCreateDto {

@JsonKey(name: 'tool_slug') String get toolSlug;@JsonKey(name: 'action_label') String get actionLabel;@JsonKey(name: 'file_count') int get fileCount;@JsonKey(name: 'bytes_processed') int get bytesProcessed;@JsonKey(name: 'bytes_saved') int get bytesSaved;@JsonKey(name: 'duration_ms') int get durationMs;@JsonKey(name: 'metadata_json') Map<String, dynamic> get metadataJson;
/// Create a copy of ToolHistoryCreateDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ToolHistoryCreateDtoCopyWith<ToolHistoryCreateDto> get copyWith => _$ToolHistoryCreateDtoCopyWithImpl<ToolHistoryCreateDto>(this as ToolHistoryCreateDto, _$identity);

  /// Serializes this ToolHistoryCreateDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ToolHistoryCreateDto&&(identical(other.toolSlug, toolSlug) || other.toolSlug == toolSlug)&&(identical(other.actionLabel, actionLabel) || other.actionLabel == actionLabel)&&(identical(other.fileCount, fileCount) || other.fileCount == fileCount)&&(identical(other.bytesProcessed, bytesProcessed) || other.bytesProcessed == bytesProcessed)&&(identical(other.bytesSaved, bytesSaved) || other.bytesSaved == bytesSaved)&&(identical(other.durationMs, durationMs) || other.durationMs == durationMs)&&const DeepCollectionEquality().equals(other.metadataJson, metadataJson));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,toolSlug,actionLabel,fileCount,bytesProcessed,bytesSaved,durationMs,const DeepCollectionEquality().hash(metadataJson));

@override
String toString() {
  return 'ToolHistoryCreateDto(toolSlug: $toolSlug, actionLabel: $actionLabel, fileCount: $fileCount, bytesProcessed: $bytesProcessed, bytesSaved: $bytesSaved, durationMs: $durationMs, metadataJson: $metadataJson)';
}


}

/// @nodoc
abstract mixin class $ToolHistoryCreateDtoCopyWith<$Res>  {
  factory $ToolHistoryCreateDtoCopyWith(ToolHistoryCreateDto value, $Res Function(ToolHistoryCreateDto) _then) = _$ToolHistoryCreateDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'tool_slug') String toolSlug,@JsonKey(name: 'action_label') String actionLabel,@JsonKey(name: 'file_count') int fileCount,@JsonKey(name: 'bytes_processed') int bytesProcessed,@JsonKey(name: 'bytes_saved') int bytesSaved,@JsonKey(name: 'duration_ms') int durationMs,@JsonKey(name: 'metadata_json') Map<String, dynamic> metadataJson
});




}
/// @nodoc
class _$ToolHistoryCreateDtoCopyWithImpl<$Res>
    implements $ToolHistoryCreateDtoCopyWith<$Res> {
  _$ToolHistoryCreateDtoCopyWithImpl(this._self, this._then);

  final ToolHistoryCreateDto _self;
  final $Res Function(ToolHistoryCreateDto) _then;

/// Create a copy of ToolHistoryCreateDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? toolSlug = null,Object? actionLabel = null,Object? fileCount = null,Object? bytesProcessed = null,Object? bytesSaved = null,Object? durationMs = null,Object? metadataJson = null,}) {
  return _then(ToolHistoryCreateDto(
toolSlug: null == toolSlug ? _self.toolSlug : toolSlug // ignore: cast_nullable_to_non_nullable
as String,actionLabel: null == actionLabel ? _self.actionLabel : actionLabel // ignore: cast_nullable_to_non_nullable
as String,fileCount: null == fileCount ? _self.fileCount : fileCount // ignore: cast_nullable_to_non_nullable
as int,bytesProcessed: null == bytesProcessed ? _self.bytesProcessed : bytesProcessed // ignore: cast_nullable_to_non_nullable
as int,bytesSaved: null == bytesSaved ? _self.bytesSaved : bytesSaved // ignore: cast_nullable_to_non_nullable
as int,durationMs: null == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int,metadataJson: null == metadataJson ? _self.metadataJson : metadataJson // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

}


/// Adds pattern-matching-related methods to [ToolHistoryCreateDto].
extension ToolHistoryCreateDtoPatterns on ToolHistoryCreateDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ToolHistoryCreateDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ToolHistoryCreateDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ToolHistoryCreateDto value)  $default,){
final _that = this;
switch (_that) {
case _ToolHistoryCreateDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ToolHistoryCreateDto value)?  $default,){
final _that = this;
switch (_that) {
case _ToolHistoryCreateDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'tool_slug')  String toolSlug, @JsonKey(name: 'action_label')  String actionLabel, @JsonKey(name: 'file_count')  int fileCount, @JsonKey(name: 'bytes_processed')  int bytesProcessed, @JsonKey(name: 'bytes_saved')  int bytesSaved, @JsonKey(name: 'duration_ms')  int durationMs, @JsonKey(name: 'metadata_json')  Map<String, dynamic> metadataJson)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ToolHistoryCreateDto() when $default != null:
return $default(_that.toolSlug,_that.actionLabel,_that.fileCount,_that.bytesProcessed,_that.bytesSaved,_that.durationMs,_that.metadataJson);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'tool_slug')  String toolSlug, @JsonKey(name: 'action_label')  String actionLabel, @JsonKey(name: 'file_count')  int fileCount, @JsonKey(name: 'bytes_processed')  int bytesProcessed, @JsonKey(name: 'bytes_saved')  int bytesSaved, @JsonKey(name: 'duration_ms')  int durationMs, @JsonKey(name: 'metadata_json')  Map<String, dynamic> metadataJson)  $default,) {final _that = this;
switch (_that) {
case _ToolHistoryCreateDto():
return $default(_that.toolSlug,_that.actionLabel,_that.fileCount,_that.bytesProcessed,_that.bytesSaved,_that.durationMs,_that.metadataJson);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'tool_slug')  String toolSlug, @JsonKey(name: 'action_label')  String actionLabel, @JsonKey(name: 'file_count')  int fileCount, @JsonKey(name: 'bytes_processed')  int bytesProcessed, @JsonKey(name: 'bytes_saved')  int bytesSaved, @JsonKey(name: 'duration_ms')  int durationMs, @JsonKey(name: 'metadata_json')  Map<String, dynamic> metadataJson)?  $default,) {final _that = this;
switch (_that) {
case _ToolHistoryCreateDto() when $default != null:
return $default(_that.toolSlug,_that.actionLabel,_that.fileCount,_that.bytesProcessed,_that.bytesSaved,_that.durationMs,_that.metadataJson);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ToolHistoryCreateDto implements ToolHistoryCreateDto {
  const _ToolHistoryCreateDto({@JsonKey(name: 'tool_slug') required this.toolSlug, @JsonKey(name: 'action_label') required this.actionLabel, @JsonKey(name: 'file_count') this.fileCount = 1, @JsonKey(name: 'bytes_processed') this.bytesProcessed = 0, @JsonKey(name: 'bytes_saved') this.bytesSaved = 0, @JsonKey(name: 'duration_ms') this.durationMs = 0, @JsonKey(name: 'metadata_json')  Map<String, dynamic> metadataJson = const <String, dynamic>{}}): _metadataJson = metadataJson;
  factory _ToolHistoryCreateDto.fromJson(Map<String, dynamic> json) => _$ToolHistoryCreateDtoFromJson(json);

@override@JsonKey(name: 'tool_slug') final  String toolSlug;
@override@JsonKey(name: 'action_label') final  String actionLabel;
@override@JsonKey(name: 'file_count') final  int fileCount;
@override@JsonKey(name: 'bytes_processed') final  int bytesProcessed;
@override@JsonKey(name: 'bytes_saved') final  int bytesSaved;
@override@JsonKey(name: 'duration_ms') final  int durationMs;
 final  Map<String, dynamic> _metadataJson;
@override@JsonKey(name: 'metadata_json') Map<String, dynamic> get metadataJson {
  if (_metadataJson is EqualUnmodifiableMapView) return _metadataJson;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_metadataJson);
}


/// Create a copy of ToolHistoryCreateDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ToolHistoryCreateDtoCopyWith<_ToolHistoryCreateDto> get copyWith => __$ToolHistoryCreateDtoCopyWithImpl<_ToolHistoryCreateDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ToolHistoryCreateDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ToolHistoryCreateDto&&(identical(other.toolSlug, toolSlug) || other.toolSlug == toolSlug)&&(identical(other.actionLabel, actionLabel) || other.actionLabel == actionLabel)&&(identical(other.fileCount, fileCount) || other.fileCount == fileCount)&&(identical(other.bytesProcessed, bytesProcessed) || other.bytesProcessed == bytesProcessed)&&(identical(other.bytesSaved, bytesSaved) || other.bytesSaved == bytesSaved)&&(identical(other.durationMs, durationMs) || other.durationMs == durationMs)&&const DeepCollectionEquality().equals(other._metadataJson, _metadataJson));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,toolSlug,actionLabel,fileCount,bytesProcessed,bytesSaved,durationMs,const DeepCollectionEquality().hash(_metadataJson));

@override
String toString() {
  return 'ToolHistoryCreateDto(toolSlug: $toolSlug, actionLabel: $actionLabel, fileCount: $fileCount, bytesProcessed: $bytesProcessed, bytesSaved: $bytesSaved, durationMs: $durationMs, metadataJson: $metadataJson)';
}


}

/// @nodoc
abstract mixin class _$ToolHistoryCreateDtoCopyWith<$Res> implements $ToolHistoryCreateDtoCopyWith<$Res> {
  factory _$ToolHistoryCreateDtoCopyWith(_ToolHistoryCreateDto value, $Res Function(_ToolHistoryCreateDto) _then) = __$ToolHistoryCreateDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'tool_slug') String toolSlug,@JsonKey(name: 'action_label') String actionLabel,@JsonKey(name: 'file_count') int fileCount,@JsonKey(name: 'bytes_processed') int bytesProcessed,@JsonKey(name: 'bytes_saved') int bytesSaved,@JsonKey(name: 'duration_ms') int durationMs,@JsonKey(name: 'metadata_json') Map<String, dynamic> metadataJson
});




}
/// @nodoc
class __$ToolHistoryCreateDtoCopyWithImpl<$Res>
    implements _$ToolHistoryCreateDtoCopyWith<$Res> {
  __$ToolHistoryCreateDtoCopyWithImpl(this._self, this._then);

  final _ToolHistoryCreateDto _self;
  final $Res Function(_ToolHistoryCreateDto) _then;

/// Create a copy of ToolHistoryCreateDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? toolSlug = null,Object? actionLabel = null,Object? fileCount = null,Object? bytesProcessed = null,Object? bytesSaved = null,Object? durationMs = null,Object? metadataJson = null,}) {
  return _then(_ToolHistoryCreateDto(
toolSlug: null == toolSlug ? _self.toolSlug : toolSlug // ignore: cast_nullable_to_non_nullable
as String,actionLabel: null == actionLabel ? _self.actionLabel : actionLabel // ignore: cast_nullable_to_non_nullable
as String,fileCount: null == fileCount ? _self.fileCount : fileCount // ignore: cast_nullable_to_non_nullable
as int,bytesProcessed: null == bytesProcessed ? _self.bytesProcessed : bytesProcessed // ignore: cast_nullable_to_non_nullable
as int,bytesSaved: null == bytesSaved ? _self.bytesSaved : bytesSaved // ignore: cast_nullable_to_non_nullable
as int,durationMs: null == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int,metadataJson: null == metadataJson ? _self._metadataJson : metadataJson // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}


}


/// @nodoc
mixin _$ToolHistoryOutDto {

 String get id;@JsonKey(name: 'tool_slug') String get toolSlug;@JsonKey(name: 'action_label') String get actionLabel;@JsonKey(name: 'file_count') int get fileCount;@JsonKey(name: 'bytes_processed') int get bytesProcessed;@JsonKey(name: 'bytes_saved') int get bytesSaved;@JsonKey(name: 'duration_ms') int get durationMs;@JsonKey(name: 'metadata_json') Map<String, dynamic> get metadataJson;@JsonKey(name: 'created_at') DateTime get createdAt;
/// Create a copy of ToolHistoryOutDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ToolHistoryOutDtoCopyWith<ToolHistoryOutDto> get copyWith => _$ToolHistoryOutDtoCopyWithImpl<ToolHistoryOutDto>(this as ToolHistoryOutDto, _$identity);

  /// Serializes this ToolHistoryOutDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ToolHistoryOutDto&&(identical(other.id, id) || other.id == id)&&(identical(other.toolSlug, toolSlug) || other.toolSlug == toolSlug)&&(identical(other.actionLabel, actionLabel) || other.actionLabel == actionLabel)&&(identical(other.fileCount, fileCount) || other.fileCount == fileCount)&&(identical(other.bytesProcessed, bytesProcessed) || other.bytesProcessed == bytesProcessed)&&(identical(other.bytesSaved, bytesSaved) || other.bytesSaved == bytesSaved)&&(identical(other.durationMs, durationMs) || other.durationMs == durationMs)&&const DeepCollectionEquality().equals(other.metadataJson, metadataJson)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,toolSlug,actionLabel,fileCount,bytesProcessed,bytesSaved,durationMs,const DeepCollectionEquality().hash(metadataJson),createdAt);

@override
String toString() {
  return 'ToolHistoryOutDto(id: $id, toolSlug: $toolSlug, actionLabel: $actionLabel, fileCount: $fileCount, bytesProcessed: $bytesProcessed, bytesSaved: $bytesSaved, durationMs: $durationMs, metadataJson: $metadataJson, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $ToolHistoryOutDtoCopyWith<$Res>  {
  factory $ToolHistoryOutDtoCopyWith(ToolHistoryOutDto value, $Res Function(ToolHistoryOutDto) _then) = _$ToolHistoryOutDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'tool_slug') String toolSlug,@JsonKey(name: 'action_label') String actionLabel,@JsonKey(name: 'file_count') int fileCount,@JsonKey(name: 'bytes_processed') int bytesProcessed,@JsonKey(name: 'bytes_saved') int bytesSaved,@JsonKey(name: 'duration_ms') int durationMs,@JsonKey(name: 'metadata_json') Map<String, dynamic> metadataJson,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class _$ToolHistoryOutDtoCopyWithImpl<$Res>
    implements $ToolHistoryOutDtoCopyWith<$Res> {
  _$ToolHistoryOutDtoCopyWithImpl(this._self, this._then);

  final ToolHistoryOutDto _self;
  final $Res Function(ToolHistoryOutDto) _then;

/// Create a copy of ToolHistoryOutDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? toolSlug = null,Object? actionLabel = null,Object? fileCount = null,Object? bytesProcessed = null,Object? bytesSaved = null,Object? durationMs = null,Object? metadataJson = null,Object? createdAt = null,}) {
  return _then(ToolHistoryOutDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,toolSlug: null == toolSlug ? _self.toolSlug : toolSlug // ignore: cast_nullable_to_non_nullable
as String,actionLabel: null == actionLabel ? _self.actionLabel : actionLabel // ignore: cast_nullable_to_non_nullable
as String,fileCount: null == fileCount ? _self.fileCount : fileCount // ignore: cast_nullable_to_non_nullable
as int,bytesProcessed: null == bytesProcessed ? _self.bytesProcessed : bytesProcessed // ignore: cast_nullable_to_non_nullable
as int,bytesSaved: null == bytesSaved ? _self.bytesSaved : bytesSaved // ignore: cast_nullable_to_non_nullable
as int,durationMs: null == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int,metadataJson: null == metadataJson ? _self.metadataJson : metadataJson // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ToolHistoryOutDto].
extension ToolHistoryOutDtoPatterns on ToolHistoryOutDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ToolHistoryOutDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ToolHistoryOutDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ToolHistoryOutDto value)  $default,){
final _that = this;
switch (_that) {
case _ToolHistoryOutDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ToolHistoryOutDto value)?  $default,){
final _that = this;
switch (_that) {
case _ToolHistoryOutDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'tool_slug')  String toolSlug, @JsonKey(name: 'action_label')  String actionLabel, @JsonKey(name: 'file_count')  int fileCount, @JsonKey(name: 'bytes_processed')  int bytesProcessed, @JsonKey(name: 'bytes_saved')  int bytesSaved, @JsonKey(name: 'duration_ms')  int durationMs, @JsonKey(name: 'metadata_json')  Map<String, dynamic> metadataJson, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ToolHistoryOutDto() when $default != null:
return $default(_that.id,_that.toolSlug,_that.actionLabel,_that.fileCount,_that.bytesProcessed,_that.bytesSaved,_that.durationMs,_that.metadataJson,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'tool_slug')  String toolSlug, @JsonKey(name: 'action_label')  String actionLabel, @JsonKey(name: 'file_count')  int fileCount, @JsonKey(name: 'bytes_processed')  int bytesProcessed, @JsonKey(name: 'bytes_saved')  int bytesSaved, @JsonKey(name: 'duration_ms')  int durationMs, @JsonKey(name: 'metadata_json')  Map<String, dynamic> metadataJson, @JsonKey(name: 'created_at')  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _ToolHistoryOutDto():
return $default(_that.id,_that.toolSlug,_that.actionLabel,_that.fileCount,_that.bytesProcessed,_that.bytesSaved,_that.durationMs,_that.metadataJson,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'tool_slug')  String toolSlug, @JsonKey(name: 'action_label')  String actionLabel, @JsonKey(name: 'file_count')  int fileCount, @JsonKey(name: 'bytes_processed')  int bytesProcessed, @JsonKey(name: 'bytes_saved')  int bytesSaved, @JsonKey(name: 'duration_ms')  int durationMs, @JsonKey(name: 'metadata_json')  Map<String, dynamic> metadataJson, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _ToolHistoryOutDto() when $default != null:
return $default(_that.id,_that.toolSlug,_that.actionLabel,_that.fileCount,_that.bytesProcessed,_that.bytesSaved,_that.durationMs,_that.metadataJson,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ToolHistoryOutDto implements ToolHistoryOutDto {
  const _ToolHistoryOutDto({required this.id, @JsonKey(name: 'tool_slug') required this.toolSlug, @JsonKey(name: 'action_label') required this.actionLabel, @JsonKey(name: 'file_count') required this.fileCount, @JsonKey(name: 'bytes_processed') required this.bytesProcessed, @JsonKey(name: 'bytes_saved') required this.bytesSaved, @JsonKey(name: 'duration_ms') required this.durationMs, @JsonKey(name: 'metadata_json') required  Map<String, dynamic> metadataJson, @JsonKey(name: 'created_at') required this.createdAt}): _metadataJson = metadataJson;
  factory _ToolHistoryOutDto.fromJson(Map<String, dynamic> json) => _$ToolHistoryOutDtoFromJson(json);

@override final  String id;
@override@JsonKey(name: 'tool_slug') final  String toolSlug;
@override@JsonKey(name: 'action_label') final  String actionLabel;
@override@JsonKey(name: 'file_count') final  int fileCount;
@override@JsonKey(name: 'bytes_processed') final  int bytesProcessed;
@override@JsonKey(name: 'bytes_saved') final  int bytesSaved;
@override@JsonKey(name: 'duration_ms') final  int durationMs;
 final  Map<String, dynamic> _metadataJson;
@override@JsonKey(name: 'metadata_json') Map<String, dynamic> get metadataJson {
  if (_metadataJson is EqualUnmodifiableMapView) return _metadataJson;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_metadataJson);
}

@override@JsonKey(name: 'created_at') final  DateTime createdAt;

/// Create a copy of ToolHistoryOutDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ToolHistoryOutDtoCopyWith<_ToolHistoryOutDto> get copyWith => __$ToolHistoryOutDtoCopyWithImpl<_ToolHistoryOutDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ToolHistoryOutDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ToolHistoryOutDto&&(identical(other.id, id) || other.id == id)&&(identical(other.toolSlug, toolSlug) || other.toolSlug == toolSlug)&&(identical(other.actionLabel, actionLabel) || other.actionLabel == actionLabel)&&(identical(other.fileCount, fileCount) || other.fileCount == fileCount)&&(identical(other.bytesProcessed, bytesProcessed) || other.bytesProcessed == bytesProcessed)&&(identical(other.bytesSaved, bytesSaved) || other.bytesSaved == bytesSaved)&&(identical(other.durationMs, durationMs) || other.durationMs == durationMs)&&const DeepCollectionEquality().equals(other._metadataJson, _metadataJson)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,toolSlug,actionLabel,fileCount,bytesProcessed,bytesSaved,durationMs,const DeepCollectionEquality().hash(_metadataJson),createdAt);

@override
String toString() {
  return 'ToolHistoryOutDto(id: $id, toolSlug: $toolSlug, actionLabel: $actionLabel, fileCount: $fileCount, bytesProcessed: $bytesProcessed, bytesSaved: $bytesSaved, durationMs: $durationMs, metadataJson: $metadataJson, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ToolHistoryOutDtoCopyWith<$Res> implements $ToolHistoryOutDtoCopyWith<$Res> {
  factory _$ToolHistoryOutDtoCopyWith(_ToolHistoryOutDto value, $Res Function(_ToolHistoryOutDto) _then) = __$ToolHistoryOutDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'tool_slug') String toolSlug,@JsonKey(name: 'action_label') String actionLabel,@JsonKey(name: 'file_count') int fileCount,@JsonKey(name: 'bytes_processed') int bytesProcessed,@JsonKey(name: 'bytes_saved') int bytesSaved,@JsonKey(name: 'duration_ms') int durationMs,@JsonKey(name: 'metadata_json') Map<String, dynamic> metadataJson,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class __$ToolHistoryOutDtoCopyWithImpl<$Res>
    implements _$ToolHistoryOutDtoCopyWith<$Res> {
  __$ToolHistoryOutDtoCopyWithImpl(this._self, this._then);

  final _ToolHistoryOutDto _self;
  final $Res Function(_ToolHistoryOutDto) _then;

/// Create a copy of ToolHistoryOutDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? toolSlug = null,Object? actionLabel = null,Object? fileCount = null,Object? bytesProcessed = null,Object? bytesSaved = null,Object? durationMs = null,Object? metadataJson = null,Object? createdAt = null,}) {
  return _then(_ToolHistoryOutDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,toolSlug: null == toolSlug ? _self.toolSlug : toolSlug // ignore: cast_nullable_to_non_nullable
as String,actionLabel: null == actionLabel ? _self.actionLabel : actionLabel // ignore: cast_nullable_to_non_nullable
as String,fileCount: null == fileCount ? _self.fileCount : fileCount // ignore: cast_nullable_to_non_nullable
as int,bytesProcessed: null == bytesProcessed ? _self.bytesProcessed : bytesProcessed // ignore: cast_nullable_to_non_nullable
as int,bytesSaved: null == bytesSaved ? _self.bytesSaved : bytesSaved // ignore: cast_nullable_to_non_nullable
as int,durationMs: null == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int,metadataJson: null == metadataJson ? _self._metadataJson : metadataJson // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$SyncMessageResponseDto {

 String get message;
/// Create a copy of SyncMessageResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncMessageResponseDtoCopyWith<SyncMessageResponseDto> get copyWith => _$SyncMessageResponseDtoCopyWithImpl<SyncMessageResponseDto>(this as SyncMessageResponseDto, _$identity);

  /// Serializes this SyncMessageResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncMessageResponseDto&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'SyncMessageResponseDto(message: $message)';
}


}

/// @nodoc
abstract mixin class $SyncMessageResponseDtoCopyWith<$Res>  {
  factory $SyncMessageResponseDtoCopyWith(SyncMessageResponseDto value, $Res Function(SyncMessageResponseDto) _then) = _$SyncMessageResponseDtoCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$SyncMessageResponseDtoCopyWithImpl<$Res>
    implements $SyncMessageResponseDtoCopyWith<$Res> {
  _$SyncMessageResponseDtoCopyWithImpl(this._self, this._then);

  final SyncMessageResponseDto _self;
  final $Res Function(SyncMessageResponseDto) _then;

/// Create a copy of SyncMessageResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = null,}) {
  return _then(SyncMessageResponseDto(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SyncMessageResponseDto].
extension SyncMessageResponseDtoPatterns on SyncMessageResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncMessageResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncMessageResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncMessageResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _SyncMessageResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncMessageResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _SyncMessageResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncMessageResponseDto() when $default != null:
return $default(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String message)  $default,) {final _that = this;
switch (_that) {
case _SyncMessageResponseDto():
return $default(_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String message)?  $default,) {final _that = this;
switch (_that) {
case _SyncMessageResponseDto() when $default != null:
return $default(_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SyncMessageResponseDto implements SyncMessageResponseDto {
  const _SyncMessageResponseDto({required this.message});
  factory _SyncMessageResponseDto.fromJson(Map<String, dynamic> json) => _$SyncMessageResponseDtoFromJson(json);

@override final  String message;

/// Create a copy of SyncMessageResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncMessageResponseDtoCopyWith<_SyncMessageResponseDto> get copyWith => __$SyncMessageResponseDtoCopyWithImpl<_SyncMessageResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SyncMessageResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncMessageResponseDto&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'SyncMessageResponseDto(message: $message)';
}


}

/// @nodoc
abstract mixin class _$SyncMessageResponseDtoCopyWith<$Res> implements $SyncMessageResponseDtoCopyWith<$Res> {
  factory _$SyncMessageResponseDtoCopyWith(_SyncMessageResponseDto value, $Res Function(_SyncMessageResponseDto) _then) = __$SyncMessageResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 String message
});




}
/// @nodoc
class __$SyncMessageResponseDtoCopyWithImpl<$Res>
    implements _$SyncMessageResponseDtoCopyWith<$Res> {
  __$SyncMessageResponseDtoCopyWithImpl(this._self, this._then);

  final _SyncMessageResponseDto _self;
  final $Res Function(_SyncMessageResponseDto) _then;

/// Create a copy of SyncMessageResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_SyncMessageResponseDto(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
