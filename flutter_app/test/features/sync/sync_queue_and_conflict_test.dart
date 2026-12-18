import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/storage/app_database.dart'
    show AppDatabase, LocalNote, guestOwnerUserId;
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/features/favorites/data/drift_favorites_repository.dart';
import 'package:techhub_app/features/favorites/domain/favorite_tool.dart';
import 'package:techhub_app/features/history/data/drift_history_repository.dart';
import 'package:techhub_app/features/notes/data/drift_notes_repository.dart';
import 'package:techhub_app/features/sync/data/conflict_resolver.dart';
import 'package:techhub_app/features/sync/data/sync_models.dart';
import 'package:techhub_app/features/sync/data/sync_queue_repository.dart';
import 'package:techhub_app/features/sync/domain/sync_operation.dart';

void main() {
  group('SyncQueueRepository & account isolation', () {
    test(
      'rejects guest/empty owners, collapses duplicate ops, and partitions per account',
      () async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        final queue = DriftSyncQueueRepository(db);

        expect(
          () => queue.enqueueOperation(
            SyncOperationRecord(
              operationId: SyncUuid.v4(),
              ownerUserId: guestOwnerUserId,
              entityType: SyncEntityType.favorite,
              entityId: 'gst-calculator',
              operationType: SyncOperationType.upsert,
              payloadJson: '{}',
              createdAt: DateTime.now().toUtc(),
              retryCount: 0,
              status: SyncOperationStatus.pending,
            ),
          ),
          throwsArgumentError,
        );

        final op1 = SyncUuid.v4();
        final op2 = SyncUuid.v4();
        expect(op1, isNot(op2));

        await queue.enqueueOperation(
          SyncOperationRecord(
            operationId: op1,
            ownerUserId: 'user-a',
            entityType: SyncEntityType.favorite,
            entityId: 'gst-calculator',
            operationType: SyncOperationType.upsert,
            payloadJson: '{"target_type":"tool","target_id":"gst-calculator"}',
            createdAt: DateTime.utc(2026, 12, 18, 10, 0),
            retryCount: 0,
            status: SyncOperationStatus.pending,
          ),
        );
        // Rapid toggle-off collapses previous pending upsert into single delete op.
        await queue.enqueueOperation(
          SyncOperationRecord(
            operationId: op2,
            ownerUserId: 'user-a',
            entityType: SyncEntityType.favorite,
            entityId: 'gst-calculator',
            operationType: SyncOperationType.delete,
            payloadJson: '{"target_type":"tool","target_id":"gst-calculator"}',
            createdAt: DateTime.utc(2026, 12, 18, 10, 1),
            retryCount: 0,
            status: SyncOperationStatus.pending,
          ),
        );

        final pendingA = await queue.getPendingOperations(
          ownerUserId: 'user-a',
        );
        final pendingB = await queue.getPendingOperations(
          ownerUserId: 'user-b',
        );
        expect(pendingA, hasLength(1));
        expect(pendingA.single.operationId, op2);
        expect(pendingA.single.operationType, SyncOperationType.delete);
        expect(pendingB, isEmpty);

        await queue.scheduleRetry(
          operationId: op2,
          nextRetryCount: 1,
          nextRetryAt: DateTime.utc(2026, 12, 18, 10, 5),
          errorCode: 'SERVER_ERROR',
        );
        expect(
          await queue.getPendingOperations(
            ownerUserId: 'user-a',
            now: DateTime.utc(2026, 12, 18, 10, 2),
          ),
          isEmpty,
        );
        expect(
          await queue.getPendingOperations(
            ownerUserId: 'user-a',
            now: DateTime.utc(2026, 12, 18, 10, 6),
          ),
          hasLength(1),
        );

        await queue.markPermanentFailure(
          operationId: op2,
          errorCode: 'VALIDATION_ERROR',
        );
        expect(
          await queue.getPendingOperations(
            ownerUserId: 'user-a',
            includeDeferredRetries: true,
          ),
          isEmpty,
        );

        await queue.resetFailedOperations(ownerUserId: 'user-a');
        expect(
          await queue.getPendingOperations(
            ownerUserId: 'user-a',
            includeDeferredRetries: true,
          ),
          hasLength(1),
        );

        await queue.markCompleted([op2]);
        expect(
          await queue.getPendingOperations(
            ownerUserId: 'user-a',
            includeDeferredRetries: true,
          ),
          isEmpty,
        );
      },
    );

    test(
      'isolates favorites, notes, and privacy-safe history between Guest, User A, and User B',
      () async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        final queue = DriftSyncQueueRepository(db);
        var currentOwner = guestOwnerUserId;

        final favRepo = DriftFavoritesRepository(
          db,
          readOwnerUserId: () => currentOwner,
          syncQueue: queue,
        );
        final notesRepo = DriftNotesRepository(
          db: db,
          readOwnerUserId: () => currentOwner,
          syncQueue: queue,
        );
        final historyRepo = DriftHistoryRepository(
          db: db,
          readOwnerUserId: () => currentOwner,
          syncQueue: queue,
        );

        // 1. Guest actions stay localOnly with ZERO queued sync ops.
        await favRepo.addFavorite(
          FavoriteTool(
            slug: 'gst-calculator',
            toolName: 'GST Calculator',
            shortDescription: '',
            iconName: 'calculate',
            executionMode: ToolExecutionMode.offline,
            isPremium: false,
            createdAt: DateTime.utc(2026, 12, 18, 9, 0),
          ),
        );
        await notesRepo.saveNote(
          title: 'Guest Note',
          content: 'Private guest text',
        );
        await historyRepo.recordSuccess(
          slug: 'wifi-qr-generator',
          toolName: 'Wi-Fi QR Generator',
          safeSummary: 'Wi-Fi QR generated (WPA) SuperSecretWifiPass',
        );
        expect(await db.select(db.syncOperations).get(), isEmpty);

        // 2. Switch to User A -> sees empty User A scope, never sees Guest data!
        currentOwner = 'user-a';
        expect(await favRepo.getFavorites(), isEmpty);
        expect(await notesRepo.getNotes(), isEmpty);
        expect(await historyRepo.getRecentTools(), isEmpty);

        await notesRepo.saveNote(
          id: 'a-note-1',
          title: 'User A Private Note',
          content: 'Top secret body',
        );
        await historyRepo.recordSuccess(
          slug: 'upi-qr-generator',
          toolName: 'UPI QR Generator',
          safeSummary: 'shop@okicici ₹999',
          durationMs: 12,
        );

        final userAOps = await queue.getPendingOperations(
          ownerUserId: 'user-a',
        );
        expect(userAOps, hasLength(2));
        final historyOp = userAOps.firstWhere(
          (o) => o.entityType == SyncEntityType.history,
        );
        // Security assertion: no sensitive UPI/Wi-Fi/note text/tokens in history payload!
        expect(historyOp.payloadJson, isNot(contains('shop@okicici')));
        expect(historyOp.payloadJson, isNot(contains('Top secret')));
        expect(historyOp.payloadJson, isNot(contains('Bearer')));
        expect(historyOp.payloadJson, contains('client_op_id'));

        // 3. Switch to User B -> sees zero User A and zero Guest items.
        currentOwner = 'user-b';
        expect(await favRepo.getFavorites(), isEmpty);
        expect(await notesRepo.getNotes(), isEmpty);
        expect(await historyRepo.getRecentTools(), isEmpty);
        expect(
          await queue.getPendingOperations(ownerUserId: 'user-b'),
          isEmpty,
        );
      },
    );
  });

  group('SyncRetryPolicy & NoteConflictResolver', () {
    test(
      'computes bounded jittered exponential backoff and error classification',
      () {
        final policy = SyncRetryPolicy(
          maxRetries: 5,
          baseDelay: const Duration(seconds: 2),
          maxDelay: const Duration(seconds: 300),
          random: Random(42),
        );

        expect(
          policy.shouldPauseForAuth(
            const ApiException(
              type: ApiExceptionType.unauthorized,
              errorCode: 'UNAUTHORIZED',
              message: 'Expired',
              statusCode: 401,
            ),
          ),
          isTrue,
        );
        expect(
          policy.isPermanentError(
            const ApiException(
              type: ApiExceptionType.validationError,
              errorCode: 'VALIDATION_ERROR',
              message: 'Invalid',
              statusCode: 422,
            ),
          ),
          isTrue,
        );
        expect(
          policy.canRetry(
            0,
            const ApiException(
              type: ApiExceptionType.serverError,
              errorCode: 'INTERNAL_SERVER_ERROR',
              message: 'Down',
              statusCode: 503,
            ),
          ),
          isTrue,
        );
        expect(
          policy.canRetry(
            5,
            const ApiException(
              type: ApiExceptionType.serverError,
              errorCode: 'INTERNAL_SERVER_ERROR',
              message: 'Down',
              statusCode: 503,
            ),
          ),
          isFalse,
        );

        final d0 = policy.computeBackoff(0);
        final d3 = policy.computeBackoff(3);
        final d20 = policy.computeBackoff(20);
        expect(d0.inMilliseconds, inInclusiveRange(2000, 2400));
        expect(d3.inMilliseconds, inInclusiveRange(12800, 19200));
        expect(d20.inMilliseconds, lessThanOrEqualTo(300000));
      },
    );

    test(
      'NoteConflictResolver detects server updates and dual-edit conflicts',
      () {
        final t1 = DateTime.utc(2026, 12, 18, 10, 0);
        final t2 = DateTime.utc(2026, 12, 18, 10, 5);

        NoteOutDto remote({
          String title = 'Server Title',
          DateTime? updatedAt,
          bool isDeleted = false,
        }) => NoteOutDto(
          id: 'srv-1',
          clientId: 'c-1',
          title: title,
          content: 'Server body',
          colorHex: '#FFFFFF',
          isPinned: false,
          isArchived: false,
          isDeleted: isDeleted,
          createdAt: t1,
          updatedAt: updatedAt ?? t2,
        );

        expect(
          NoteConflictResolver.evaluate(
            local: null,
            remote: remote(),
            hasPendingLocalEdit: false,
          ),
          NoteConflictResolutionAction.insertFromServer,
        );

        final syncedLocal = LocalNote(
          ownerUserId: 'user-a',
          id: 'c-1',
          title: 'Old Title',
          content: 'Old body',
          isPinned: false,
          syncStatus: 'synced',
          isDeleted: false,
          serverId: 'srv-1',
          serverUpdatedAt: t1,
          createdAt: t1,
          updatedAt: t1,
        );

        expect(
          NoteConflictResolver.evaluate(
            local: syncedLocal,
            remote: remote(updatedAt: t2),
            hasPendingLocalEdit: false,
          ),
          NoteConflictResolutionAction.updateLocalFromServer,
        );

        expect(
          NoteConflictResolver.evaluate(
            local: syncedLocal,
            remote: remote(updatedAt: t2, isDeleted: true),
            hasPendingLocalEdit: false,
          ),
          NoteConflictResolutionAction.applyServerTombstone,
        );

        // Both local and server edited since t1 -> explicit conflict!
        expect(
          NoteConflictResolver.evaluate(
            local: syncedLocal,
            remote: remote(updatedAt: t2),
            hasPendingLocalEdit: true,
          ),
          NoteConflictResolutionAction.markConflict,
        );

        // Local edited, server still at t1 -> safe to push local!
        expect(
          NoteConflictResolver.evaluate(
            local: syncedLocal,
            remote: remote(updatedAt: t1),
            hasPendingLocalEdit: true,
          ),
          NoteConflictResolutionAction.keepLocalUnchanged,
        );
      },
    );
  });
}
