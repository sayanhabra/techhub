import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:techhub_app/core/storage/app_database.dart' as db_schema;
import 'package:techhub_app/core/storage/legacy_data_migrator.dart';
import 'package:techhub_app/features/notes/domain/note_item.dart';
import 'package:techhub_app/features/notes/domain/notes_repository.dart';
import 'package:techhub_app/features/sync/domain/sync_operation.dart';
import 'package:techhub_app/features/sync/domain/sync_repository.dart';
import 'package:techhub_app/features/sync/domain/sync_status.dart';

/// Drift/SQLite implementation of [NotesRepository] supporting search,
/// pin sorting, per-account isolation, tombstones, conflict resolution, and
/// atomic local-first outgoing sync queue operations.
class DriftNotesRepository implements NotesRepository {
  DriftNotesRepository({
    required this._db,
    this._migrator,
    String Function()? readOwnerUserId,
    this._syncQueue,
  }) : _readOwnerUserId = readOwnerUserId ?? _defaultOwner;

  static String _defaultOwner() => db_schema.guestOwnerUserId;

  final db_schema.AppDatabase _db;
  final LegacyDataMigrator? _migrator;
  final String Function() _readOwnerUserId;
  final SyncQueueRepository? _syncQueue;

  String get _ownerUserId {
    final raw = _readOwnerUserId().trim();
    return raw.isEmpty ? db_schema.guestOwnerUserId : raw;
  }

  bool get _isAuthenticatedScope =>
      _ownerUserId != db_schema.guestOwnerUserId && _syncQueue != null;

  Future<void> _ensureMigrated() async {
    await _migrator?.migrateIfNeeded();
  }

  SimpleSelectStatement<db_schema.$LocalNotesTable, db_schema.LocalNote>
  _buildQuery(String owner, String query) {
    final trimmed = query.trim().toLowerCase();
    final selectStmt = _db.select(_db.localNotes)
      ..where((t) => t.ownerUserId.equals(owner) & t.isDeleted.equals(false))
      ..orderBy([
        (t) => OrderingTerm.desc(t.isPinned),
        (t) => OrderingTerm.desc(t.updatedAt),
      ]);
    if (trimmed.isNotEmpty) {
      selectStmt.where(
        (t) =>
            t.title.lower().contains(trimmed) |
            t.content.lower().contains(trimmed),
      );
    }
    return selectStmt;
  }

  @override
  Stream<List<NoteItem>> watchNotes({String query = ''}) async* {
    await _ensureMigrated();
    final owner = _ownerUserId;
    yield* _buildQuery(
      owner,
      query,
    ).watch().map((rows) => rows.map(_mapRow).toList());
  }

  @override
  Future<List<NoteItem>> getNotes({String query = ''}) async {
    await _ensureMigrated();
    final owner = _ownerUserId;
    final rows = await _buildQuery(owner, query).get();
    return rows.map(_mapRow).toList(growable: false);
  }

  @override
  Future<NoteItem> saveNote({
    String? id,
    required String title,
    required String content,
    bool? isPinned,
  }) async {
    await _ensureMigrated();
    final owner = _ownerUserId;
    final now = DateTime.now().toUtc();
    final cleanTitle = title.trim().isEmpty ? 'Untitled Note' : title.trim();
    final cleanContent = content.trim();
    final requestedId = id?.trim();

    return _db.transaction(() async {
      final existing = (requestedId != null && requestedId.isNotEmpty)
          ? await (_db.select(_db.localNotes)..where(
                  (t) => t.ownerUserId.equals(owner) & t.id.equals(requestedId),
                ))
                .getSingleOrNull()
          : null;

      final noteId = (requestedId != null && requestedId.isNotEmpty)
          ? requestedId
          : 'note-${now.microsecondsSinceEpoch}';
      final createdAt = existing?.createdAt ?? now;
      final pinned = isPinned ?? existing?.isPinned ?? false;
      final syncState = _isAuthenticatedScope
          ? RecordSyncState.pending
          : RecordSyncState.localOnly;

      await _db
          .into(_db.localNotes)
          .insert(
            db_schema.LocalNotesCompanion.insert(
              ownerUserId: Value(owner),
              id: noteId,
              title: cleanTitle,
              content: cleanContent,
              isPinned: Value(pinned),
              syncStatus: Value(syncState.name),
              isDeleted: const Value(false),
              serverId: Value(existing?.serverId),
              serverVersion: Value(existing?.serverVersion),
              serverUpdatedAt: Value(existing?.serverUpdatedAt),
              conflictServerTitle: const Value(null),
              conflictServerContent: const Value(null),
              conflictServerPinned: const Value(null),
              conflictServerUpdatedAt: const Value(null),
              createdAt: createdAt,
              updatedAt: now,
            ),
            mode: InsertMode.insertOrReplace,
          );

      final saved = NoteItem(
        id: noteId,
        title: cleanTitle,
        content: cleanContent,
        isPinned: pinned,
        createdAt: createdAt,
        updatedAt: now,
        syncStatus: syncState,
        serverId: existing?.serverId,
        serverUpdatedAt: existing?.serverUpdatedAt,
      );

      if (_isAuthenticatedScope) {
        await _enqueueNoteOp(
          owner,
          saved,
          operationType: existing == null
              ? SyncOperationType.create
              : SyncOperationType.update,
          expectedVersion: existing?.serverVersion,
          isDeleted: false,
        );
      }
      return saved;
    });
  }

  @override
  Future<NoteItem?> togglePin(String id) async {
    await _ensureMigrated();
    final owner = _ownerUserId;
    final now = DateTime.now().toUtc();
    return _db.transaction(() async {
      final existing =
          await (_db.select(_db.localNotes)
                ..where((t) => t.ownerUserId.equals(owner) & t.id.equals(id)))
              .getSingleOrNull();
      if (existing == null || existing.isDeleted) return null;

      final nextPinned = !existing.isPinned;
      final syncState = _isAuthenticatedScope
          ? RecordSyncState.pending
          : RecordSyncState.localOnly;
      await (_db.update(
        _db.localNotes,
      )..where((t) => t.ownerUserId.equals(owner) & t.id.equals(id))).write(
        db_schema.LocalNotesCompanion(
          isPinned: Value(nextPinned),
          syncStatus: Value(syncState.name),
          updatedAt: Value(now),
        ),
      );
      final updated = NoteItem(
        id: existing.id,
        title: existing.title,
        content: existing.content,
        isPinned: nextPinned,
        createdAt: existing.createdAt,
        updatedAt: now,
        syncStatus: syncState,
        serverId: existing.serverId,
        serverUpdatedAt: existing.serverUpdatedAt,
      );
      if (_isAuthenticatedScope) {
        await _enqueueNoteOp(
          owner,
          updated,
          operationType: SyncOperationType.update,
          expectedVersion: existing.serverVersion,
          isDeleted: false,
        );
      }
      return updated;
    });
  }

  @override
  Future<void> deleteNote(String id) async {
    await _ensureMigrated();
    final owner = _ownerUserId;
    final now = DateTime.now().toUtc();

    await _db.transaction(() async {
      final existing =
          await (_db.select(_db.localNotes)
                ..where((t) => t.ownerUserId.equals(owner) & t.id.equals(id)))
              .getSingleOrNull();
      if (existing == null) return;

      if (!_isAuthenticatedScope || existing.serverId == null) {
        await (_db.delete(
          _db.localNotes,
        )..where((t) => t.ownerUserId.equals(owner) & t.id.equals(id))).go();
        await _syncQueue?.cancelEntityOperations(
          ownerUserId: owner,
          entityType: SyncEntityType.note,
          entityId: id,
        );
        return;
      }

      // Preserve tombstone until batch sync confirms deletion on server.
      await (_db.update(
        _db.localNotes,
      )..where((t) => t.ownerUserId.equals(owner) & t.id.equals(id))).write(
        db_schema.LocalNotesCompanion(
          isDeleted: const Value(true),
          syncStatus: Value(RecordSyncState.pending.name),
          conflictServerTitle: const Value(null),
          conflictServerContent: const Value(null),
          conflictServerPinned: const Value(null),
          conflictServerUpdatedAt: const Value(null),
          updatedAt: Value(now),
        ),
      );
      await _enqueueNoteOp(
        owner,
        _mapRow(existing),
        operationType: SyncOperationType.delete,
        expectedVersion: existing.serverVersion,
        isDeleted: true,
      );
    });
  }

  @override
  Future<NoteItem?> resolveConflictKeepLocal(String id) async {
    await _ensureMigrated();
    final owner = _ownerUserId;
    final now = DateTime.now().toUtc();
    return _db.transaction(() async {
      final existing =
          await (_db.select(_db.localNotes)
                ..where((t) => t.ownerUserId.equals(owner) & t.id.equals(id)))
              .getSingleOrNull();
      if (existing == null) return null;

      final acknowledgedServerTs =
          existing.conflictServerUpdatedAt ?? existing.serverUpdatedAt;
      final syncState = _isAuthenticatedScope
          ? RecordSyncState.pending
          : RecordSyncState.localOnly;

      await (_db.update(
        _db.localNotes,
      )..where((t) => t.ownerUserId.equals(owner) & t.id.equals(id))).write(
        db_schema.LocalNotesCompanion(
          syncStatus: Value(syncState.name),
          serverUpdatedAt: Value(acknowledgedServerTs),
          conflictServerTitle: const Value(null),
          conflictServerContent: const Value(null),
          conflictServerPinned: const Value(null),
          conflictServerUpdatedAt: const Value(null),
          updatedAt: Value(now),
        ),
      );
      final updated = NoteItem(
        id: existing.id,
        title: existing.title,
        content: existing.content,
        isPinned: existing.isPinned,
        createdAt: existing.createdAt,
        updatedAt: now,
        syncStatus: syncState,
        serverId: existing.serverId,
        serverUpdatedAt: acknowledgedServerTs,
      );
      if (_isAuthenticatedScope) {
        await _enqueueNoteOp(
          owner,
          updated,
          operationType: SyncOperationType.update,
          expectedVersion: existing.serverVersion,
          isDeleted: false,
        );
      }
      return updated;
    });
  }

  @override
  Future<NoteItem?> resolveConflictUseServer(String id) async {
    await _ensureMigrated();
    final owner = _ownerUserId;
    return _db.transaction(() async {
      final existing =
          await (_db.select(_db.localNotes)
                ..where((t) => t.ownerUserId.equals(owner) & t.id.equals(id)))
              .getSingleOrNull();
      if (existing == null) return null;

      final nextTitle = existing.conflictServerTitle ?? existing.title;
      final nextContent = existing.conflictServerContent ?? existing.content;
      final nextPinned = existing.conflictServerPinned ?? existing.isPinned;
      final nextUpdatedAt =
          existing.conflictServerUpdatedAt ?? existing.updatedAt;

      await (_db.update(
        _db.localNotes,
      )..where((t) => t.ownerUserId.equals(owner) & t.id.equals(id))).write(
        db_schema.LocalNotesCompanion(
          title: Value(nextTitle),
          content: Value(nextContent),
          isPinned: Value(nextPinned),
          syncStatus: Value(RecordSyncState.synced.name),
          serverUpdatedAt: Value(nextUpdatedAt),
          conflictServerTitle: const Value(null),
          conflictServerContent: const Value(null),
          conflictServerPinned: const Value(null),
          conflictServerUpdatedAt: const Value(null),
          updatedAt: Value(nextUpdatedAt),
        ),
      );

      if (_syncQueue != null && owner != db_schema.guestOwnerUserId) {
        await _syncQueue.cancelEntityOperations(
          ownerUserId: owner,
          entityType: SyncEntityType.note,
          entityId: id,
        );
      }

      return NoteItem(
        id: existing.id,
        title: nextTitle,
        content: nextContent,
        isPinned: nextPinned,
        createdAt: existing.createdAt,
        updatedAt: nextUpdatedAt,
        syncStatus: RecordSyncState.synced,
        serverId: existing.serverId,
        serverUpdatedAt: nextUpdatedAt,
      );
    });
  }

  Future<void> _enqueueNoteOp(
    String owner,
    NoteItem note, {
    required SyncOperationType operationType,
    int? expectedVersion,
    required bool isDeleted,
  }) {
    return _syncQueue!.enqueueOperation(
      SyncOperationRecord(
        operationId: SyncUuid.v4(),
        ownerUserId: owner,
        entityType: SyncEntityType.note,
        entityId: note.id,
        operationType: operationType,
        payloadJson: jsonEncode({
          'client_id': note.id,
          'title': note.title,
          'content': note.content,
          'color_hex': '#FFFFFF',
          'is_pinned': note.isPinned,
          'is_archived': false,
          'is_deleted': isDeleted,
          'expected_version': ?expectedVersion,
        }),
        createdAt: DateTime.now().toUtc(),
        retryCount: 0,
        status: SyncOperationStatus.pending,
      ),
    );
  }

  NoteItem _mapRow(db_schema.LocalNote row) {
    return NoteItem(
      id: row.id,
      title: row.title,
      content: row.content,
      isPinned: row.isPinned,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      syncStatus: RecordSyncState.fromStorage(row.syncStatus),
      serverId: row.serverId,
      serverUpdatedAt: row.serverUpdatedAt,
      conflictServerTitle: row.conflictServerTitle,
      conflictServerContent: row.conflictServerContent,
      conflictServerPinned: row.conflictServerPinned,
      conflictServerUpdatedAt: row.conflictServerUpdatedAt,
    );
  }
}
