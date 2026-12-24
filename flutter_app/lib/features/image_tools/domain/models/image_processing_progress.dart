import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_processing_status.dart';

/// Real-time progress snapshot emitted during single or batch image operations.
@immutable
class ImageProcessingProgress {
  const ImageProcessingProgress({
    required this.operationId,
    required this.currentFileIndex,
    required this.totalFiles,
    required this.status,
    this.currentFileName,
    this.percentage,
    this.isCancelling = false,
    this.isCancelled = false,
    this.message,
  });

  factory ImageProcessingProgress.idle() => const ImageProcessingProgress(
    operationId: '',
    currentFileIndex: 0,
    totalFiles: 0,
    status: ImageProcessingStatus.idle,
    percentage: 0,
  );

  final String operationId;

  /// 1-based index of the file currently being processed (`0` before start).
  final int currentFileIndex;
  final String? currentFileName;
  final int totalFiles;
  final ImageProcessingStatus status;

  /// Progress percentage in `0.0..100.0`, or `null` when indeterminate.
  final double? percentage;

  /// True once cancellation has been requested while the current file finishes.
  final bool isCancelling;

  /// True only once the operation has actually stopped due to cancellation.
  final bool isCancelled;

  final String? message;

  double? get normalizedProgress =>
      percentage == null ? null : (percentage! / 100).clamp(0.0, 1.0);

  ImageProcessingProgress copyWith({
    String? operationId,
    int? currentFileIndex,
    String? currentFileName,
    bool clearCurrentFileName = false,
    int? totalFiles,
    ImageProcessingStatus? status,
    double? percentage,
    bool clearPercentage = false,
    bool? isCancelling,
    bool? isCancelled,
    String? message,
    bool clearMessage = false,
  }) {
    return ImageProcessingProgress(
      operationId: operationId ?? this.operationId,
      currentFileIndex: currentFileIndex ?? this.currentFileIndex,
      currentFileName: clearCurrentFileName
          ? null
          : (currentFileName ?? this.currentFileName),
      totalFiles: totalFiles ?? this.totalFiles,
      status: status ?? this.status,
      percentage: clearPercentage ? null : (percentage ?? this.percentage),
      isCancelling: isCancelling ?? this.isCancelling,
      isCancelled: isCancelled ?? this.isCancelled,
      message: clearMessage ? null : (message ?? this.message),
    );
  }
}
