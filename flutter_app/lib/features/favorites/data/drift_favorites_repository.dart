import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:techhub_app/core/storage/app_database.dart' as db_schema;
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/features/favorites/domain/favorite_tool.dart';
import 'package:techhub_app/features/favorites/domain/favorites_repository.dart';
import 'package:techhub_app/features/sync/domain/sync_operation.dart';
import 'package:techhub_app/features/sync/domain/sync_repository.dart';
import 'package:techhub_app/features/sync/domain/sync_status.dart';

/// Drift/SQLite-backed [FavoritesRepository] with per-account isolation
/// (`ownerUserId`) and atomic local-first outgoing sync queue writes.
class DriftFavoritesRepository implements FavoritesRepository {
  DriftFavoritesRepository(
    this._db, {
    String Function()? readOwnerUserId,
    this._syncQueue,
  }) : _readOwnerUserId = readOwnerUserId ?? _defaultOwner;

  static String _defaultOwner() => db_schema.guestOwnerUserId;

  final db_schema.AppDatabase _db;
  final String Function() _readOwnerUserId;
  final SyncQueueRepository? _syncQueue;

  String get _ownerUserId {
    final raw = _readOwnerUserId().trim();
    return raw.isEmpty ? db_schema.guestOwnerUserId : raw;
  }

  bool get _isAuthenticatedScope =>
      _ownerUserId != db_schema.guestOwnerUserId && _syncQueue != null;

  @override
  Stream<List<FavoriteTool>> watchFavorites() {
    final owner = _ownerUserId;
    final query = _db.select(_db.favoriteTools)
      ..where((t) => t.ownerUserId.equals(owner))
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch().map((rows) => rows.map(_mapRow).toList());
  }

  @override
  Future<List<FavoriteTool>> getFavorites() async {
    final owner = _ownerUserId;
    final query = _db.select(_db.favoriteTools)
      ..where((t) => t.ownerUserId.equals(owner))
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    final rows = await query.get();
    return rows.map(_mapRow).toList(growable: false);
  }

  @override
  Future<bool> isFavorite(String slug) async {
    final owner = _ownerUserId;
    final row =
        await (_db.select(_db.favoriteTools)
              ..where((t) => t.ownerUserId.equals(owner) & t.slug.equals(slug)))
            .getSingleOrNull();
    return row != null;
  }

  @override
  Future<void> addFavorite(FavoriteTool tool) async {
    final owner = _ownerUserId;
    await _db.transaction(() async {
      final existed =
          await (_db.select(_db.favoriteTools)..where(
                (t) => t.ownerUserId.equals(owner) & t.slug.equals(tool.slug),
              ))
              .getSingleOrNull() !=
          null;
      await _upsertLocal(owner, tool);
      if (_isAuthenticatedScope) {
        await _syncQueue!.enqueueOperation(
          SyncOperationRecord(
            operationId: SyncUuid.v4(),
            ownerUserId: owner,
            entityType: SyncEntityType.favorite,
            entityId: tool.slug,
            operationType: existed
                ? SyncOperationType.update
                : SyncOperationType.create,
            payloadJson: jsonEncode({
              'target_type': 'tool',
              'target_id': tool.slug,
              'label': tool.toolName,
            }),
            createdAt: DateTime.now().toUtc(),
            retryCount: 0,
            status: SyncOperationStatus.pending,
          ),
        );
      }
    });
  }

  @override
  Future<void> removeFavorite(String slug) async {
    final owner = _ownerUserId;
    await _db.transaction(() async {
      await (_db.delete(
        _db.favoriteTools,
      )..where((t) => t.ownerUserId.equals(owner) & t.slug.equals(slug))).go();

      if (_isAuthenticatedScope) {
        await _syncQueue!.enqueueOperation(
          SyncOperationRecord(
            operationId: SyncUuid.v4(),
            ownerUserId: owner,
            entityType: SyncEntityType.favorite,
            entityId: slug,
            operationType: SyncOperationType.delete,
            payloadJson: jsonEncode({'target_type': 'tool', 'target_id': slug}),
            createdAt: DateTime.now().toUtc(),
            retryCount: 0,
            status: SyncOperationStatus.pending,
          ),
        );
      }
    });
  }

  @override
  Future<bool> toggleFavorite(FavoriteTool tool) async {
    final exists = await isFavorite(tool.slug);
    if (exists) {
      await removeFavorite(tool.slug);
      return false;
    }
    await addFavorite(tool);
    return true;
  }

  Future<void> _upsertLocal(String owner, FavoriteTool tool) async {
    final syncStatus = _isAuthenticatedScope
        ? RecordSyncState.pending.name
        : RecordSyncState.localOnly.name;
    await _db
        .into(_db.favoriteTools)
        .insert(
          db_schema.FavoriteToolsCompanion.insert(
            ownerUserId: Value(owner),
            slug: tool.slug,
            toolName: tool.toolName,
            categorySlug: Value(tool.categorySlug),
            categoryName: Value(tool.categoryName),
            shortDescription: Value(tool.shortDescription),
            iconName: Value(tool.iconName),
            executionMode: Value(tool.executionMode.name),
            isPremium: Value(tool.isPremium),
            syncStatus: Value(syncStatus),
            createdAt: tool.createdAt.toUtc(),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  FavoriteTool _mapRow(db_schema.FavoriteTool row) {
    return FavoriteTool(
      slug: row.slug,
      toolName: row.toolName,
      categorySlug: row.categorySlug,
      categoryName: row.categoryName,
      shortDescription: row.shortDescription,
      iconName: row.iconName,
      executionMode: ToolExecutionMode.fromApi(row.executionMode),
      isPremium: row.isPremium,
      createdAt: row.createdAt,
      syncStatus: RecordSyncState.fromStorage(row.syncStatus),
    );
  }
}
