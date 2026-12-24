import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compression_preset.dart';

/// Actual post-compression metrics computed strictly from real on-disk byte counts.
@immutable
class CompressPdfResultModel {
  const CompressPdfResultModel({
    required this.outputFilePath,
    required this.outputFileName,
    required this.outputDirectoryPath,
    required this.sourceFileName,
    required this.originalSizeBytes,
    required this.compressedSizeBytes,
    required this.imagesInspectedCount,
    required this.imagesOptimizedCount,
    required this.transparentImagesSkipped,
    required this.preset,
    required this.durationMs,
    this.targetSizeBytes,
    this.targetAchieved = false,
    this.targetNotAchievedMessage,
  });

  final String outputFilePath;
  final String outputFileName;
  final String outputDirectoryPath;
  final String sourceFileName;
  final int originalSizeBytes;
  final int compressedSizeBytes;
  final int imagesInspectedCount;
  final int imagesOptimizedCount;
  final int transparentImagesSkipped;
  final CompressionPreset preset;
  final int durationMs;
  final int? targetSizeBytes;
  final bool targetAchieved;
  final String? targetNotAchievedMessage;

  int get savingsBytes => originalSizeBytes - compressedSizeBytes;

  double get reductionPercentage {
    if (originalSizeBytes <= 0) return 0.0;
    return (savingsBytes / originalSizeBytes) * 100.0;
  }

  /// True when output failed to shrink the input PDF (`compressed >= original`).
  bool get isLargerOrUnchanged => compressedSizeBytes >= originalSizeBytes;

  bool get isStrictlyLarger => compressedSizeBytes > originalSizeBytes;

  CompressPdfResultModel copyWith({int? durationMs}) {
    return CompressPdfResultModel(
      outputFilePath: outputFilePath,
      outputFileName: outputFileName,
      outputDirectoryPath: outputDirectoryPath,
      sourceFileName: sourceFileName,
      originalSizeBytes: originalSizeBytes,
      compressedSizeBytes: compressedSizeBytes,
      imagesInspectedCount: imagesInspectedCount,
      imagesOptimizedCount: imagesOptimizedCount,
      transparentImagesSkipped: transparentImagesSkipped,
      preset: preset,
      durationMs: durationMs ?? this.durationMs,
      targetSizeBytes: targetSizeBytes,
      targetAchieved: targetAchieved,
      targetNotAchievedMessage: targetNotAchievedMessage,
    );
  }
}
