import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/pdf_tools/core/exceptions/pdf_processing_exception.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_document_model.dart';

/// Immutable outcome envelope returned by any PDF processing operation.
@immutable
class PdfProcessingResult {
  const PdfProcessingResult({
    required this.isSuccess,
    this.outputFilePath,
    this.outputFileName,
    this.outputFileSizeBytes,
    this.outputFilePaths = const [],
    this.durationMs = 0,
    this.errorCode,
    this.errorMessage,
    this.document,
  });

  factory PdfProcessingResult.success({
    String? outputFilePath,
    String? outputFileName,
    int? outputFileSizeBytes,
    List<String> outputFilePaths = const [],
    int durationMs = 0,
    PdfDocumentModel? document,
  }) {
    return PdfProcessingResult(
      isSuccess: true,
      outputFilePath: outputFilePath,
      outputFileName: outputFileName,
      outputFileSizeBytes: outputFileSizeBytes,
      outputFilePaths: outputFilePaths,
      durationMs: durationMs,
      document: document,
    );
  }

  factory PdfProcessingResult.failure(
    PdfProcessingException exception, {
    int durationMs = 0,
  }) {
    return PdfProcessingResult(
      isSuccess: false,
      durationMs: durationMs,
      errorCode: exception.code,
      errorMessage: exception.userMessage,
    );
  }

  final bool isSuccess;
  final String? outputFilePath;
  final String? outputFileName;
  final int? outputFileSizeBytes;

  /// Populated by multi-artifact tools such as Split PDF or PDF to Images.
  final List<String> outputFilePaths;

  final int durationMs;
  final PdfErrorCode? errorCode;
  final String? errorMessage;
  final PdfDocumentModel? document;

  PdfProcessingResult copyWith({
    bool? isSuccess,
    String? outputFilePath,
    String? outputFileName,
    int? outputFileSizeBytes,
    List<String>? outputFilePaths,
    int? durationMs,
    PdfErrorCode? errorCode,
    String? errorMessage,
    PdfDocumentModel? document,
  }) {
    return PdfProcessingResult(
      isSuccess: isSuccess ?? this.isSuccess,
      outputFilePath: outputFilePath ?? this.outputFilePath,
      outputFileName: outputFileName ?? this.outputFileName,
      outputFileSizeBytes: outputFileSizeBytes ?? this.outputFileSizeBytes,
      outputFilePaths: outputFilePaths ?? this.outputFilePaths,
      durationMs: durationMs ?? this.durationMs,
      errorCode: errorCode ?? this.errorCode,
      errorMessage: errorMessage ?? this.errorMessage,
      document: document ?? this.document,
    );
  }

  Map<String, dynamic> toJson() => {
    'is_success': isSuccess,
    if (outputFilePath != null) 'output_file_path': outputFilePath,
    if (outputFileName != null) 'output_file_name': outputFileName,
    if (outputFileSizeBytes != null)
      'output_file_size_bytes': outputFileSizeBytes,
    'output_file_paths': outputFilePaths,
    'duration_ms': durationMs,
    if (errorCode != null) 'error_code': errorCode!.name,
    if (errorMessage != null) 'error_message': errorMessage,
    if (document != null) 'document': document!.toJson(),
  };

  factory PdfProcessingResult.fromJson(Map<String, dynamic> json) {
    final errName = json['error_code'] as String?;
    final errCode = errName == null
        ? null
        : PdfErrorCode.values.where((c) => c.name == errName).firstOrNull;
    final rawOutputs = json['output_file_paths'];
    final rawDoc = json['document'];

    return PdfProcessingResult(
      isSuccess: json['is_success'] as bool? ?? false,
      outputFilePath: json['output_file_path'] as String?,
      outputFileName: json['output_file_name'] as String?,
      outputFileSizeBytes: (json['output_file_size_bytes'] as num?)?.toInt(),
      outputFilePaths: rawOutputs is List
          ? rawOutputs.whereType<String>().toList(growable: false)
          : const [],
      durationMs: (json['duration_ms'] as num?)?.toInt() ?? 0,
      errorCode: errCode,
      errorMessage: json['error_message'] as String?,
      document: rawDoc is Map
          ? PdfDocumentModel.fromJson(Map<String, dynamic>.from(rawDoc))
          : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PdfProcessingResult &&
          isSuccess == other.isSuccess &&
          outputFilePath == other.outputFilePath &&
          outputFileName == other.outputFileName &&
          outputFileSizeBytes == other.outputFileSizeBytes &&
          listEquals(outputFilePaths, other.outputFilePaths) &&
          durationMs == other.durationMs &&
          errorCode == other.errorCode &&
          errorMessage == other.errorMessage &&
          document == other.document;

  @override
  int get hashCode => Object.hash(
    isSuccess,
    outputFilePath,
    outputFileName,
    outputFileSizeBytes,
    Object.hashAll(outputFilePaths),
    durationMs,
    errorCode,
    errorMessage,
    document,
  );
}
