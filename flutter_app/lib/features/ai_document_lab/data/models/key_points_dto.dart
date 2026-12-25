import 'package:techhub_app/features/ai_document_lab/domain/entities/key_points_entities.dart';

/// Defensive JSON parser for `POST /api/v1/ai/document/extract-points`.
abstract final class KeyPointsDto {
  static ExtractPointsResult fromJson(Map<String, dynamic> json) {
    final rawModes = json['selected_modes'] as List<dynamic>? ?? const [];
    final selectedModes = rawModes
        .whereType<String>()
        .map(ExtractionMode.fromApi)
        .whereType<ExtractionMode>()
        .toList(growable: false);

    final rawCategories = json['categories'] as List<dynamic>? ?? const [];
    final categories = rawCategories
        .whereType<Map<String, dynamic>>()
        .map(_categoryFromJson)
        .whereType<ExtractedCategoryGroup>()
        .toList(growable: false);

    final sourceMap =
        json['source'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final usageMap =
        json['usage'] as Map<String, dynamic>? ?? const <String, dynamic>{};

    return ExtractPointsResult(
      jobId: json['job_id'] as String? ?? '',
      outputLanguageCode: json['output_language'] as String? ?? 'en',
      selectedModes: selectedModes,
      categories: categories,
      totalItems: (json['total_items'] as num?)?.toInt() ?? 0,
      duplicatesRemoved: (json['duplicates_removed'] as num?)?.toInt() ?? 0,
      uncertaintyNotes: _cleanOptional(json['uncertainty_notes']),
      source: _sourceFromJson(sourceMap),
      usage: _usageFromJson(usageMap),
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  static ExtractedCategoryGroup? _categoryFromJson(Map<String, dynamic> json) {
    final mode = ExtractionMode.fromApi(json['mode'] as String?);
    if (mode == null) return null;
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    final items = rawItems
        .whereType<Map<String, dynamic>>()
        .map(_itemFromJson)
        .toList(growable: false);
    return ExtractedCategoryGroup(
      mode: mode,
      title: json['title'] as String? ?? mode.apiValue,
      items: items,
      isEmpty: (json['is_empty'] as bool?) ?? items.isEmpty,
      notes: _cleanOptional(json['notes']),
    );
  }

  static ExtractedPointItem _itemFromJson(Map<String, dynamic> json) {
    final refMap = json['source_ref'];
    ExtractionSourceRef? sourceRef;
    if (refMap is Map<String, dynamic>) {
      sourceRef = ExtractionSourceRef(
        label: refMap['label'] as String? ?? '',
        pageNumbers: _readIntList(refMap['page_numbers']),
        excerpt: _cleanOptional(refMap['excerpt']),
      );
    }
    return ExtractedPointItem(
      itemId: json['item_id'] as String? ?? '',
      text: json['text'] as String? ?? '',
      label: _cleanOptional(json['label']),
      dateValue: _cleanOptional(json['date_value']),
      owner: _cleanOptional(json['owner']),
      isInferred: json['is_inferred'] as bool? ?? false,
      confidence: ExtractionConfidence.fromApi(json['confidence'] as String?),
      sourcePages: _readIntList(json['source_pages']),
      sourceRef: sourceRef,
    );
  }

  static ExtractPointsSourceInfo _sourceFromJson(Map<String, dynamic> json) {
    final rawInputType = json['input_type'] as String? ?? 'pdf';
    final inputType = switch (rawInputType) {
      'text' => ExtractionInputType.text,
      'document_session' => ExtractionInputType.documentSession,
      _ => ExtractionInputType.pdf,
    };
    return ExtractPointsSourceInfo(
      inputType: inputType,
      sourceName: json['source_name'] as String? ?? 'Document',
      fileSizeBytes: (json['file_size_bytes'] as num?)?.toInt(),
      pageCount: (json['page_count'] as num?)?.toInt() ?? 0,
      extractedChars: (json['extracted_chars'] as num?)?.toInt() ?? 0,
      chunksProcessed: (json['chunks_processed'] as num?)?.toInt() ?? 0,
      isScannedLikely: json['is_scanned_likely'] as bool? ?? false,
      ocrUsed: json['ocr_used'] as bool? ?? false,
      wasTruncated: json['was_truncated'] as bool? ?? false,
      warnings: _readStringList(json['warnings']),
    );
  }

  static ExtractPointsUsage _usageFromJson(Map<String, dynamic> json) {
    return ExtractPointsUsage(
      provider: json['provider'] as String? ?? 'unknown',
      modelName: json['model_name'] as String? ?? '',
      isMock: json['is_mock'] as bool? ?? false,
      promptVersion: json['prompt_version'] as String? ?? '1.0.0',
      creditsCharged: (json['credits_charged'] as num?)?.toInt() ?? 0,
      creditsRemaining: (json['credits_remaining'] as num?)?.toInt() ?? 0,
    );
  }

  static String? _cleanOptional(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static List<String> _readStringList(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<String>()
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
  }

  static List<int> _readIntList(Object? value) {
    if (value is! List) return const [];
    return value.whereType<num>().map((e) => e.toInt()).toList(growable: false);
  }
}
