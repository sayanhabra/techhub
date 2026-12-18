import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';

part 'local_history_store.g.dart';

/// Device-local execution history entry containing only safe non-sensitive summaries.
@immutable
class LocalExecutionRecord {
  const LocalExecutionRecord({
    required this.slug,
    required this.toolName,
    required this.summary,
    required this.executedAt,
  });

  final String slug;
  final String toolName;
  final String summary;
  final DateTime executedAt;

  Map<String, dynamic> toJson() => {
    'slug': slug,
    'tool_name': toolName,
    'summary': summary,
    'executed_at': executedAt.toUtc().toIso8601String(),
  };

  factory LocalExecutionRecord.fromJson(Map<String, dynamic> json) =>
      LocalExecutionRecord(
        slug: json['slug'] as String? ?? '',
        toolName: json['tool_name'] as String? ?? '',
        summary: json['summary'] as String? ?? '',
        executedAt:
            DateTime.tryParse(json['executed_at'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      );
}

/// Device-only local execution history persisted in [SharedPreferences].
///
/// Cross-device history sync (`/api/v1/sync/history`) is deferred to Phase 8.
@Riverpod(keepAlive: true)
class LocalHistoryController extends _$LocalHistoryController {
  static const String storageKey = 'techhub_local_tool_history_v1';
  static const int maxRecords = 20;

  @override
  List<LocalExecutionRecord> build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map(
            (item) =>
                LocalExecutionRecord.fromJson(Map<String, dynamic>.from(item)),
          )
          .where((r) => r.slug.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> record({
    required String slug,
    required String toolName,
    required String summary,
  }) async {
    final next = <LocalExecutionRecord>[
      LocalExecutionRecord(
        slug: slug,
        toolName: toolName,
        summary: summary,
        executedAt: DateTime.now().toUtc(),
      ),
      ...state.where((e) => e.slug != slug),
    ];
    final capped = next.take(maxRecords).toList(growable: false);
    state = capped;
    await _persist(capped);
  }

  Future<void> clear() async {
    state = const [];
    await ref.read(sharedPreferencesProvider).remove(storageKey);
  }

  Future<void> _persist(List<LocalExecutionRecord> items) {
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    return ref.read(sharedPreferencesProvider).setString(storageKey, encoded);
  }
}
