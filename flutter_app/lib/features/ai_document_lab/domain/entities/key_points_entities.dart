import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/pdf_summary_entities.dart';

/// Supported input sources for Important Point Extractor.
enum ExtractionInputType {
  pdf('pdf'),
  text('text'),
  documentSession('document_session');

  const ExtractionInputType(this.apiValue);
  final String apiValue;
}

/// Multi-selectable extraction modes matching the backend contract.
enum ExtractionMode {
  keyPoints('key_points'),
  factsAndFigures('facts_and_figures'),
  datesAndDeadlines('dates_and_deadlines'),
  actionItems('action_items'),
  namesAndEntities('names_and_entities'),
  decisionsAndConclusions('decisions_and_conclusions'),
  risksAndConcerns('risks_and_concerns'),
  custom('custom');

  const ExtractionMode(this.apiValue);
  final String apiValue;

  static ExtractionMode? fromApi(String? value) {
    for (final mode in values) {
      if (mode.apiValue == value) return mode;
    }
    return null;
  }
}

enum ExtractionConfidence {
  explicit,
  inferred,
  uncertain;

  static ExtractionConfidence fromApi(String? value) {
    return switch (value) {
      'inferred' => ExtractionConfidence.inferred,
      'uncertain' => ExtractionConfidence.uncertain,
      _ => ExtractionConfidence.explicit,
    };
  }
}

enum KeyPointsStep {
  idle,
  picking,
  processing,
  result,
  error,
}

@immutable
class ExtractionSourceRef {
  const ExtractionSourceRef({
    required this.label,
    this.pageNumbers = const [],
    this.excerpt,
  });

  final String label;
  final List<int> pageNumbers;
  final String? excerpt;
}

@immutable
class ExtractedPointItem {
  const ExtractedPointItem({
    required this.itemId,
    required this.text,
    this.label,
    this.dateValue,
    this.owner,
    this.isInferred = false,
    this.confidence = ExtractionConfidence.explicit,
    this.sourcePages = const [],
    this.sourceRef,
  });

  final String itemId;
  final String text;
  final String? label;
  final String? dateValue;
  final String? owner;
  final bool isInferred;
  final ExtractionConfidence confidence;
  final List<int> sourcePages;
  final ExtractionSourceRef? sourceRef;

  String toCopyText() {
    final buffer = StringBuffer(text);
    final meta = <String>[
      if (dateValue != null && dateValue!.isNotEmpty) 'Date: $dateValue',
      if (owner != null && owner!.isNotEmpty) 'Owner: $owner',
      if (isInferred) 'Inferred',
      if (confidence == ExtractionConfidence.uncertain) 'Uncertain',
      if (sourceRef != null && sourceRef!.label.isNotEmpty) sourceRef!.label,
    ];
    if (meta.isNotEmpty) {
      buffer.write(' (${meta.join(' • ')})');
    }
    return buffer.toString();
  }
}

@immutable
class ExtractedCategoryGroup {
  const ExtractedCategoryGroup({
    required this.mode,
    required this.title,
    this.items = const [],
    this.isEmpty = false,
    this.notes,
  });

  final ExtractionMode mode;
  final String title;
  final List<ExtractedPointItem> items;
  final bool isEmpty;
  final String? notes;
}

@immutable
class ExtractPointsSourceInfo {
  const ExtractPointsSourceInfo({
    required this.inputType,
    required this.sourceName,
    this.fileSizeBytes,
    this.pageCount = 0,
    this.extractedChars = 0,
    this.chunksProcessed = 0,
    this.isScannedLikely = false,
    this.ocrUsed = false,
    this.wasTruncated = false,
    this.warnings = const [],
  });

  final ExtractionInputType inputType;
  final String sourceName;
  final int? fileSizeBytes;
  final int pageCount;
  final int extractedChars;
  final int chunksProcessed;
  final bool isScannedLikely;
  final bool ocrUsed;
  final bool wasTruncated;
  final List<String> warnings;

  String? get formattedSize {
    final bytes = fileSizeBytes;
    if (bytes == null || bytes <= 0) return null;
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}

@immutable
class ExtractPointsUsage {
  const ExtractPointsUsage({
    required this.provider,
    required this.modelName,
    required this.isMock,
    required this.promptVersion,
    required this.creditsCharged,
    required this.creditsRemaining,
  });

  final String provider;
  final String modelName;
  final bool isMock;
  final String promptVersion;
  final int creditsCharged;
  final int creditsRemaining;
}

@immutable
class ExtractPointsResult {
  const ExtractPointsResult({
    required this.jobId,
    required this.outputLanguageCode,
    required this.selectedModes,
    required this.categories,
    required this.totalItems,
    required this.duplicatesRemoved,
    required this.source,
    required this.usage,
    required this.createdAt,
    this.uncertaintyNotes,
  });

  final String jobId;
  final String outputLanguageCode;
  final List<ExtractionMode> selectedModes;
  final List<ExtractedCategoryGroup> categories;
  final int totalItems;
  final int duplicatesRemoved;
  final String? uncertaintyNotes;
  final ExtractPointsSourceInfo source;
  final ExtractPointsUsage usage;
  final DateTime createdAt;

  /// Formats all extracted categories into a clean shareable/exportable text report.
  String toPlainTextReport() {
    final buffer = StringBuffer()
      ..writeln('Important Points — ${source.sourceName}')
      ..writeln(
        'Items: $totalItems'
        '${duplicatesRemoved > 0 ? ' • Duplicates removed: $duplicatesRemoved' : ''}',
      )
      ..writeln();

    for (final cat in categories) {
      buffer.writeln('## ${cat.title}');
      if (cat.isEmpty || cat.items.isEmpty) {
        buffer.writeln('No items found in this category.');
      } else {
        for (final item in cat.items) {
          buffer.writeln('- ${item.toCopyText()}');
        }
      }
      if (cat.notes != null && cat.notes!.isNotEmpty) {
        buffer.writeln('Note: ${cat.notes}');
      }
      buffer.writeln();
    }

    if (uncertaintyNotes != null && uncertaintyNotes!.isNotEmpty) {
      buffer
        ..writeln('Notes & Caveats:')
        ..writeln(uncertaintyNotes);
    }
    return buffer.toString().trim();
  }
}

/// Immutable state driving the Important Point Extractor workspace.
@immutable
class KeyPointsState {
  const KeyPointsState({
    this.step = KeyPointsStep.idle,
    this.inputType = ExtractionInputType.pdf,
    this.selectedDocument,
    this.pastedText = '',
    this.selectedSessionId,
    this.selectedSessionName,
    this.selectedModes = const {ExtractionMode.keyPoints},
    this.customInstruction = '',
    this.outputLanguageCode = 'en',
    this.result,
    this.errorMessage,
    this.errorCode,
  });

  final KeyPointsStep step;
  final ExtractionInputType inputType;
  final SelectedPdfDocument? selectedDocument;
  final String pastedText;
  final String? selectedSessionId;
  final String? selectedSessionName;
  final Set<ExtractionMode> selectedModes;
  final String customInstruction;
  final String outputLanguageCode;
  final ExtractPointsResult? result;
  final String? errorMessage;
  final String? errorCode;

  bool get canGenerate {
    if (step == KeyPointsStep.processing || step == KeyPointsStep.picking) {
      return false;
    }
    if (selectedModes.isEmpty) return false;
    if (selectedModes.contains(ExtractionMode.custom) &&
        customInstruction.trim().isEmpty) {
      return false;
    }
    return switch (inputType) {
      ExtractionInputType.pdf =>
        selectedDocument != null && !selectedDocument!.isEncrypted,
      ExtractionInputType.text => pastedText.trim().isNotEmpty,
      ExtractionInputType.documentSession =>
        selectedSessionId != null && selectedSessionId!.isNotEmpty,
    };
  }

  KeyPointsState copyWith({
    KeyPointsStep? step,
    ExtractionInputType? inputType,
    SelectedPdfDocument? selectedDocument,
    bool clearDocument = false,
    String? pastedText,
    String? selectedSessionId,
    String? selectedSessionName,
    bool clearSessionSelection = false,
    Set<ExtractionMode>? selectedModes,
    String? customInstruction,
    String? outputLanguageCode,
    ExtractPointsResult? result,
    bool clearResult = false,
    String? errorMessage,
    String? errorCode,
    bool clearError = false,
  }) {
    return KeyPointsState(
      step: step ?? this.step,
      inputType: inputType ?? this.inputType,
      selectedDocument: clearDocument
          ? null
          : (selectedDocument ?? this.selectedDocument),
      pastedText: pastedText ?? this.pastedText,
      selectedSessionId: clearSessionSelection
          ? null
          : (selectedSessionId ?? this.selectedSessionId),
      selectedSessionName: clearSessionSelection
          ? null
          : (selectedSessionName ?? this.selectedSessionName),
      selectedModes: selectedModes ?? this.selectedModes,
      customInstruction: customInstruction ?? this.customInstruction,
      outputLanguageCode: outputLanguageCode ?? this.outputLanguageCode,
      result: clearResult ? null : (result ?? this.result),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorCode: clearError ? null : (errorCode ?? this.errorCode),
    );
  }
}
