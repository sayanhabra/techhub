import 'package:flutter/foundation.dart';

/// Real persisted activity record projected from existing Drift tool history.
///
/// Never populated with mock or placeholder records.
@immutable
class DocumentLabActivityItem {
  const DocumentLabActivityItem({
    required this.toolId,
    required this.toolName,
    required this.lastSummary,
    required this.lastUsedAt,
    required this.executionCount,
    this.categoryName,
  });

  final String toolId;
  final String toolName;
  final String lastSummary;
  final DateTime lastUsedAt;
  final int executionCount;
  final String? categoryName;
}

/// Lightweight read-only credit balance summary reused from `/api/v1/ai/credits`.
@immutable
class DocumentLabCreditSummary {
  const DocumentLabCreditSummary({
    required this.freeDailyRemaining,
    required this.paidCredits,
    required this.totalAvailable,
  });

  final int freeDailyRemaining;
  final int paidCredits;
  final int totalAvailable;

  factory DocumentLabCreditSummary.fromJson(Map<String, dynamic> json) {
    final free = (json['free_daily_remaining'] as num?)?.toInt() ?? 0;
    final paid = (json['paid_credits'] as num?)?.toInt() ?? 0;
    final total = (json['total_available'] as num?)?.toInt() ?? (free + paid);
    return DocumentLabCreditSummary(
      freeDailyRemaining: free,
      paidCredits: paid,
      totalAvailable: total,
    );
  }
}
