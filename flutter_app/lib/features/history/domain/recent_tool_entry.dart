import 'package:flutter/foundation.dart';

/// Persisted snapshot of a recently executed tool.
@immutable
class RecentToolEntry {
  const RecentToolEntry({
    required this.slug,
    required this.toolName,
    this.categorySlug,
    this.categoryName,
    required this.lastSummary,
    required this.lastUsedAt,
    required this.executionCount,
  });

  final String slug;
  final String toolName;
  final String? categorySlug;
  final String? categoryName;
  final String lastSummary;
  final DateTime lastUsedAt;
  final int executionCount;
}
