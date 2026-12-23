import 'package:flutter/foundation.dart';

/// Metadata for a single rendered & encoded output image saved from a PDF page.
@immutable
class ConvertedImageModel {
  const ConvertedImageModel({
    required this.pageNumber,
    required this.outputFilePath,
    required this.outputFileName,
    required this.fileSizeBytes,
    required this.width,
    required this.height,
    required this.formatLabel,
  });

  final int pageNumber;
  final String outputFilePath;
  final String outputFileName;
  final int fileSizeBytes;
  final int width;
  final int height;
  final String formatLabel;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConvertedImageModel &&
          pageNumber == other.pageNumber &&
          outputFilePath == other.outputFilePath &&
          outputFileName == other.outputFileName &&
          fileSizeBytes == other.fileSizeBytes &&
          width == other.width &&
          height == other.height &&
          formatLabel == other.formatLabel;

  @override
  int get hashCode => Object.hash(
    pageNumber,
    outputFilePath,
    outputFileName,
    fileSizeBytes,
    width,
    height,
    formatLabel,
  );
}
