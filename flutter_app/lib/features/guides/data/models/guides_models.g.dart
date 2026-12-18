// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'guides_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GuideCategoryDto _$GuideCategoryDtoFromJson(Map<String, dynamic> json) =>
    _GuideCategoryDto(
      slug: json['slug'] as String,
      name: json['name'] as String,
      guideCount: (json['guide_count'] as num).toInt(),
    );

Map<String, dynamic> _$GuideCategoryDtoToJson(_GuideCategoryDto instance) =>
    <String, dynamic>{
      'slug': instance.slug,
      'name': instance.name,
      'guide_count': instance.guideCount,
    };

_GuideBookmarkDto _$GuideBookmarkDtoFromJson(Map<String, dynamic> json) =>
    _GuideBookmarkDto(
      id: json['id'] as String,
      guideSlug: json['guide_slug'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$GuideBookmarkDtoToJson(_GuideBookmarkDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'guide_slug': instance.guideSlug,
      'created_at': instance.createdAt.toIso8601String(),
    };

_GuideProgressDto _$GuideProgressDtoFromJson(Map<String, dynamic> json) =>
    _GuideProgressDto(
      guideSlug: json['guide_slug'] as String,
      completedSteps: (json['completed_steps'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$GuideProgressDtoToJson(_GuideProgressDto instance) =>
    <String, dynamic>{
      'guide_slug': instance.guideSlug,
      'completed_steps': instance.completedSteps,
      'updated_at': instance.updatedAt.toIso8601String(),
    };

_GuideProgressUpdateRequestDto _$GuideProgressUpdateRequestDtoFromJson(
  Map<String, dynamic> json,
) => _GuideProgressUpdateRequestDto(
  completedSteps: (json['completed_steps'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
);

Map<String, dynamic> _$GuideProgressUpdateRequestDtoToJson(
  _GuideProgressUpdateRequestDto instance,
) => <String, dynamic>{'completed_steps': instance.completedSteps};
