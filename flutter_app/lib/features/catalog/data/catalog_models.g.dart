// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CatalogCategoryDto _$CatalogCategoryDtoFromJson(Map<String, dynamic> json) =>
    _CatalogCategoryDto(
      id: json['id'] as String,
      slug: json['slug'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      iconName: json['icon_name'] as String,
      accentHex: json['accent_hex'] as String,
      sortOrder: (json['sort_order'] as num).toInt(),
      isActive: json['is_active'] as bool,
    );

Map<String, dynamic> _$CatalogCategoryDtoToJson(_CatalogCategoryDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'name': instance.name,
      'description': instance.description,
      'icon_name': instance.iconName,
      'accent_hex': instance.accentHex,
      'sort_order': instance.sortOrder,
      'is_active': instance.isActive,
    };

_CatalogToolDto _$CatalogToolDtoFromJson(Map<String, dynamic> json) =>
    _CatalogToolDto(
      id: json['id'] as String,
      categoryId: json['category_id'] as String,
      slug: json['slug'] as String,
      name: json['name'] as String,
      shortDescription: json['short_description'] as String,
      iconName: json['icon_name'] as String,
      executionMode: json['execution_mode'] as String,
      isPremium: json['is_premium'] as bool,
      isFeatured: json['is_featured'] as bool,
      isActive: json['is_active'] as bool,
      minAppVersion: json['min_app_version'] as String,
      sortOrder: (json['sort_order'] as num).toInt(),
      configJson: json['config_json'] as Map<String, dynamic>,
    );

Map<String, dynamic> _$CatalogToolDtoToJson(_CatalogToolDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category_id': instance.categoryId,
      'slug': instance.slug,
      'name': instance.name,
      'short_description': instance.shortDescription,
      'icon_name': instance.iconName,
      'execution_mode': instance.executionMode,
      'is_premium': instance.isPremium,
      'is_featured': instance.isFeatured,
      'is_active': instance.isActive,
      'min_app_version': instance.minAppVersion,
      'sort_order': instance.sortOrder,
      'config_json': instance.configJson,
    };

_FeatureFlagDto _$FeatureFlagDtoFromJson(Map<String, dynamic> json) =>
    _FeatureFlagDto(
      key: json['key'] as String,
      isEnabled: json['is_enabled'] as bool,
      description: json['description'] as String,
      payloadJson: json['payload_json'] as Map<String, dynamic>,
    );

Map<String, dynamic> _$FeatureFlagDtoToJson(_FeatureFlagDto instance) =>
    <String, dynamic>{
      'key': instance.key,
      'is_enabled': instance.isEnabled,
      'description': instance.description,
      'payload_json': instance.payloadJson,
    };

_CatalogBootstrapDto _$CatalogBootstrapDtoFromJson(Map<String, dynamic> json) =>
    _CatalogBootstrapDto(
      categories: (json['categories'] as List<dynamic>)
          .map((e) => CatalogCategoryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      tools: (json['tools'] as List<dynamic>)
          .map((e) => CatalogToolDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      featureFlags: (json['feature_flags'] as Map<String, dynamic>).map(
        (k, e) =>
            MapEntry(k, FeatureFlagDto.fromJson(e as Map<String, dynamic>)),
      ),
      themePalette: Map<String, String>.from(json['theme_palette'] as Map),
    );

Map<String, dynamic> _$CatalogBootstrapDtoToJson(
  _CatalogBootstrapDto instance,
) => <String, dynamic>{
  'categories': instance.categories,
  'tools': instance.tools,
  'feature_flags': instance.featureFlags,
  'theme_palette': instance.themePalette,
};

_GuideStepDto _$GuideStepDtoFromJson(Map<String, dynamic> json) =>
    _GuideStepDto(
      stepNumber: (json['step_number'] as num).toInt(),
      title: json['title'] as String,
      instruction: json['instruction'] as String,
      androidSettingsAction: json['android_settings_action'] as String?,
    );

Map<String, dynamic> _$GuideStepDtoToJson(_GuideStepDto instance) =>
    <String, dynamic>{
      'step_number': instance.stepNumber,
      'title': instance.title,
      'instruction': instance.instruction,
      'android_settings_action': instance.androidSettingsAction,
    };

_RecoveryGuideDto _$RecoveryGuideDtoFromJson(Map<String, dynamic> json) =>
    _RecoveryGuideDto(
      id: json['id'] as String,
      slug: json['slug'] as String,
      platform: json['platform'] as String,
      categorySlug: json['category_slug'] as String? ?? 'android-data-recovery',
      categoryName: json['category_name'] as String? ?? 'Android Data Recovery',
      title: json['title'] as String,
      summary: json['summary'] as String,
      disclaimer: json['disclaimer'] as String,
      difficulty: json['difficulty'] as String? ?? 'beginner',
      estimatedReadMinutes:
          (json['estimated_read_minutes'] as num?)?.toInt() ?? 4,
      isFeatured: json['is_featured'] as bool? ?? false,
      coverImageRef: json['cover_image_ref'] as String?,
      stepsJson: (json['steps_json'] as List<dynamic>)
          .map((e) => GuideStepDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      warningsJson:
          (json['warnings_json'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      prerequisitesJson:
          (json['prerequisites_json'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      relatedSlugsJson:
          (json['related_slugs_json'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      androidMinSdk: (json['android_min_sdk'] as num).toInt(),
      sortOrder: (json['sort_order'] as num).toInt(),
      requestedLanguage: json['requested_language'] as String? ?? 'en',
      actualLanguage: json['actual_language'] as String? ?? 'en',
      isFallbackLanguage: json['is_fallback_language'] as bool? ?? false,
      availableLanguages:
          (json['available_languages'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>['en'],
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$RecoveryGuideDtoToJson(_RecoveryGuideDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'platform': instance.platform,
      'category_slug': instance.categorySlug,
      'category_name': instance.categoryName,
      'title': instance.title,
      'summary': instance.summary,
      'disclaimer': instance.disclaimer,
      'difficulty': instance.difficulty,
      'estimated_read_minutes': instance.estimatedReadMinutes,
      'is_featured': instance.isFeatured,
      'cover_image_ref': instance.coverImageRef,
      'steps_json': instance.stepsJson,
      'warnings_json': instance.warningsJson,
      'prerequisites_json': instance.prerequisitesJson,
      'related_slugs_json': instance.relatedSlugsJson,
      'android_min_sdk': instance.androidMinSdk,
      'sort_order': instance.sortOrder,
      'requested_language': instance.requestedLanguage,
      'actual_language': instance.actualLanguage,
      'is_fallback_language': instance.isFallbackLanguage,
      'available_languages': instance.availableLanguages,
      'updated_at': instance.updatedAt.toIso8601String(),
    };
