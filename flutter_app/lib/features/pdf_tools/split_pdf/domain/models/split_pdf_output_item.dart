import 'package:flutter/foundation.dart';

/// Metadata for a single generated output PDF produced by Split PDF.
@immutable
class SplitPdfOutputItem {
  const SplitPdfOutputItem({
    required this.partNumber,
    required this.filePath,
    required this.fileName,
    required this.fileSizeBytes,
    required this.pageCount,
    required this.pageNumbers,
    required this.pageRangeSummary,
  });

  final int partNumber;
  final String filePath;
  final String fileName;
  final int fileSizeBytes;
  final int pageCount;
  final List<int> pageNumbers;
  final String pageRangeSummary;

  SplitPdfOutputItem copyWith({
    String? filePath,
    String? fileName,
    int? fileSizeBytes,
  }) {
    return SplitPdfOutputItem(
      partNumber: partNumber,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      pageCount: pageCount,
      pageNumbers: pageNumbers,
      pageRangeSummary: pageRangeSummary,
    );
  }
}
