import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_error_code.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_dimensions_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';

/// Per-file outcome returned by an image processing operation.
@immutable
class ImageProcessingResult {
  const ImageProcessingResult({
    required this.originalFile,
    this.outputFile,
    required this.originalSizeBytes,
    this.outputSizeBytes,
    this.originalDimensions,
    this.outputDimensions,
    required this.duration,
    required this.isSuccess,
    this.errorCode,
    this.errorMessage,
    this.note,
  });

  factory ImageProcessingResult.success({
    required ImageFileModel originalFile,
    required ImageFileModel outputFile,
    required Duration duration,
    ImageDimensionsModel? originalDimensions,
    ImageDimensionsModel? outputDimensions,
    String? note,
  }) => ImageProcessingResult(
    originalFile: originalFile,
    outputFile: outputFile,
    originalSizeBytes: originalFile.fileSizeBytes,
    outputSizeBytes: outputFile.fileSizeBytes,
    originalDimensions:
        originalDimensions ?? originalFile.metadata?.dimensions,
    outputDimensions: outputDimensions ?? outputFile.metadata?.dimensions,
    duration: duration,
    isSuccess: true,
    note: note,
  );

  factory ImageProcessingResult.failure({
    required ImageFileModel originalFile,
    required ImageProcessingException exception,
    required Duration duration,
    ImageDimensionsModel? originalDimensions,
  }) => ImageProcessingResult(
    originalFile: originalFile,
    originalSizeBytes: originalFile.fileSizeBytes,
    originalDimensions:
        originalDimensions ?? originalFile.metadata?.dimensions,
    duration: duration,
    isSuccess: false,
    errorCode: exception.code,
    errorMessage: exception.userMessage,
  );

  final ImageFileModel originalFile;
  final ImageFileModel? outputFile;
  final int originalSizeBytes;
  final int? outputSizeBytes;
  final ImageDimensionsModel? originalDimensions;
  final ImageDimensionsModel? outputDimensions;
  final Duration duration;
  final bool isSuccess;
  final ImageErrorCode? errorCode;
  final String? errorMessage;
  final String? note;

  /// Signed byte delta (`original - output`). Positive values mean size reduction.
  int? get savedBytes =>
      outputSizeBytes == null ? null : originalSizeBytes - outputSizeBytes!;

  /// Percentage change (`(original - output) / original * 100`).
  /// Positive values represent reduction; negative values mean the output grew.
  double? get savingsPercentage {
    if (outputSizeBytes == null || originalSizeBytes <= 0) return null;
    return ((originalSizeBytes - outputSizeBytes!) / originalSizeBytes) * 100;
  }

  bool get isCancelled => errorCode == ImageErrorCode.cancelled;
}

/// Aggregated batch outcome supporting full success, partial success, failure, and cancellation.
@immutable
class ImageBatchProcessingResult {
  const ImageBatchProcessingResult({
    required this.operationId,
    required this.results,
    required this.totalDuration,
    this.wasCancelled = false,
    this.totalRequested = 0,
  });

  final String operationId;
  final List<ImageProcessingResult> results;
  final Duration totalDuration;
  final bool wasCancelled;
  final int totalRequested;

  int get successCount => results.where((r) => r.isSuccess).length;

  int get failureCount => results.where((r) => !r.isSuccess).length;

  bool get isFullSuccess =>
      !wasCancelled &&
      results.isNotEmpty &&
      failureCount == 0 &&
      (totalRequested == 0 || successCount == totalRequested);

  bool get isPartialSuccess =>
      successCount > 0 &&
      (failureCount > 0 ||
          wasCancelled ||
          (totalRequested > 0 && successCount < totalRequested));

  bool get isTotalFailure => successCount == 0;

  List<ImageProcessingResult> get successfulResults =>
      List.unmodifiable(results.where((r) => r.isSuccess));

  List<ImageProcessingResult> get failedResults =>
      List.unmodifiable(results.where((r) => !r.isSuccess));

  int get totalOriginalBytes =>
      results.fold(0, (sum, item) => sum + item.originalSizeBytes);

  int get totalOutputBytes => results.fold(
    0,
    (sum, item) => sum + (item.isSuccess ? (item.outputSizeBytes ?? 0) : 0),
  );
}
