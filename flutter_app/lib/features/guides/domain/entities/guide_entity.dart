import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/catalog/data/catalog_models.dart';

enum GuidePlatform {
  whatsapp,
  instagram,
  snapchat,
  android;

  static GuidePlatform fromApi(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'whatsapp' => GuidePlatform.whatsapp,
      'instagram' => GuidePlatform.instagram,
      'snapchat' => GuidePlatform.snapchat,
      _ => GuidePlatform.android,
    };
  }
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

/// Domain entity representing a step-by-step recovery or backup guide.
@immutable
class GuideEntity {
  const GuideEntity({
    required this.id,
    required this.slug,
    required this.platform,
    required this.title,
    required this.summary,
    required this.disclaimer,
    required this.steps,
    required this.androidMinSdk,
    required this.sortOrder,
    required this.updatedAt,
    this.cachedAt,
  });

  final String id;
  final String slug;
  final GuidePlatform platform;
  final String title;
  final String summary;
  final String disclaimer;
  final List<GuideStepEntity> steps;
  final int androidMinSdk;
  final int sortOrder;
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
      title: dto.title,
      summary: dto.summary,
      disclaimer: dto.disclaimer,
      steps: sortedSteps,
      androidMinSdk: dto.androidMinSdk,
      sortOrder: dto.sortOrder,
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
    this.lastUpdatedAt,
    this.errorMessage,
  });

  final List<GuideEntity> guides;
  final bool isFromCache;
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
