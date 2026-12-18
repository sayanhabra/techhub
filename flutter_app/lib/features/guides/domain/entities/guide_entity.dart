import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/catalog/data/catalog_models.dart';
import 'package:techhub_app/features/guides/data/models/guides_models.dart';

enum GuidePlatform {
  whatsapp('whatsapp'),
  googleDrive('google_drive'),
  photos('photos'),
  android('android'),
  account('account'),
  files('files'),
  backup('backup'),
  privacy('privacy'),
  instagram('instagram'),
  snapchat('snapchat');

  const GuidePlatform(this.apiValue);
  final String apiValue;

  static GuidePlatform fromApi(String raw) {
    final normalized = raw.trim().toLowerCase();
    for (final value in GuidePlatform.values) {
      if (value.apiValue == normalized ||
          value.name.toLowerCase() == normalized) {
        return value;
      }
    }
    return GuidePlatform.android;
  }
}

enum GuideDifficulty {
  beginner,
  intermediate,
  advanced;

  static GuideDifficulty fromApi(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'intermediate' => GuideDifficulty.intermediate,
      'advanced' => GuideDifficulty.advanced,
      _ => GuideDifficulty.beginner,
    };
  }
}

@immutable
class GuideCategoryEntity {
  const GuideCategoryEntity({
    required this.slug,
    required this.name,
    required this.guideCount,
  });

  final String slug;
  final String name;
  final int guideCount;

  factory GuideCategoryEntity.fromDto(GuideCategoryDto dto) =>
      GuideCategoryEntity(
        slug: dto.slug,
        name: dto.name,
        guideCount: dto.guideCount,
      );
}

@immutable
class GuideStepEntity {
  const GuideStepEntity({
    required this.stepNumber,
    required this.title,
    required this.instruction,
    this.androidSettingsAction,
  });

  final int stepNumber;
  final String title;
  final String instruction;
  final String? androidSettingsAction;

  factory GuideStepEntity.fromDto(GuideStepDto dto) {
    return GuideStepEntity(
      stepNumber: dto.stepNumber,
      title: dto.title,
      instruction: dto.instruction,
      androidSettingsAction: dto.androidSettingsAction,
    );
  }

  Map<String, dynamic> toJson() => {
    'step_number': stepNumber,
    'title': title,
    'instruction': instruction,
    'android_settings_action': androidSettingsAction,
  };

  factory GuideStepEntity.fromJson(Map<String, dynamic> json) {
    return GuideStepEntity(
      stepNumber: (json['step_number'] as num?)?.toInt() ?? 1,
      title: json['title'] as String? ?? '',
      instruction: json['instruction'] as String? ?? '',
      androidSettingsAction: json['android_settings_action'] as String?,
    );
  }
}

/// Domain entity representing a step-by-step multilingual recovery/safety guide.
@immutable
class GuideEntity {
  const GuideEntity({
    required this.id,
    required this.slug,
    required this.platform,
    this.categorySlug = 'android-data-recovery',
    this.categoryName = 'Android Data Recovery',
    required this.title,
    required this.summary,
    required this.disclaimer,
    this.difficulty = GuideDifficulty.beginner,
    this.estimatedReadMinutes = 4,
    this.isFeatured = false,
    this.coverImageRef,
    required this.steps,
    this.warnings = const <String>[],
    this.prerequisites = const <String>[],
    this.relatedSlugs = const <String>[],
    required this.androidMinSdk,
    required this.sortOrder,
    this.requestedLanguage = 'en',
    this.actualLanguage = 'en',
    this.isFallbackLanguage = false,
    required this.updatedAt,
    this.cachedAt,
  });

  final String id;
  final String slug;
  final GuidePlatform platform;
  final String categorySlug;
  final String categoryName;
  final String title;
  final String summary;
  final String disclaimer;
  final GuideDifficulty difficulty;
  final int estimatedReadMinutes;
  final bool isFeatured;
  final String? coverImageRef;
  final List<GuideStepEntity> steps;
  final List<String> warnings;
  final List<String> prerequisites;
  final List<String> relatedSlugs;
  final int androidMinSdk;
  final int sortOrder;
  final String requestedLanguage;
  final String actualLanguage;
  final bool isFallbackLanguage;
  final DateTime updatedAt;
  final DateTime? cachedAt;

  factory GuideEntity.fromDto(RecoveryGuideDto dto, {DateTime? cachedAt}) {
    final sortedSteps =
        dto.stepsJson.map(GuideStepEntity.fromDto).toList(growable: false)
          ..sort((a, b) => a.stepNumber.compareTo(b.stepNumber));
    return GuideEntity(
      id: dto.id,
      slug: dto.slug,
      platform: GuidePlatform.fromApi(dto.platform),
      categorySlug: dto.categorySlug,
      categoryName: dto.categoryName,
      title: dto.title,
      summary: dto.summary,
      disclaimer: dto.disclaimer,
      difficulty: GuideDifficulty.fromApi(dto.difficulty),
      estimatedReadMinutes: dto.estimatedReadMinutes,
      isFeatured: dto.isFeatured,
      coverImageRef: dto.coverImageRef,
      steps: sortedSteps,
      warnings: List<String>.unmodifiable(dto.warningsJson),
      prerequisites: List<String>.unmodifiable(dto.prerequisitesJson),
      relatedSlugs: List<String>.unmodifiable(dto.relatedSlugsJson),
      androidMinSdk: dto.androidMinSdk,
      sortOrder: dto.sortOrder,
      requestedLanguage: dto.requestedLanguage,
      actualLanguage: dto.actualLanguage,
      isFallbackLanguage: dto.isFallbackLanguage,
      updatedAt: dto.updatedAt.toUtc(),
      cachedAt: cachedAt?.toUtc(),
    );
  }
}

@immutable
class GuidesFetchResult {
  const GuidesFetchResult({
    required this.guides,
    required this.isFromCache,
    this.total,
    this.hasMore = false,
    this.lastUpdatedAt,
    this.errorMessage,
  });

  final List<GuideEntity> guides;
  final bool isFromCache;
  final int? total;
  final bool hasMore;
  final DateTime? lastUpdatedAt;
  final String? errorMessage;
}

@immutable
class GuideDetailFetchResult {
  const GuideDetailFetchResult({
    required this.guide,
    required this.isFromCache,
  });

  final GuideEntity guide;
  final bool isFromCache;
}
