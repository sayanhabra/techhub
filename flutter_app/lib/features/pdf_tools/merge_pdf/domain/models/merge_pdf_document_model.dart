import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_document_model.dart';

/// Represents a selected input PDF document in the user's merge queue.
@immutable
class MergePdfDocumentModel {
  const MergePdfDocumentModel({
    required this.id,
    required this.document,
    this.needsPassword = false,
    this.isUnlocked = true,
    this.passwordError,
    this.thumbnailBytes,
    this.isLoadingThumbnail = false,
  });

  final String id;
  final PdfDocumentModel document;
  final bool needsPassword;
  final bool isUnlocked;
  final String? passwordError;
  final Uint8List? thumbnailBytes;
  final bool isLoadingThumbnail;

  String get filePath => document.filePath;
  String get fileName => document.fileName;
  int get fileSizeBytes => document.fileSizeBytes;
  int get pageCount => document.pageCount;
  String? get pdfVersion => document.pdfVersion;
  bool get isEncrypted => document.isEncrypted;

  /// Ready when inspected cleanly with >= 1 page and unlocked if encrypted.
  bool get isValid => !needsPassword && isUnlocked && pageCount > 0;

  /// Pre-computed page geometry summary derived from inspected page metadata.
  String? get pageDimensionsSummary {
    final pages = document.pages;
    if (pages.isEmpty) return null;
    final first = pages.first;
    final firstW = first.width.round();
    final firstH = first.height.round();
    final allSame = pages.every(
      (p) =>
          (p.width.round() - firstW).abs() <= 1 &&
          (p.height.round() - firstH).abs() <= 1,
    );
    if (allSame) {
      return '$firstW × $firstH pt';
    }
    return 'Mixed sizes (${pages.length} pages)';
  }

  MergePdfDocumentModel copyWith({
    String? id,
    PdfDocumentModel? document,
    bool? needsPassword,
    bool? isUnlocked,
    String? passwordError,
    bool clearPasswordError = false,
    Uint8List? thumbnailBytes,
    bool clearThumbnail = false,
    bool? isLoadingThumbnail,
  }) {
    return MergePdfDocumentModel(
      id: id ?? this.id,
      document: document ?? this.document,
      needsPassword: needsPassword ?? this.needsPassword,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      passwordError: clearPasswordError
          ? null
          : (passwordError ?? this.passwordError),
      thumbnailBytes: clearThumbnail
          ? null
          : (thumbnailBytes ?? this.thumbnailBytes),
      isLoadingThumbnail: isLoadingThumbnail ?? this.isLoadingThumbnail,
    );
  }
}

/// Records an individual picked file that failed validation during multi-select.
@immutable
class MergePdfRejectedFile {
  const MergePdfRejectedFile({required this.fileName, required this.reason});

  final String fileName;
  final String reason;
}
