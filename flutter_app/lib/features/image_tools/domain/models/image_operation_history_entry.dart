import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_processing_status.dart';

/// Shared operation metadata prepared for integration with TechHub+'s tool history.
@immutable
class ImageOperationHistoryEntry {
  const ImageOperationHistoryEntry({
    required this.toolId,
    required this.originalFileName,
    this.outputFileName,
    this.outputPath,
    required this.originalSizeBytes,
    this.outputSizeBytes,
    required this.timestamp,
    required this.status,
    this.durationMs,
  });

  /// Backend catalog tool slug (e.g., `image-compress`, `image-resize`).
  final String toolId;
  final String originalFileName;
  final String? outputFileName;
  final String? outputPath;
  final int originalSizeBytes;
  final int? outputSizeBytes;
  final DateTime timestamp;
  final ImageProcessingStatus status;
  final int? durationMs;

  Map<String, dynamic> toJson() => {
    'tool_id': toolId,
    'original_file_name': originalFileName,
    if (outputFileName != null) 'output_file_name': outputFileName,
    if (outputPath != null) 'output_path': outputPath,
    'original_size_bytes': originalSizeBytes,
    if (outputSizeBytes != null) 'output_size_bytes': outputSizeBytes,
    'timestamp': timestamp.toUtc().toIso8601String(),
    'status': status.name,
    if (durationMs != null) 'duration_ms': durationMs,
  };

  factory ImageOperationHistoryEntry.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['status'] as String?;
    final parsedStatus = ImageProcessingStatus.values.firstWhere(
      (s) => s.name == rawStatus,
      orElse: () => ImageProcessingStatus.failed,
    );
    return ImageOperationHistoryEntry(
      toolId: json['tool_id'] as String? ?? '',
      originalFileName: json['original_file_name'] as String? ?? '',
      outputFileName: json['output_file_name'] as String?,
      outputPath: json['output_path'] as String?,
      originalSizeBytes: (json['original_size_bytes'] as num?)?.toInt() ?? 0,
      outputSizeBytes: (json['output_size_bytes'] as num?)?.toInt(),
      timestamp:
          DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      status: parsedStatus,
      durationMs: (json['duration_ms'] as num?)?.toInt(),
    );
  }
}
