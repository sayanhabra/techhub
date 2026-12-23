import 'package:flutter/foundation.dart';

/// Detailed result summary returned when merging completes successfully.
@immutable
class MergePdfResultModel {
  const MergePdfResultModel({
    required this.outputFilePath,
    required this.outputFileName,
    required this.outputFileSizeBytes,
    required this.mergedPageCount,
    required this.sourceDocumentCount,
    required this.sourceFileNames,
    required this.durationMs,
    required this.outputDirectoryPath,
  });

  final String outputFilePath;
  final String outputFileName;
  final int outputFileSizeBytes;
  final int mergedPageCount;
  final int sourceDocumentCount;
  final List<String> sourceFileNames;
  final int durationMs;
  final String outputDirectoryPath;
}
