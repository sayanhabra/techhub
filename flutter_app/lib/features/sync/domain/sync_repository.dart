import 'package:techhub_app/features/sync/domain/sync_operation.dart';
import 'package:techhub_app/features/sync/domain/sync_status.dart';

/// Contract over the durable SQLite-backed outgoing synchronization queue.
abstract interface class SyncQueueRepository {
  Future<void> enqueueOperation(SyncOperationRecord operation);

  Future<List<SyncOperationRecord>> getPendingOperations({
    required String ownerUserId,
    DateTime? now,
    bool includeDeferredRetries = false,
  });

  Future<bool> hasPendingOperation({
    required String ownerUserId,
    required SyncEntityType entityType,
    required String entityId,
  });

  Future<DateTime?> getNextRetryAt(String ownerUserId);

  Future<String?> getSyncCursor(String ownerUserId);

  Future<void> markInProgress(List<String> operationIds);

  Future<void> markCompleted(List<String> operationIds);

  Future<void> scheduleRetry({
    required String operationId,
    required int nextRetryCount,
    required DateTime nextRetryAt,
    required String errorCode,
  });

  Future<void> markPermanentFailure({
    required String operationId,
    required String errorCode,
  });

  Future<void> resetFailedOperations({required String ownerUserId});

  Future<void> cancelEntityOperations({
    required String ownerUserId,
    required SyncEntityType entityType,
    required String entityId,
  });

  Future<void> clearOwnerOperations(String ownerUserId);

  Stream<SyncQueueSummary> watchSummary(String ownerUserId);

  Future<void> recordSyncMetadata({
    required String ownerUserId,
    DateTime? lastSyncedAt,
    String? lastSyncCursor,
    String? lastErrorCode,
    bool clearError = false,
  });
}
