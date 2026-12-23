import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/pdf_tools/core/enums/pdf_processing_status.dart';

/// Immutable progress snapshot emitted during validation or background PDF work.
@immutable
class PdfProcessingProgress {
  const PdfProcessingProgress({
    required this.operationId,
    required this.progress,
    required this.totalSteps,
    required this.completedSteps,
    required this.status,
    this.statusMessage,
  });

  factory PdfProcessingProgress.idle([String operationId = '']) =>
      PdfProcessingProgress(
        operationId: operationId,
        progress: 0,
        totalSteps: 0,
        completedSteps: 0,
        status: PdfProcessingStatus.idle,
      );

  final String operationId;

  /// Normalized progress in `[0.0, 1.0]`.
  final double progress;

  final int totalSteps;
  final int completedSteps;
  final PdfProcessingStatus status;
  final String? statusMessage;

  int get percentage => (progress.clamp(0.0, 1.0) * 100).round();

  PdfProcessingProgress copyWith({
    String? operationId,
    double? progress,
    int? totalSteps,
    int? completedSteps,
    PdfProcessingStatus? status,
    String? statusMessage,
  }) {
    return PdfProcessingProgress(
      operationId: operationId ?? this.operationId,
      progress: progress ?? this.progress,
      totalSteps: totalSteps ?? this.totalSteps,
      completedSteps: completedSteps ?? this.completedSteps,
      status: status ?? this.status,
      statusMessage: statusMessage ?? this.statusMessage,
    );
  }

  Map<String, dynamic> toJson() => {
    'operation_id': operationId,
    'progress': progress,
    'total_steps': totalSteps,
    'completed_steps': completedSteps,
    'status': status.name,
    if (statusMessage != null) 'status_message': statusMessage,
  };

  factory PdfProcessingProgress.fromJson(Map<String, dynamic> json) {
    final statusName = json['status'] as String? ?? '';
    final status = PdfProcessingStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => PdfProcessingStatus.idle,
    );
    return PdfProcessingProgress(
      operationId: json['operation_id'] as String? ?? '',
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      totalSteps: (json['total_steps'] as num?)?.toInt() ?? 0,
      completedSteps: (json['completed_steps'] as num?)?.toInt() ?? 0,
      status: status,
      statusMessage: json['status_message'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PdfProcessingProgress &&
          operationId == other.operationId &&
          progress == other.progress &&
          totalSteps == other.totalSteps &&
          completedSteps == other.completedSteps &&
          status == other.status &&
          statusMessage == other.statusMessage;

  @override
  int get hashCode => Object.hash(
    operationId,
    progress,
    totalSteps,
    completedSteps,
    status,
    statusMessage,
  );
}
