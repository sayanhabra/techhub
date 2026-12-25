import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/document_lab_contracts.dart';

/// Supported AI PDF Summary styles matching backend `SummaryMode`.
enum PdfSummaryMode {
  short('short'),
  detailed('detailed'),
  bulletPoints('bullet_points'),
  keyTakeaways('key_takeaways');

  const PdfSummaryMode(this.apiValue);

  final String apiValue;

  static PdfSummaryMode fromApi(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'detailed' => PdfSummaryMode.detailed,
      'bullet_points' => PdfSummaryMode.bulletPoints,
      'key_takeaways' => PdfSummaryMode.keyTakeaways,
      _ => PdfSummaryMode.short,
    };
  }
}

/// User-selected PDF file metadata captured locally before explicit upload.
@immutable
class SelectedPdfDocument {
  const SelectedPdfDocument({
    required this.filePath,
    required this.fileName,
    required this.fileSizeBytes,
    this.pageCount,
    this.isEncrypted = false,
  });

  final String filePath;
  final String fileName;
  final int fileSizeBytes;
  final int? pageCount;
  final bool isEncrypted;

  String get formattedSize {
    if (fileSizeBytes < 1024) return '$fileSizeBytes B';
    if (fileSizeBytes < 1024 * 1024) {
      return '${(fileSizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  DocumentMetadata toMetadata() => DocumentMetadata(
    fileName: fileName,
    sizeBytes: fileSizeBytes,
    mimeType: 'application/pdf',
    pageCount: pageCount,
  );
}

/// Configuration selected by the user before confirming AI summarization.
@immutable
class PdfSummaryConfig {
  const PdfSummaryConfig({
    this.mode = PdfSummaryMode.short,
    this.outputLanguageCode = 'en',
    this.customInstruction = '',
  });

  final PdfSummaryMode mode;
  final String outputLanguageCode;
  final String customInstruction;

  static const int maxCustomInstructionLength = 300;

  PdfSummaryConfig copyWith({
    PdfSummaryMode? mode,
    String? outputLanguageCode,
    String? customInstruction,
  }) {
    return PdfSummaryConfig(
      mode: mode ?? this.mode,
      outputLanguageCode: outputLanguageCode ?? this.outputLanguageCode,
      customInstruction: customInstruction ?? this.customInstruction,
    );
  }
}

/// Structured summary section returned by the backend.
@immutable
class PdfSummarySection {
  const PdfSummarySection({
    required this.heading,
    required this.body,
    this.pageReferences = const <int>[],
  });

  final String heading;
  final String body;
  final List<int> pageReferences;
}

/// Backend usage & cost metadata for transparency.
@immutable
class PdfSummaryUsage {
  const PdfSummaryUsage({
    required this.provider,
    required this.modelName,
    required this.isMock,
    required this.promptVersion,
    required this.inputChars,
    required this.outputChars,
    required this.estimatedCostUsd,
    required this.creditsCharged,
    required this.creditsRemaining,
  });

  final String provider;
  final String modelName;
  final bool isMock;
  final String promptVersion;
  final int inputChars;
  final int outputChars;
  final double estimatedCostUsd;
  final int creditsCharged;
  final int creditsRemaining;
}

/// Backend-returned document processing metadata.
@immutable
class PdfSummaryDocumentMetadata {
  const PdfSummaryDocumentMetadata({
    required this.fileName,
    required this.fileSizeBytes,
    required this.pageCount,
    required this.extractedChars,
    required this.chunksProcessed,
    this.isScannedLikely = false,
    this.ocrUsed = false,
    this.wasTruncated = false,
    this.warnings = const <String>[],
  });

  final String fileName;
  final int fileSizeBytes;
  final int pageCount;
  final int extractedChars;
  final int chunksProcessed;
  final bool isScannedLikely;
  final bool ocrUsed;
  final bool wasTruncated;
  final List<String> warnings;
}

/// Complete structured AI PDF Summary result.
@immutable
class PdfSummaryResult {
  const PdfSummaryResult({
    required this.jobId,
    required this.summaryMode,
    required this.outputLanguageCode,
    required this.title,
    required this.overview,
    required this.sections,
    required this.keyTakeaways,
    required this.pageReferences,
    required this.metadata,
    required this.usage,
    required this.createdAt,
    this.uncertaintyNotes,
  });

  final String jobId;
  final PdfSummaryMode summaryMode;
  final String outputLanguageCode;
  final String title;
  final String overview;
  final List<PdfSummarySection> sections;
  final List<String> keyTakeaways;
  final List<int> pageReferences;
  final String? uncertaintyNotes;
  final PdfSummaryDocumentMetadata metadata;
  final PdfSummaryUsage usage;
  final DateTime createdAt;

  /// Formats the structured summary as clean plain text for Copy & Share actions.
  String toShareableText({
    required String overviewLabel,
    required String takeawaysLabel,
    required String notesLabel,
    required String pagesPrefix,
  }) {
    final buffer = StringBuffer()
      ..writeln(title)
      ..writeln()
      ..writeln(overviewLabel)
      ..writeln(overview);

    for (final section in sections) {
      buffer.writeln();
      final pageSuffix = section.pageReferences.isEmpty
          ? ''
          : ' ($pagesPrefix ${section.pageReferences.join(', ')})';
      buffer
        ..writeln('${section.heading}$pageSuffix')
        ..writeln(section.body);
    }

    if (keyTakeaways.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln(takeawaysLabel);
      for (final point in keyTakeaways) {
        buffer.writeln('• $point');
      }
    }

    if (uncertaintyNotes != null && uncertaintyNotes!.trim().isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('$notesLabel: $uncertaintyNotes');
    }

    return buffer.toString().trim();
  }
}

/// Workflow step for the AI PDF Summary screen.
enum PdfSummaryStep {
  idle,
  picking,
  ready,
  processing,
  completed,
  error,
  cancelled,
}

/// Immutable Riverpod state for the AI PDF Summary feature.
@immutable
class PdfSummaryState {
  const PdfSummaryState({
    this.step = PdfSummaryStep.idle,
    this.selectedDocument,
    this.config = const PdfSummaryConfig(),
    this.result,
    this.errorMessage,
    this.errorCode,
  });

  final PdfSummaryStep step;
  final SelectedPdfDocument? selectedDocument;
  final PdfSummaryConfig config;
  final PdfSummaryResult? result;
  final String? errorMessage;
  final String? errorCode;

  bool get canGenerate =>
      selectedDocument != null &&
      !selectedDocument!.isEncrypted &&
      step != PdfSummaryStep.processing &&
      step != PdfSummaryStep.picking;

  PdfSummaryState copyWith({
    PdfSummaryStep? step,
    SelectedPdfDocument? selectedDocument,
    bool clearDocument = false,
    PdfSummaryConfig? config,
    PdfSummaryResult? result,
    bool clearResult = false,
    String? errorMessage,
    String? errorCode,
    bool clearError = false,
  }) {
    return PdfSummaryState(
      step: step ?? this.step,
      selectedDocument: clearDocument
          ? null
          : (selectedDocument ?? this.selectedDocument),
      config: config ?? this.config,
      result: clearResult ? null : (result ?? this.result),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorCode: clearError ? null : (errorCode ?? this.errorCode),
    );
  }
}
