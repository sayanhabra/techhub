import 'package:techhub_app/features/history/domain/recent_tool_entry.dart';
import 'package:techhub_app/features/history/domain/tool_execution_log.dart';

/// Local persistence contract for Recently Used tools and safe Execution Logs.
abstract interface class HistoryRepository {
  Stream<List<RecentToolEntry>> watchRecentTools({int limit = 20});

  Future<List<RecentToolEntry>> getRecentTools({int limit = 20});

  Stream<List<ToolExecutionLogEntry>> watchExecutionLogs({int limit = 50});

  Future<List<ToolExecutionLogEntry>> getExecutionLogs({int limit = 50});

  /// Records a successful execution in both `recent_tools` (upsert + increment)
  /// and `tool_execution_logs`.
  Future<void> recordSuccess({
    required String slug,
    required String toolName,
    String? categorySlug,
    String? categoryName,
    required String safeSummary,
    int? durationMs,
    DateTime? executedAt,
  });

  /// Records a failed execution in `tool_execution_logs` ONLY without updating
  /// `recent_tools` usage counts or recency.
  Future<void> recordFailure({
    required String slug,
    required String toolName,
    required String safeFailureSummary,
    int? durationMs,
    DateTime? executedAt,
  });

  Future<void> clearRecentTools();

  Future<void> clearExecutionLogs();

  Future<void> clearAll();
}
