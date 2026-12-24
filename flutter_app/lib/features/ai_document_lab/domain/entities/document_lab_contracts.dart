import 'package:flutter/foundation.dart';

/// Minimal typed foundation contracts reserved for AI Document Lab Phases 14.2+.
///
/// No full processing engine or speculative storage tables exist in Phase 14.1.

enum DocumentInputSourceType { localFile, rawText, cameraScan, appGenerated }

enum DocumentProcessingStatus {
  idle,
  validating,
  queued,
  processing,
  completed,
  failed,
  cancelled,
}

enum DocumentAiOperationType {
  pdfSummary,
  chatWithPdf,
  keyPointExtraction,
  resumeBuild,
  resumeAnalyze,
  jobDescriptionMatch,
  coverLetterGenerate,
  notesGenerate,
  notesToQuiz,
  flashcardGenerate,
  assignmentHelp,
  documentTranslate,
  meetingSummary,
  documentSimplify,
  invoiceGenerate,
}

/// Lightweight input reference without uploading or caching document contents.
@immutable
class DocumentInputSource {
  const DocumentInputSource({
    required this.sourceType,
    required this.displayName,
    this.localPath,
    this.mimeType,
  });

  final DocumentInputSourceType sourceType;
  final String displayName;
  final String? localPath;
  final String? mimeType;
}

/// Non-sensitive metadata describing a user-selected document.
@immutable
class DocumentMetadata {
  const DocumentMetadata({
    required this.fileName,
    required this.sizeBytes,
    this.mimeType,
    this.pageCount,
    this.languageCode,
  });

  final String fileName;
  final int sizeBytes;
  final String? mimeType;
  final int? pageCount;
  final String? languageCode;
}

/// Reference to a generated Document Lab artifact owned by a user session.
@immutable
class GeneratedResultRef {
  const GeneratedResultRef({
    required this.resultId,
    required this.operationType,
    required this.createdAt,
    this.localOutputPath,
    this.remoteId,
  });

  final String resultId;
  final DocumentAiOperationType operationType;
  final DateTime createdAt;
  final String? localOutputPath;
  final String? remoteId;
}

/// Minimal user-owned session contract to be extended in later phases.
@immutable
class DocumentSessionRef {
  const DocumentSessionRef({
    required this.sessionId,
    required this.ownerUserId,
    required this.toolId,
    required this.status,
    required this.createdAt,
    this.metadata,
    this.resultRef,
  });

  final String sessionId;
  final String ownerUserId;
  final String toolId;
  final DocumentProcessingStatus status;
  final DateTime createdAt;
  final DocumentMetadata? metadata;
  final GeneratedResultRef? resultRef;
}
