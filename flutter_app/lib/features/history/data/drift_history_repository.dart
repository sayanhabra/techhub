import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:techhub_app/core/storage/app_database.dart';
import 'package:techhub_app/core/storage/legacy_data_migrator.dart';
import 'package:techhub_app/features/history/data/safe_history_sanitizer.dart';
import 'package:techhub_app/features/history/domain/history_repository.dart';
import 'package:techhub_app/features/history/domain/recent_tool_entry.dart';
import 'package:techhub_app/features/history/domain/tool_execution_log.dart';
import 'package:techhub_app/features/sync/domain/sync_operation.dart';
import 'package:techhub_app/features/sync/domain/sync_repository.dart';
import 'package:techhub_app/features/sync/domain/sync_status.dart';

/// Drift/SQLite implementation of [HistoryRepository] enforcing per-account
/// isolation, deduplicated recently used counters, failure separation, and
/// privacy-sanitized outgoing sync queuing.
class DriftHistoryRepository implements HistoryRepository {
  DriftHistoryRepository({
    required this._db,
    this._migrator,
    this.maxRecentTools = 20,
    this.maxExecutionLogs = 100,
    String Function()? readOwnerUserId,
    this._syncQueue,
  }) : _readOwnerUserId = readOwnerUserId ?? _defaultOwner;

  static String _defaultOwner() => guestOwnerUserId;

  final AppDatabase _db;
  final LegacyDataMigrator? _migrator;
  final int maxRecentTools;
  final int maxExecutionLogs;
  final String Function() _readOwnerUserId;
  final SyncQueueRepository? _syncQueue;

  String get _ownerUserId {
    final raw = _readOwnerUserId().trim();
    return raw.isEmpty ? guestOwnerUserId : raw;
  }

  bool get _isAuthenticatedScope =>
      _ownerUserId != guestOwnerUserId && _syncQueue != null;

  Future<void> _ensureMigrated() async {
    await _migrator?.migrateIfNeeded();
  }

  @override
  Stream<List<RecentToolEntry>> watchRecentTools({int limit = 20}) async* {
    await _ensureMigrated();
    final owner = _ownerUserId;
    final effectiveLimit = limit < 1 ? 1 : limit;
    final query = _db.select(_db.recentTools)
      ..where((t) => t.ownerUserId.equals(owner))
      ..orderBy([(t) => OrderingTerm.desc(t.lastUsedAt)])
      ..limit(effectiveLimit);
    yield* query.watch().map((rows) => rows.map(_mapRecent).toList());
  }

  @override
  Future<List<RecentToolEntry>> getRecentTools({int limit = 20}) async {
    await _ensureMigrated();
    final owner = _ownerUserId;
    final effectiveLimit = limit < 1 ? 1 : limit;
    final query = _db.select(_db.recentTools)
      ..where((t) => t.ownerUserId.equals(owner))
      ..orderBy([(t) => OrderingTerm.desc(t.lastUsedAt)])
      ..limit(effectiveLimit);
    final rows = await query.get();
    return rows.map(_mapRecent).toList(growable: false);
  }

  @override
  Stream<List<ToolExecutionLogEntry>> watchExecutionLogs({
    int limit = 50,
  }) async* {
    await _ensureMigrated();
    final owner = _ownerUserId;
    final effectiveLimit = limit < 1 ? 1 : limit;
    final query = _db.select(_db.toolExecutionLogs)
      ..where((t) => t.ownerUserId.equals(owner))
      ..orderBy([
        (t) => OrderingTerm.desc(t.executedAt),
        (t) => OrderingTerm.desc(t.id),
      ])
      ..limit(effectiveLimit);
    yield* query.watch().map((rows) => rows.map(_mapLog).toList());
  }

  @override
  Future<List<ToolExecutionLogEntry>> getExecutionLogs({int limit = 50}) async {
    await _ensureMigrated();
    final owner = _ownerUserId;
    final effectiveLimit = limit < 1 ? 1 : limit;
    final query = _db.select(_db.toolExecutionLogs)
      ..where((t) => t.ownerUserId.equals(owner))
      ..orderBy([
        (t) => OrderingTerm.desc(t.executedAt),
        (t) => OrderingTerm.desc(t.id),
      ])
      ..limit(effectiveLimit);
    final rows = await query.get();
    return rows.map(_mapLog).toList(growable: false);
  }

  @override
  Future<void> recordSuccess({
    required String slug,
    required String toolName,
    String? categorySlug,
    String? categoryName,
    required String safeSummary,
    int? durationMs,
    DateTime? executedAt,
  }) async {
    await _ensureMigrated();
    final owner = _ownerUserId;
    final timestamp = (executedAt ?? DateTime.now()).toUtc();
    final sanitizedSummary = SafeHistorySanitizer.sanitizeSuccessSummary(
      slug: slug,
      rawSummary: safeSummary,
    );

    await _db.transaction(() async {
      final existing =
          await (_db.select(_db.recentTools)..where(
                (t) => t.ownerUserId.equals(owner) & t.slug.equals(slug),
              ))
              .getSingleOrNull();

      if (existing == null) {
        await _db
            .into(_db.recentTools)
            .insert(
              RecentToolsCompanion.insert(
                ownerUserId: Value(owner),
                slug: slug,
                toolName: toolName,
                categorySlug: Value(categorySlug),
                categoryName: Value(categoryName),
                lastSummary: Value(sanitizedSummary),
                lastUsedAt: timestamp,
                executionCount: const Value(1),
              ),
              mode: InsertMode.insertOrReplace,
            );
      } else {
        await (_db.update(_db.recentTools)
              ..where((t) => t.ownerUserId.equals(owner) & t.slug.equals(slug)))
            .write(
              RecentToolsCompanion(
                toolName: Value(toolName),
                categorySlug: Value(categorySlug ?? existing.categorySlug),
                categoryName: Value(categoryName ?? existing.categoryName),
                lastSummary: Value(sanitizedSummary),
                lastUsedAt: Value(timestamp),
                executionCount: Value(existing.executionCount + 1),
              ),
            );
      }

      final insertedId = await _db
          .into(_db.toolExecutionLogs)
          .insert(
            ToolExecutionLogsCompanion.insert(
              ownerUserId: Value(owner),
              slug: slug,
              toolName: toolName,
              status: ToolExecutionLogStatus.success.name,
              safeSummary: sanitizedSummary,
              durationMs: Value(durationMs),
              syncStatus: Value(
                _isAuthenticatedScope
                    ? RecordSyncState.pending.name
                    : RecordSyncState.localOnly.name,
              ),
              executedAt: timestamp,
            ),
          );

      await _trimRecentTools(owner);
      await _trimExecutionLogs(owner);

      if (_isAuthenticatedScope) {
        final opId = SyncUuid.v4();
        await _syncQueue!.enqueueOperation(
          SyncOperationRecord(
            operationId: opId,
            ownerUserId: owner,
            entityType: SyncEntityType.history,
            entityId: 'log-$insertedId',
            operationType: SyncOperationType.create,
            payloadJson: jsonEncode({
              'client_op_id': opId,
              'tool_slug': slug,
              'action_label': sanitizedSummary.isEmpty
                  ? toolName
                  : sanitizedSummary,
              'file_count': 1,
              'bytes_processed': 0,
              'bytes_saved': 0,
              'duration_ms': durationMs ?? 0,
              'metadata_json': {'client_op_id': opId},
            }),
            createdAt: timestamp,
            retryCount: 0,
            status: SyncOperationStatus.pending,
          ),
        );
      }
    });
  }

  @override
  Future<void> recordFailure({
    required String slug,
    required String toolName,
    required String safeFailureSummary,
    int? durationMs,
    DateTime? executedAt,
  }) async {
    await _ensureMigrated();
    final owner = _ownerUserId;
    final timestamp = (executedAt ?? DateTime.now()).toUtc();
    await _db.transaction(() async {
      await _db
          .into(_db.toolExecutionLogs)
          .insert(
            ToolExecutionLogsCompanion.insert(
              ownerUserId: Value(owner),
              slug: slug,
              toolName: toolName,
              status: ToolExecutionLogStatus.failure.name,
              safeSummary: safeFailureSummary,
              durationMs: Value(durationMs),
              syncStatus: Value(RecordSyncState.localOnly.name),
              executedAt: timestamp,
            ),
          );
      await _trimExecutionLogs(owner);
    });
  }

  @override
  Future<void> clearRecentTools() async {
    await _ensureMigrated();
    final owner = _ownerUserId;
    await (_db.delete(
      _db.recentTools,
    )..where((t) => t.ownerUserId.equals(owner))).go();
  }

  @override
  Future<void> clearExecutionLogs() async {
    await _ensureMigrated();
    final owner = _ownerUserId;
    await _db.transaction(() async {
      await (_db.delete(
        _db.toolExecutionLogs,
      )..where((t) => t.ownerUserId.equals(owner))).go();
      if (_isAuthenticatedScope) {
        await _enqueueHistoryClear(owner);
      }
    });
  }

  @override
  Future<void> clearAll() async {
    await _ensureMigrated();
    final owner = _ownerUserId;
    await _db.transaction(() async {
      await (_db.delete(
        _db.recentTools,
      )..where((t) => t.ownerUserId.equals(owner))).go();
      await (_db.delete(
        _db.toolExecutionLogs,
      )..where((t) => t.ownerUserId.equals(owner))).go();
      if (_isAuthenticatedScope) {
        await _enqueueHistoryClear(owner);
      }
    });
  }

  Future<void> _enqueueHistoryClear(String owner) {
    return _syncQueue!.enqueueOperation(
      SyncOperationRecord(
        operationId: SyncUuid.v4(),
        ownerUserId: owner,
        entityType: SyncEntityType.history,
        entityId: 'clear-all',
        operationType: SyncOperationType.clear,
        payloadJson: '{}',
        createdAt: DateTime.now().toUtc(),
        retryCount: 0,
        status: SyncOperationStatus.pending,
      ),
    );
  }

  Future<void> _trimRecentTools(String owner) async {
    final all =
        await (_db.select(_db.recentTools)
              ..where((t) => t.ownerUserId.equals(owner))
              ..orderBy([(t) => OrderingTerm.desc(t.lastUsedAt)]))
            .get();
    if (all.length <= maxRecentTools) return;
    final overflowSlugs = all.skip(maxRecentTools).map((e) => e.slug).toList();
    await (_db.delete(_db.recentTools)..where(
          (t) => t.ownerUserId.equals(owner) & t.slug.isIn(overflowSlugs),
        ))
        .go();
  }

  Future<void> _trimExecutionLogs(String owner) async {
    final all =
        await (_db.select(_db.toolExecutionLogs)
              ..where((t) => t.ownerUserId.equals(owner))
              ..orderBy([
                (t) => OrderingTerm.desc(t.executedAt),
                (t) => OrderingTerm.desc(t.id),
              ]))
            .get();
    if (all.length <= maxExecutionLogs) return;
    final overflowIds = all.skip(maxExecutionLogs).map((e) => e.id).toList();
    await (_db.delete(
      _db.toolExecutionLogs,
    )..where((t) => t.ownerUserId.equals(owner) & t.id.isIn(overflowIds))).go();
  }

  RecentToolEntry _mapRecent(RecentTool row) {
    return RecentToolEntry(
      slug: row.slug,
      toolName: row.toolName,
      categorySlug: row.categorySlug,
      categoryName: row.categoryName,
      lastSummary: row.lastSummary,
      lastUsedAt: row.lastUsedAt,
      executionCount: row.executionCount,
    );
  }

  ToolExecutionLogEntry _mapLog(ToolExecutionLog row) {
    return ToolExecutionLogEntry(
      id: row.id,
      slug: row.slug,
      toolName: row.toolName,
      status: ToolExecutionLogStatus.fromStorage(row.status),
      safeSummary: row.safeSummary,
      durationMs: row.durationMs,
      executedAt: row.executedAt,
    );
  }
}
