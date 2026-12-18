import 'package:drift/drift.dart';
import 'package:techhub_app/core/storage/app_database.dart';
import 'package:techhub_app/features/sync/domain/sync_operation.dart';
import 'package:techhub_app/features/sync/domain/sync_repository.dart';
import 'package:techhub_app/features/sync/domain/sync_status.dart';

/// Drift/SQLite implementation of [SyncQueueRepository] enforcing per-account
/// partitioning, operation collapsing, last-attempt auditing, and guest rejection.
class DriftSyncQueueRepository implements SyncQueueRepository {
  const DriftSyncQueueRepository(this._db);

  final AppDatabase _db;

  @override
  Future<void> enqueueOperation(SyncOperationRecord operation) async {
    final owner = operation.ownerUserId.trim();
    if (owner.isEmpty || owner == guestOwnerUserId) {
      throw ArgumentError(
        'Sync operations require an authenticated ownerUserId.',
      );
    }

    await _db.transaction(() async {
      if (operation.entityType == SyncEntityType.history &&
          operation.operationType == SyncOperationType.clear) {
        // Clear supersedes all pending history logs and prior clear ops for owner.
        await (_db.delete(_db.syncOperations)..where(
              (t) =>
                  t.ownerUserId.equals(owner) &
                  t.entityType.equals(SyncEntityType.history.name) &
                  t.status.isIn([
                    SyncOperationStatus.pending.name,
                    SyncOperationStatus.inProgress.name,
                    SyncOperationStatus.failedPermanent.name,
                  ]),
            ))
            .go();
      } else if (operation.entityType != SyncEntityType.history) {
        // Collapse pending/failed ops for the same entity so rapid edits/toggles
        // converge to the newest intent without duplicate queue entries.
        await (_db.delete(_db.syncOperations)..where(
              (t) =>
                  t.ownerUserId.equals(owner) &
                  t.entityType.equals(operation.entityType.name) &
                  t.entityId.equals(operation.entityId) &
                  t.status.isIn([
                    SyncOperationStatus.pending.name,
                    SyncOperationStatus.failedPermanent.name,
                  ]),
            ))
            .go();
      }

      await _db
          .into(_db.syncOperations)
          .insert(
            SyncOperationsCompanion.insert(
              operationId: operation.operationId,
              ownerUserId: owner,
              entityType: operation.entityType.name,
              entityId: operation.entityId,
              operationType: operation.operationType.name,
              payloadJson: operation.payloadJson,
              createdAt: operation.createdAt.toUtc(),
              lastAttemptAt: Value(operation.lastAttemptAt?.toUtc()),
              retryCount: Value(operation.retryCount),
              nextRetryAt: Value(operation.nextRetryAt?.toUtc()),
              lastErrorCode: Value(operation.lastErrorCode),
              status: Value(operation.status.name),
            ),
            mode: InsertMode.insertOrReplace,
          );
    });
  }

  @override
  Future<List<SyncOperationRecord>> getPendingOperations({
    required String ownerUserId,
    DateTime? now,
    bool includeDeferredRetries = false,
  }) async {
    if (ownerUserId == guestOwnerUserId || ownerUserId.trim().isEmpty) {
      return const [];
    }
    final cutoff = (now ?? DateTime.now()).toUtc();
    final query = _db.select(_db.syncOperations)
      ..where((t) {
        final base =
            t.ownerUserId.equals(ownerUserId) &
            t.status.equals(SyncOperationStatus.pending.name);
        if (includeDeferredRetries) {
          return base;
        }
        return base &
            (t.nextRetryAt.isNull() |
                t.nextRetryAt.isSmallerOrEqualValue(cutoff));
      })
      ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);

    final rows = await query.get();
    return rows.map(_mapRow).toList(growable: false);
  }

  @override
  Future<bool> hasPendingOperation({
    required String ownerUserId,
    required SyncEntityType entityType,
    required String entityId,
  }) async {
    if (ownerUserId == guestOwnerUserId || ownerUserId.trim().isEmpty) {
      return false;
    }
    final row =
        await (_db.select(_db.syncOperations)..where(
              (t) =>
                  t.ownerUserId.equals(ownerUserId) &
                  t.entityType.equals(entityType.name) &
                  t.entityId.equals(entityId) &
                  t.status.isIn([
                    SyncOperationStatus.pending.name,
                    SyncOperationStatus.inProgress.name,
                  ]),
            ))
            .getSingleOrNull();
    return row != null;
  }

  @override
  Future<DateTime?> getNextRetryAt(String ownerUserId) async {
    if (ownerUserId == guestOwnerUserId || ownerUserId.trim().isEmpty) {
      return null;
    }
    final row =
        await (_db.select(_db.syncOperations)
              ..where(
                (t) =>
                    t.ownerUserId.equals(ownerUserId) &
                    t.status.equals(SyncOperationStatus.pending.name) &
                    t.nextRetryAt.isNotNull(),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.nextRetryAt)])
              ..limit(1))
            .getSingleOrNull();
    return row?.nextRetryAt;
  }

  @override
  Future<String?> getSyncCursor(String ownerUserId) async {
    if (ownerUserId == guestOwnerUserId || ownerUserId.trim().isEmpty) {
      return null;
    }
    final row = await (_db.select(
      _db.syncMetadata,
    )..where((t) => t.ownerUserId.equals(ownerUserId))).getSingleOrNull();
    return row?.lastSyncCursor;
  }

  @override
  Future<void> markInProgress(List<String> operationIds) async {
    if (operationIds.isEmpty) return;
    final now = DateTime.now().toUtc();
    await (_db.update(
      _db.syncOperations,
    )..where((t) => t.operationId.isIn(operationIds))).write(
      SyncOperationsCompanion(
        status: Value(SyncOperationStatus.inProgress.name),
        lastAttemptAt: Value(now),
      ),
    );
  }

  @override
  Future<void> markCompleted(List<String> operationIds) async {
    if (operationIds.isEmpty) return;
    await (_db.delete(
      _db.syncOperations,
    )..where((t) => t.operationId.isIn(operationIds))).go();
  }

  @override
  Future<void> scheduleRetry({
    required String operationId,
    required int nextRetryCount,
    required DateTime nextRetryAt,
    required String errorCode,
  }) async {
    final now = DateTime.now().toUtc();
    await (_db.update(
      _db.syncOperations,
    )..where((t) => t.operationId.equals(operationId))).write(
      SyncOperationsCompanion(
        status: Value(SyncOperationStatus.pending.name),
        lastAttemptAt: Value(now),
        retryCount: Value(nextRetryCount),
        nextRetryAt: Value(nextRetryAt.toUtc()),
        lastErrorCode: Value(errorCode),
      ),
    );
  }

  @override
  Future<void> markPermanentFailure({
    required String operationId,
    required String errorCode,
  }) async {
    final now = DateTime.now().toUtc();
    await (_db.update(
      _db.syncOperations,
    )..where((t) => t.operationId.equals(operationId))).write(
      SyncOperationsCompanion(
        status: Value(SyncOperationStatus.failedPermanent.name),
        lastAttemptAt: Value(now),
        lastErrorCode: Value(errorCode),
      ),
    );
  }

  @override
  Future<void> resetFailedOperations({required String ownerUserId}) async {
    if (ownerUserId == guestOwnerUserId || ownerUserId.trim().isEmpty) return;
    await (_db.update(_db.syncOperations)..where(
          (t) =>
              t.ownerUserId.equals(ownerUserId) &
              t.status.isIn([
                SyncOperationStatus.failedPermanent.name,
                SyncOperationStatus.inProgress.name,
              ]),
        ))
        .write(
          SyncOperationsCompanion(
            status: Value(SyncOperationStatus.pending.name),
            retryCount: const Value(0),
            nextRetryAt: const Value(null),
            lastErrorCode: const Value(null),
          ),
        );
  }

  @override
  Future<void> cancelEntityOperations({
    required String ownerUserId,
    required SyncEntityType entityType,
    required String entityId,
  }) async {
    if (ownerUserId == guestOwnerUserId || ownerUserId.trim().isEmpty) return;
    await (_db.delete(_db.syncOperations)..where(
          (t) =>
              t.ownerUserId.equals(ownerUserId) &
              t.entityType.equals(entityType.name) &
              t.entityId.equals(entityId),
        ))
        .go();
  }

  @override
  Future<void> clearOwnerOperations(String ownerUserId) async {
    await (_db.delete(
      _db.syncOperations,
    )..where((t) => t.ownerUserId.equals(ownerUserId))).go();
  }

  @override
  Stream<SyncQueueSummary> watchSummary(String ownerUserId) async* {
    if (ownerUserId == guestOwnerUserId || ownerUserId.trim().isEmpty) {
      yield const SyncQueueSummary(
        pendingCount: 0,
        failedCount: 0,
        conflictCount: 0,
      );
      return;
    }

    yield await _readSummary(ownerUserId);
    yield* _db
        .tableUpdates(
          TableUpdateQuery.onAllTables([
            _db.syncOperations,
            _db.localNotes,
            _db.syncMetadata,
          ]),
        )
        .asyncMap((_) => _readSummary(ownerUserId));
  }

  @override
  Future<void> recordSyncMetadata({
    required String ownerUserId,
    DateTime? lastSyncedAt,
    String? lastSyncCursor,
    String? lastErrorCode,
    bool clearError = false,
  }) async {
    if (ownerUserId == guestOwnerUserId || ownerUserId.trim().isEmpty) return;
    await _db.transaction(() async {
      final existing = await (_db.select(
        _db.syncMetadata,
      )..where((t) => t.ownerUserId.equals(ownerUserId))).getSingleOrNull();
      await _db
          .into(_db.syncMetadata)
          .insert(
            SyncMetadataCompanion.insert(
              ownerUserId: ownerUserId,
              lastSyncedAt: Value(
                lastSyncedAt?.toUtc() ?? existing?.lastSyncedAt,
              ),
              lastSyncCursor: Value(lastSyncCursor ?? existing?.lastSyncCursor),
              lastErrorCode: Value(
                clearError ? null : (lastErrorCode ?? existing?.lastErrorCode),
              ),
            ),
            mode: InsertMode.insertOrReplace,
          );
    });
  }

  Future<SyncQueueSummary> _readSummary(String ownerUserId) async {
    final ops = await (_db.select(
      _db.syncOperations,
    )..where((t) => t.ownerUserId.equals(ownerUserId))).get();
    final conflicts =
        await (_db.select(_db.localNotes)..where(
              (t) =>
                  t.ownerUserId.equals(ownerUserId) &
                  t.isDeleted.equals(false) &
                  t.syncStatus.equals(RecordSyncState.conflict.name),
            ))
            .get();
    final meta = await (_db.select(
      _db.syncMetadata,
    )..where((t) => t.ownerUserId.equals(ownerUserId))).getSingleOrNull();

    var pendingCount = 0;
    var failedCount = 0;
    for (final op in ops) {
      if (op.status == SyncOperationStatus.pending.name ||
          op.status == SyncOperationStatus.inProgress.name) {
        pendingCount++;
      } else if (op.status == SyncOperationStatus.failedPermanent.name) {
        failedCount++;
      }
    }

    return SyncQueueSummary(
      pendingCount: pendingCount,
      failedCount: failedCount,
      conflictCount: conflicts.length,
      lastSyncedAt: meta?.lastSyncedAt,
      lastSyncCursor: meta?.lastSyncCursor,
      lastErrorCode: meta?.lastErrorCode,
    );
  }

  SyncOperationRecord _mapRow(SyncOperation row) {
    return SyncOperationRecord(
      operationId: row.operationId,
      ownerUserId: row.ownerUserId,
      entityType: SyncEntityType.fromStorage(row.entityType),
      entityId: row.entityId,
      operationType: SyncOperationType.fromStorage(row.operationType),
      payloadJson: row.payloadJson,
      createdAt: row.createdAt,
      lastAttemptAt: row.lastAttemptAt,
      retryCount: row.retryCount,
      nextRetryAt: row.nextRetryAt,
      lastErrorCode: row.lastErrorCode,
      status: SyncOperationStatus.fromStorage(row.status),
    );
  }
}
