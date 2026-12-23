import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_mode.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_output_item.dart';

/// Completed session summary returned by [SplitPdfService.startSplit].
@immutable
class SplitPdfResultModel {
  const SplitPdfResultModel({
    required this.mode,
    required this.sourceFileName,
    required this.sourcePageCount,
    required this.sessionDirectoryPath,
    required this.outputs,
    required this.totalOutputBytes,
    required this.durationMs,
  });

  final SplitPdfMode mode;
  final String sourceFileName;
  final int sourcePageCount;
  final String sessionDirectoryPath;
  final List<SplitPdfOutputItem> outputs;
  final int totalOutputBytes;
  final int durationMs;

  SplitPdfResultModel copyWith({
    List<SplitPdfOutputItem>? outputs,
    int? totalOutputBytes,
    int? durationMs,
  }) {
    return SplitPdfResultModel(
      mode: mode,
      sourceFileName: sourceFileName,
      sourcePageCount: sourcePageCount,
      sessionDirectoryPath: sessionDirectoryPath,
      outputs: outputs ?? this.outputs,
      totalOutputBytes: totalOutputBytes ?? this.totalOutputBytes,
      durationMs: durationMs ?? this.durationMs,
    );
  }
}
