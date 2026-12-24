import 'dart:io';

import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_processing_status.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_operation_history_entry.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_file_size_formatter.dart';
import 'package:techhub_app/features/tools/domain/tool_capability.dart';

/// Helper adapting shared [ImageOperationHistoryEntry] records onto TechHub+'s
/// existing [HistoryController] persistence layer (metadata-only, safe summaries).
class ImageHistoryAdapter {
  const ImageHistoryAdapter(this._historyController);

  final HistoryController _historyController;

  /// Safely verifies whether a recorded output file still exists on disk.
  static Future<bool> outputFileExists(String? outputPath) async {
    if (outputPath == null || outputPath.trim().isEmpty) return false;
    try {
      final file = File(outputPath);
      return await file.exists() && await file.length() > 0;
    } catch (_) {
      return false;
    }
  }

  /// Formats a concise, non-sensitive summary string for local execution history.
  static String buildSafeSummary(ImageOperationHistoryEntry entry) {
    final orig = ImageFileSizeFormatter.formatBytes(entry.originalSizeBytes);
    if (entry.outputSizeBytes != null && entry.outputSizeBytes! > 0) {
      final out = ImageFileSizeFormatter.formatBytes(entry.outputSizeBytes!);
      return '${entry.originalFileName} • $orig → $out';
    }
    return '${entry.originalFileName} • $orig • ${entry.status.displayLabel}';
  }

  Future<void> recordEntry({
    required ImageOperationHistoryEntry entry,
    required String toolName,
    ToolValidationCode failureCode = ToolValidationCode.executionFailed,
  }) async {
    if (entry.status.isSuccess) {
      await _historyController.recordSuccess(
        slug: entry.toolId,
        toolName: toolName,
        summary: buildSafeSummary(entry),
        durationMs: entry.durationMs,
      );
      return;
    }

    if (entry.status == ImageProcessingStatus.failed) {
      await _historyController.recordFailure(
        slug: entry.toolId,
        toolName: toolName,
        errorCode: failureCode,
        durationMs: entry.durationMs,
      );
    }
  }
}
