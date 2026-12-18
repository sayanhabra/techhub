import 'package:freezed_annotation/freezed_annotation.dart';

part 'catalog_models.freezed.dart';
part 'catalog_models.g.dart';

/// Backend catalog category DTO matching FastAPI `CategoryOut`.
@freezed
abstract class CatalogCategoryDto with _$CatalogCategoryDto {
  const factory CatalogCategoryDto({
    required String id,
    required String slug,
    required String name,
    required String description,
    @JsonKey(name: 'icon_name') required String iconName,
    @JsonKey(name: 'accent_hex') required String accentHex,
    @JsonKey(name: 'sort_order') required int sortOrder,
    @JsonKey(name: 'is_active') required bool isActive,
  }) = _CatalogCategoryDto;

  factory CatalogCategoryDto.fromJson(Map<String, dynamic> json) =>
      _$CatalogCategoryDtoFromJson(json);
}

/// Backend catalog tool DTO matching FastAPI `ToolOut`.
@freezed
abstract class CatalogToolDto with _$CatalogToolDto {
  const factory CatalogToolDto({
    required String id,
    @JsonKey(name: 'category_id') required String categoryId,
    required String slug,
    required String name,
    @JsonKey(name: 'short_description') required String shortDescription,
    @JsonKey(name: 'icon_name') required String iconName,
    @JsonKey(name: 'execution_mode') required String executionMode,
    @JsonKey(name: 'is_premium') required bool isPremium,
    @JsonKey(name: 'is_featured') required bool isFeatured,
    @JsonKey(name: 'is_active') required bool isActive,
    @JsonKey(name: 'min_app_version') required String minAppVersion,
    @JsonKey(name: 'sort_order') required int sortOrder,
    @JsonKey(name: 'config_json') required Map<String, dynamic> configJson,
  }) = _CatalogToolDto;

  factory CatalogToolDto.fromJson(Map<String, dynamic> json) =>
      _$CatalogToolDtoFromJson(json);
}

/// Backend remote feature flag DTO matching FastAPI `FeatureFlagOut`.
@freezed
abstract class FeatureFlagDto with _$FeatureFlagDto {
  const factory FeatureFlagDto({
    required String key,
    @JsonKey(name: 'is_enabled') required bool isEnabled,
    required String description,
    @JsonKey(name: 'payload_json') required Map<String, dynamic> payloadJson,
  }) = _FeatureFlagDto;

  factory FeatureFlagDto.fromJson(Map<String, dynamic> json) =>
      _$FeatureFlagDtoFromJson(json);
}

/// Backend bootstrap DTO matching FastAPI `BootstrapResponse`.
@freezed
abstract class CatalogBootstrapDto with _$CatalogBootstrapDto {
  const factory CatalogBootstrapDto({
    required List<CatalogCategoryDto> categories,
    required List<CatalogToolDto> tools,
    @JsonKey(name: 'feature_flags')
    required Map<String, FeatureFlagDto> featureFlags,
    @JsonKey(name: 'theme_palette') required Map<String, String> themePalette,
  }) = _CatalogBootstrapDto;

  factory CatalogBootstrapDto.fromJson(Map<String, dynamic> json) =>
      _$CatalogBootstrapDtoFromJson(json);
}

/// Guide step DTO matching FastAPI `GuideStep`.
@freezed
abstract class GuideStepDto with _$GuideStepDto {
  const factory GuideStepDto({
    @JsonKey(name: 'step_number') required int stepNumber,
    required String title,
    required String instruction,
    @JsonKey(name: 'android_settings_action') String? androidSettingsAction,
  }) = _GuideStepDto;

  factory GuideStepDto.fromJson(Map<String, dynamic> json) =>
      _$GuideStepDtoFromJson(json);
}

/// Recovery guide DTO matching FastAPI `RecoveryGuideOut`.
@freezed
abstract class RecoveryGuideDto with _$RecoveryGuideDto {
  const factory RecoveryGuideDto({
    required String id,
    required String slug,
    required String platform,
    @JsonKey(name: 'category_slug')
    @Default('android-data-recovery')
    String categorySlug,
    @JsonKey(name: 'category_name')
    @Default('Android Data Recovery')
    String categoryName,
    required String title,
    required String summary,
    required String disclaimer,
    @Default('beginner') String difficulty,
    @JsonKey(name: 'estimated_read_minutes')
    @Default(4)
    int estimatedReadMinutes,
    @JsonKey(name: 'is_featured') @Default(false) bool isFeatured,
    @JsonKey(name: 'cover_image_ref') String? coverImageRef,
    @JsonKey(name: 'steps_json') required List<GuideStepDto> stepsJson,
    @JsonKey(name: 'warnings_json')
    @Default(<String>[])
    List<String> warningsJson,
    @JsonKey(name: 'prerequisites_json')
    @Default(<String>[])
    List<String> prerequisitesJson,
    @JsonKey(name: 'related_slugs_json')
    @Default(<String>[])
    List<String> relatedSlugsJson,
    @JsonKey(name: 'android_min_sdk') required int androidMinSdk,
    @JsonKey(name: 'sort_order') required int sortOrder,
    @JsonKey(name: 'requested_language')
    @Default('en')
    String requestedLanguage,
    @JsonKey(name: 'actual_language') @Default('en') String actualLanguage,
    @JsonKey(name: 'is_fallback_language')
    @Default(false)
    bool isFallbackLanguage,
    @JsonKey(name: 'available_languages')
    @Default(<String>['en'])
    List<String> availableLanguages,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _RecoveryGuideDto;

  factory RecoveryGuideDto.fromJson(Map<String, dynamic> json) =>
      _$RecoveryGuideDtoFromJson(json);
}
