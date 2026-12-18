import 'package:flutter/foundation.dart';

enum ToolExecutionLogStatus {
  success,
  failure;

  static ToolExecutionLogStatus fromStorage(String raw) {
    return raw == 'failure'
        ? ToolExecutionLogStatus.failure
        : ToolExecutionLogStatus.success;
  }
}

/// Safe metadata-only execution audit record stored locally.
@immutable
class ToolExecutionLogEntry {
  const ToolExecutionLogEntry({
    required this.id,
    required this.slug,
    required this.toolName,
    required this.status,
    required this.safeSummary,
    this.durationMs,
    required this.executedAt,
  });

  final int id;
  final String slug;
  final String toolName;
  final ToolExecutionLogStatus status;
  final String safeSummary;
  final int? durationMs;
  final DateTime executedAt;
}
