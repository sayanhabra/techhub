import 'package:techhub_app/features/ai_document_lab/domain/entities/pdf_summary_entities.dart';

/// DTO mapper for `POST /api/v1/ai/document/pdf-summary`.
abstract final class PdfSummaryDto {
  static PdfSummaryResult fromJson(Map<String, dynamic> json) {
    final rawSections = json['sections'];
    final sections = <PdfSummarySection>[
      if (rawSections is List)
        for (final entry in rawSections)
          if (entry is Map)
            PdfSummarySection(
              heading: entry['heading'] as String? ?? '',
              body: entry['body'] as String? ?? '',
              pageReferences: _intList(entry['page_references']),
            ),
    ];

    final rawTakeaways = json['key_takeaways'];
    final takeaways = <String>[
      if (rawTakeaways is List)
        for (final item in rawTakeaways)
          if (item != null && item.toString().trim().isNotEmpty)
            item.toString().trim(),
    ];

    final metaJson = json['metadata'] is Map
        ? Map<String, dynamic>.from(json['metadata'] as Map)
        : const <String, dynamic>{};

    final usageJson = json['usage'] is Map
        ? Map<String, dynamic>.from(json['usage'] as Map)
        : const <String, dynamic>{};

    return PdfSummaryResult(
      jobId: json['job_id'] as String? ?? '',
      summaryMode: PdfSummaryMode.fromApi(json['summary_mode'] as String?),
      outputLanguageCode: json['output_language'] as String? ?? 'en',
      title: json['title'] as String? ?? '',
      overview: json['overview'] as String? ?? '',
      sections: List<PdfSummarySection>.unmodifiable(sections),
      keyTakeaways: List<String>.unmodifiable(takeaways),
      pageReferences: _intList(json['page_references']),
      uncertaintyNotes: json['uncertainty_notes'] as String?,
      metadata: PdfSummaryDocumentMetadata(
        fileName: metaJson['file_name'] as String? ?? 'document.pdf',
        fileSizeBytes: (metaJson['file_size_bytes'] as num?)?.toInt() ?? 0,
        pageCount: (metaJson['page_count'] as num?)?.toInt() ?? 0,
        extractedChars: (metaJson['extracted_chars'] as num?)?.toInt() ?? 0,
        chunksProcessed: (metaJson['chunks_processed'] as num?)?.toInt() ?? 0,
        isScannedLikely: metaJson['is_scanned_likely'] as bool? ?? false,
        ocrUsed: metaJson['ocr_used'] as bool? ?? false,
        wasTruncated: metaJson['was_truncated'] as bool? ?? false,
        warnings: _stringList(metaJson['warnings']),
      ),
      usage: PdfSummaryUsage(
        provider: usageJson['provider'] as String? ?? 'unknown',
        modelName: usageJson['model_name'] as String? ?? 'unknown',
        isMock: usageJson['is_mock'] as bool? ?? false,
        promptVersion: usageJson['prompt_version'] as String? ?? '',
        inputChars: (usageJson['input_chars'] as num?)?.toInt() ?? 0,
        outputChars: (usageJson['output_chars'] as num?)?.toInt() ?? 0,
        estimatedCostUsd:
            (usageJson['estimated_cost_usd'] as num?)?.toDouble() ?? 0.0,
        creditsCharged: (usageJson['credits_charged'] as num?)?.toInt() ?? 0,
        creditsRemaining:
            (usageJson['credits_remaining'] as num?)?.toInt() ?? 0,
      ),
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now().toUtc(),
    );
  }

  static List<int> _intList(Object? raw) {
    if (raw is! List) return const <int>[];
    return raw.whereType<num>().map((e) => e.toInt()).toList(growable: false);
  }

  static List<String> _stringList(Object? raw) {
    if (raw is! List) return const <String>[];
    return raw
        .where((e) => e != null && e.toString().trim().isNotEmpty)
        .map((e) => e.toString().trim())
        .toList(growable: false);
  }
}
