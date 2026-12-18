import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/storage/app_database.dart' as db_schema;
import 'package:techhub_app/features/catalog/domain/catalog_bootstrap.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/features/sync/data/conflict_resolver.dart';
import 'package:techhub_app/features/sync/data/connectivity_monitor.dart';
import 'package:techhub_app/features/sync/data/sync_api.dart';
import 'package:techhub_app/features/sync/data/sync_models.dart';
import 'package:techhub_app/features/sync/domain/sync_operation.dart';
import 'package:techhub_app/features/sync/domain/sync_repository.dart';
import 'package:techhub_app/features/sync/domain/sync_status.dart';

enum SyncCycleStatus {
  synced,
  localOnly,
  offline,
  authRequired,
  partialFailure,
  abortedAccountChanged,
}

class SyncCycleOutcome {
  const SyncCycleOutcome({
    required this.status,
    this.syncedCount = 0,
    this.conflictCount = 0,
    this.errorCode,
    this.errorMessage,
  });

  final SyncCycleStatus status;
  final int syncedCount;
  final int conflictCount;
  final String? errorCode;
  final String? errorMessage;
}

/// Offline-first foreground synchronization engine coordinating Pull-then-Push
/// for Favorites, Digital Notes, and privacy-safe Tool History.
class SyncEngine {
  SyncEngine({
    required this._db,
    required this._queue,
    required this._api,
    required this._connectivity,
    required this._readActiveOwnerUserId,
    this._readCatalogBootstrap,
    SyncRetryPolicy? retryPolicy,
  }) : _retryPolicy = retryPolicy ?? SyncRetryPolicy();

  final db_schema.AppDatabase _db;
  final SyncQueueRepository _queue;
  final SyncApi _api;
  final ConnectivityMonitor _connectivity;
  final String Function() _readActiveOwnerUserId;
  final CatalogBootstrap? Function()? _readCatalogBootstrap;
  final SyncRetryPolicy _retryPolicy;

  Future<SyncCycleOutcome>? _inFlight;

  Future<SyncCycleOutcome> synchronize({bool includeDeferredRetries = false}) {
    final existing = _inFlight;
    if (existing != null) return existing;

    final future = _runSync(includeDeferredRetries: includeDeferredRetries);
    _inFlight = future;
    return future.whenComplete(() {
      if (identical(_inFlight, future)) {
        _inFlight = null;
      }
    });
  }

  Future<SyncCycleOutcome> _runSync({
    required bool includeDeferredRetries,
  }) async {
    final owner = _readActiveOwnerUserId().trim();
    if (owner.isEmpty || owner == db_schema.guestOwnerUserId) {
      return const SyncCycleOutcome(status: SyncCycleStatus.localOnly);
    }

    final isOnline = await _connectivity.checkIsOnline();
    if (!isOnline) {
      return const SyncCycleOutcome(status: SyncCycleStatus.offline);
    }

    if (includeDeferredRetries) {
      await _queue.resetFailedOperations(ownerUserId: owner);
    }

    var syncedCount = 0;
    var conflictCount = 0;
    String? lastErrorCode;
    String? lastErrorMessage;

    try {
      // 1. Pull server notes first so newer remote updates are never overwritten.
      conflictCount += await _pullAndReconcileNotes(owner);
      if (_ownerChanged(owner)) {
        return const SyncCycleOutcome(
          status: SyncCycleStatus.abortedAccountChanged,
        );
      }

      // 2. Push non-conflicted pending note mutations in batch.
      syncedCount += await _pushPendingNotes(
        owner,
        includeDeferredRetries: includeDeferredRetries,
      );
      if (_ownerChanged(owner)) {
        return const SyncCycleOutcome(
          status: SyncCycleStatus.abortedAccountChanged,
        );
      }

      // 3. Push pending favorite upserts/deletes, then reconcile server favorites.
      syncedCount += await _pushPendingFavorites(
        owner,
        includeDeferredRetries: includeDeferredRetries,
      );
      if (_ownerChanged(owner)) {
        return const SyncCycleOutcome(
          status: SyncCycleStatus.abortedAccountChanged,
        );
      }
      await _pullAndReconcileFavorites(owner);
      if (_ownerChanged(owner)) {
        return const SyncCycleOutcome(
          status: SyncCycleStatus.abortedAccountChanged,
        );
      }

      // 4. Push privacy-sanitized tool execution history metadata.
      syncedCount += await _pushPendingHistory(
        owner,
        includeDeferredRetries: includeDeferredRetries,
      );
    } on _AuthPausedException catch (e) {
      await _queue.recordSyncMetadata(
        ownerUserId: owner,
        lastErrorCode: e.error.errorCode,
      );
      return SyncCycleOutcome(
        status: SyncCycleStatus.authRequired,
        syncedCount: syncedCount,
        conflictCount: conflictCount,
        errorCode: e.error.errorCode,
        errorMessage: e.error.message,
      );
    } on DioException catch (dioError) {
      final apiError = ApiException.fromObject(dioError);
      if (_retryPolicy.shouldPauseForAuth(apiError)) {
        await _queue.recordSyncMetadata(
          ownerUserId: owner,
          lastErrorCode: apiError.errorCode,
        );
        return SyncCycleOutcome(
          status: SyncCycleStatus.authRequired,
          syncedCount: syncedCount,
          conflictCount: conflictCount,
          errorCode: apiError.errorCode,
          errorMessage: apiError.message,
        );
      }
      lastErrorCode = apiError.errorCode;
      lastErrorMessage = apiError.message;
    } catch (_) {
      lastErrorCode = 'SYNC_FAILED';
      lastErrorMessage = 'Synchronization failed.';
    }

    final remainingFailedOrPending = await _queue.getPendingOperations(
      ownerUserId: owner,
      includeDeferredRetries: true,
    );
    if (lastErrorCode == null && remainingFailedOrPending.isEmpty) {
      await _queue.recordSyncMetadata(
        ownerUserId: owner,
        lastSyncedAt: DateTime.now().toUtc(),
        clearError: true,
      );
      return SyncCycleOutcome(
        status: SyncCycleStatus.synced,
        syncedCount: syncedCount,
        conflictCount: conflictCount,
      );
    }

    await _queue.recordSyncMetadata(
      ownerUserId: owner,
      lastErrorCode: lastErrorCode,
    );
    return SyncCycleOutcome(
      status: lastErrorCode != null
          ? SyncCycleStatus.partialFailure
          : SyncCycleStatus.synced,
      syncedCount: syncedCount,
      conflictCount: conflictCount,
      errorCode: lastErrorCode,
      errorMessage: lastErrorMessage,
    );
  }

  bool _ownerChanged(String expectedOwner) =>
      _readActiveOwnerUserId().trim() != expectedOwner;

  Future<int> _pullAndReconcileNotes(String owner) async {
    final remoteNotes = await _api.getNotes(includeDeleted: true);
    if (_ownerChanged(owner)) return 0;

    var conflicts = 0;
    await _db.transaction(() async {
      for (final remote in remoteNotes) {
        final local =
            await (_db.select(_db.localNotes)..where(
                  (t) =>
                      t.ownerUserId.equals(owner) &
                      t.id.equals(remote.clientId),
                ))
                .getSingleOrNull();
        final hasPending = await _queue.hasPendingOperation(
          ownerUserId: owner,
          entityType: SyncEntityType.note,
          entityId: remote.clientId,
        );

        final action = NoteConflictResolver.evaluate(
          local: local,
          remote: remote,
          hasPendingLocalEdit: hasPending,
        );

        switch (action) {
          case NoteConflictResolutionAction.insertFromServer:
            await _db
                .into(_db.localNotes)
                .insert(
                  db_schema.LocalNotesCompanion.insert(
                    ownerUserId: Value(owner),
                    id: remote.clientId,
                    title: remote.title,
                    content: remote.content,
                    isPinned: Value(remote.isPinned),
                    syncStatus: Value(RecordSyncState.synced.name),
                    isDeleted: const Value(false),
                    serverId: Value(remote.id),
                    serverUpdatedAt: Value(remote.updatedAt.toUtc()),
                    createdAt: remote.createdAt.toUtc(),
                    updatedAt: remote.updatedAt.toUtc(),
                  ),
                  mode: InsertMode.insertOrReplace,
                );
          case NoteConflictResolutionAction.updateLocalFromServer:
            await (_db.update(_db.localNotes)..where(
                  (t) =>
                      t.ownerUserId.equals(owner) &
                      t.id.equals(remote.clientId),
                ))
                .write(
                  db_schema.LocalNotesCompanion(
                    title: Value(remote.title),
                    content: Value(remote.content),
                    isPinned: Value(remote.isPinned),
                    syncStatus: Value(RecordSyncState.synced.name),
                    isDeleted: const Value(false),
                    serverId: Value(remote.id),
                    serverUpdatedAt: Value(remote.updatedAt.toUtc()),
                    updatedAt: Value(remote.updatedAt.toUtc()),
                  ),
                );
          case NoteConflictResolutionAction.applyServerTombstone:
            await (_db.delete(_db.localNotes)..where(
                  (t) =>
                      t.ownerUserId.equals(owner) &
                      t.id.equals(remote.clientId),
                ))
                .go();
          case NoteConflictResolutionAction.markConflict:
            conflicts++;
            await (_db.update(_db.localNotes)..where(
                  (t) =>
                      t.ownerUserId.equals(owner) &
                      t.id.equals(remote.clientId),
                ))
                .write(
                  db_schema.LocalNotesCompanion(
                    syncStatus: Value(RecordSyncState.conflict.name),
                    serverId: Value(remote.id),
                    conflictServerTitle: Value(remote.title),
                    conflictServerContent: Value(remote.content),
                    conflictServerPinned: Value(remote.isPinned),
                    conflictServerUpdatedAt: Value(remote.updatedAt.toUtc()),
                  ),
                );
            await _queue.cancelEntityOperations(
              ownerUserId: owner,
              entityType: SyncEntityType.note,
              entityId: remote.clientId,
            );
          case NoteConflictResolutionAction.keepLocalUnchanged:
            break;
        }
      }
    });
    return conflicts;
  }

  Future<int> _pushPendingNotes(
    String owner, {
    required bool includeDeferredRetries,
  }) async {
    final ops = (await _queue.getPendingOperations(
      ownerUserId: owner,
      includeDeferredRetries: includeDeferredRetries,
    )).where((op) => op.entityType == SyncEntityType.note).toList();
    if (ops.isEmpty) return 0;

    final items = <NoteUpsertItemDto>[];
    final validOps = <SyncOperationRecord>[];

    for (final op in ops.take(100)) {
      final local =
          await (_db.select(_db.localNotes)..where(
                (t) => t.ownerUserId.equals(owner) & t.id.equals(op.entityId),
              ))
              .getSingleOrNull();
      if (local != null && local.syncStatus == RecordSyncState.conflict.name) {
        continue;
      }
      final payload = Map<String, dynamic>.from(
        jsonDecode(op.payloadJson) as Map,
      );
      items.add(NoteUpsertItemDto.fromJson(payload));
      validOps.add(op);
    }

    if (validOps.isEmpty) return 0;

    final opIds = validOps.map((o) => o.operationId).toList(growable: false);
    await _queue.markInProgress(opIds);

    try {
      final syncedNotes = await _api.syncNotesBatch(
        NoteBatchSyncRequestDto(notes: items).toExplicitJson(),
      );
      if (_ownerChanged(owner)) return 0;

      await _db.transaction(() async {
        for (final out in syncedNotes) {
          if (out.isDeleted) {
            await (_db.delete(_db.localNotes)..where(
                  (t) =>
                      t.ownerUserId.equals(owner) & t.id.equals(out.clientId),
                ))
                .go();
          } else {
            await (_db.update(_db.localNotes)..where(
                  (t) =>
                      t.ownerUserId.equals(owner) & t.id.equals(out.clientId),
                ))
                .write(
                  db_schema.LocalNotesCompanion(
                    syncStatus: Value(RecordSyncState.synced.name),
                    serverId: Value(out.id),
                    serverUpdatedAt: Value(out.updatedAt.toUtc()),
                  ),
                );
          }
        }
      });
      await _queue.markCompleted(opIds);
      return validOps.length;
    } on DioException catch (dioError) {
      await _handleBatchFailure(validOps, ApiException.fromObject(dioError));
      rethrow;
    }
  }

  Future<int> _pushPendingFavorites(
    String owner, {
    required bool includeDeferredRetries,
  }) async {
    final ops = (await _queue.getPendingOperations(
      ownerUserId: owner,
      includeDeferredRetries: includeDeferredRetries,
    )).where((op) => op.entityType == SyncEntityType.favorite).toList();
    if (ops.isEmpty) return 0;

    var synced = 0;
    for (final op in ops) {
      if (_ownerChanged(owner)) break;
      await _queue.markInProgress([op.operationId]);
      final payload = Map<String, dynamic>.from(
        jsonDecode(op.payloadJson) as Map,
      );
      final targetType = payload['target_type'] as String? ?? 'tool';
      final targetId = payload['target_id'] as String? ?? op.entityId;

      try {
        if (op.operationType == SyncOperationType.delete) {
          try {
            await _api.deleteFavorite(targetType, targetId);
          } on DioException catch (e) {
            final apiErr = ApiException.fromObject(e);
            if (apiErr.statusCode != 404) rethrow;
          }
          await _queue.markCompleted([op.operationId]);
          synced++;
        } else {
          final out = await _api.putFavorite(
            FavoriteUpsertDto(
              targetType: targetType,
              targetId: targetId,
              label: payload['label'] as String? ?? targetId,
            ),
          );
          if (_ownerChanged(owner)) break;
          await (_db.update(_db.favoriteTools)..where(
                (t) => t.ownerUserId.equals(owner) & t.slug.equals(targetId),
              ))
              .write(
                db_schema.FavoriteToolsCompanion(
                  syncStatus: Value(RecordSyncState.synced.name),
                  serverId: Value(out.id),
                ),
              );
          await _queue.markCompleted([op.operationId]);
          synced++;
        }
      } on DioException catch (dioError) {
        await _handleBatchFailure([op], ApiException.fromObject(dioError));
        rethrow;
      }
    }
    return synced;
  }

  Future<void> _pullAndReconcileFavorites(String owner) async {
    final serverFavorites = await _api.getFavorites(targetType: 'tool');
    if (_ownerChanged(owner)) return;

    final catalog = _readCatalogBootstrap?.call();
    final serverSlugs = <String>{};

    await _db.transaction(() async {
      for (final remote in serverFavorites) {
        serverSlugs.add(remote.targetId);
        final hasPending = await _queue.hasPendingOperation(
          ownerUserId: owner,
          entityType: SyncEntityType.favorite,
          entityId: remote.targetId,
        );
        if (hasPending) continue;

        final existing =
            await (_db.select(_db.favoriteTools)..where(
                  (t) =>
                      t.ownerUserId.equals(owner) &
                      t.slug.equals(remote.targetId),
                ))
                .getSingleOrNull();
        final catalogTool = catalog?.findToolBySlug(remote.targetId);
        final category = catalogTool != null
            ? catalog?.categoryById(catalogTool.categoryId)
            : null;

        await _db
            .into(_db.favoriteTools)
            .insert(
              db_schema.FavoriteToolsCompanion.insert(
                ownerUserId: Value(owner),
                slug: remote.targetId,
                toolName:
                    catalogTool?.name ??
                    (remote.label.isNotEmpty
                        ? remote.label
                        : (existing?.toolName ?? remote.targetId)),
                categorySlug: Value(category?.slug ?? existing?.categorySlug),
                categoryName: Value(category?.name ?? existing?.categoryName),
                shortDescription: Value(
                  catalogTool?.shortDescription ??
                      existing?.shortDescription ??
                      '',
                ),
                iconName: Value(
                  catalogTool?.iconName ?? existing?.iconName ?? 'build',
                ),
                executionMode: Value(
                  (catalogTool?.executionMode ??
                          ToolExecutionMode.fromApi(
                            existing?.executionMode ?? 'offline',
                          ))
                      .name,
                ),
                isPremium: Value(
                  catalogTool?.isPremium ?? existing?.isPremium ?? false,
                ),
                syncStatus: Value(RecordSyncState.synced.name),
                serverId: Value(remote.id),
                createdAt: existing?.createdAt ?? remote.createdAt.toUtc(),
              ),
              mode: InsertMode.insertOrReplace,
            );
      }

      // Delete synced local favorites that were removed on another device.
      final localRows = await (_db.select(
        _db.favoriteTools,
      )..where((t) => t.ownerUserId.equals(owner))).get();
      for (final local in localRows) {
        if (local.syncStatus == RecordSyncState.synced.name &&
            !serverSlugs.contains(local.slug)) {
          await (_db.delete(_db.favoriteTools)..where(
                (t) => t.ownerUserId.equals(owner) & t.slug.equals(local.slug),
              ))
              .go();
        }
      }
    });
  }

  Future<int> _pushPendingHistory(
    String owner, {
    required bool includeDeferredRetries,
  }) async {
    final ops = (await _queue.getPendingOperations(
      ownerUserId: owner,
      includeDeferredRetries: includeDeferredRetries,
    )).where((op) => op.entityType == SyncEntityType.history).toList();
    if (ops.isEmpty) return 0;

    var synced = 0;
    for (final op in ops) {
      if (_ownerChanged(owner)) break;
      await _queue.markInProgress([op.operationId]);

      try {
        if (op.operationType == SyncOperationType.clear) {
          await _api.clearHistory();
        } else {
          final payload = Map<String, dynamic>.from(
            jsonDecode(op.payloadJson) as Map,
          );
          await _api.postHistory(ToolHistoryCreateDto.fromJson(payload));
        }
        await _queue.markCompleted([op.operationId]);
        synced++;
      } on DioException catch (dioError) {
        await _handleBatchFailure([op], ApiException.fromObject(dioError));
        rethrow;
      }
    }
    return synced;
  }

  Future<void> _handleBatchFailure(
    List<SyncOperationRecord> ops,
    ApiException error,
  ) async {
    if (_retryPolicy.shouldPauseForAuth(error)) {
      for (final op in ops) {
        await _queue.scheduleRetry(
          operationId: op.operationId,
          nextRetryCount: op.retryCount,
          nextRetryAt: DateTime.now().toUtc(),
          errorCode: error.errorCode,
        );
      }
      throw _AuthPausedException(error);
    }

    for (final op in ops) {
      if (_retryPolicy.canRetry(op.retryCount, error)) {
        final nextCount = op.retryCount + 1;
        final delay = _retryPolicy.computeBackoff(op.retryCount);
        await _queue.scheduleRetry(
          operationId: op.operationId,
          nextRetryCount: nextCount,
          nextRetryAt: DateTime.now().toUtc().add(delay),
          errorCode: error.errorCode,
        );
      } else {
        await _queue.markPermanentFailure(
          operationId: op.operationId,
          errorCode: error.errorCode,
        );
      }
    }
  }
}

class _AuthPausedException implements Exception {
  const _AuthPausedException(this.error);
  final ApiException error;
}
