import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'app_database.g.dart';

/// Reserved local owner scope for unauthenticated guest usage.
const String guestOwnerUserId = 'guest';

@TableIndex(
  name: 'idx_favorites_owner_created',
  columns: {#ownerUserId, #createdAt},
)
class FavoriteTools extends Table {
  TextColumn get ownerUserId =>
      text().withDefault(const Constant(guestOwnerUserId))();
  TextColumn get slug => text()();
  TextColumn get toolName => text()();
  TextColumn get categorySlug => text().nullable()();
  TextColumn get categoryName => text().nullable()();
  TextColumn get shortDescription => text().withDefault(const Constant(''))();
  TextColumn get iconName => text().withDefault(const Constant('build'))();
  TextColumn get executionMode =>
      text().withDefault(const Constant('offline'))();
  BoolColumn get isPremium => boolean().withDefault(const Constant(false))();
  TextColumn get syncStatus =>
      text().withDefault(const Constant('localOnly'))();
  TextColumn get serverId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {ownerUserId, slug};
}

@TableIndex(
  name: 'idx_recent_tools_owner_last_used',
  columns: {#ownerUserId, #lastUsedAt},
)
class RecentTools extends Table {
  TextColumn get ownerUserId =>
      text().withDefault(const Constant(guestOwnerUserId))();
  TextColumn get slug => text()();
  TextColumn get toolName => text()();
  TextColumn get categorySlug => text().nullable()();
  TextColumn get categoryName => text().nullable()();
  TextColumn get lastSummary => text().withDefault(const Constant(''))();
  DateTimeColumn get lastUsedAt => dateTime()();
  IntColumn get executionCount => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {ownerUserId, slug};
}

@TableIndex(
  name: 'idx_exec_logs_owner_executed',
  columns: {#ownerUserId, #executedAt},
)
@TableIndex(name: 'idx_exec_logs_slug', columns: {#slug})
class ToolExecutionLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get ownerUserId =>
      text().withDefault(const Constant(guestOwnerUserId))();
  TextColumn get slug => text()();
  TextColumn get toolName => text()();
  TextColumn get status => text()();
  TextColumn get safeSummary => text()();
  IntColumn get durationMs => integer().nullable()();
  TextColumn get syncStatus =>
      text().withDefault(const Constant('localOnly'))();
  DateTimeColumn get executedAt => dateTime()();
}

@TableIndex(
  name: 'idx_local_notes_owner_pin_updated',
  columns: {#ownerUserId, #isPinned, #updatedAt},
)
class LocalNotes extends Table {
  TextColumn get ownerUserId =>
      text().withDefault(const Constant(guestOwnerUserId))();
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get content => text()();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  TextColumn get syncStatus =>
      text().withDefault(const Constant('localOnly'))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  TextColumn get serverId => text().nullable()();
  IntColumn get serverVersion => integer().nullable()();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();
  TextColumn get conflictServerTitle => text().nullable()();
  TextColumn get conflictServerContent => text().nullable()();
  BoolColumn get conflictServerPinned => boolean().nullable()();
  DateTimeColumn get conflictServerUpdatedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {ownerUserId, id};
}

@TableIndex(
  name: 'idx_sync_ops_owner_status_next',
  columns: {#ownerUserId, #status, #nextRetryAt},
)
@TableIndex(
  name: 'idx_sync_ops_entity',
  columns: {#ownerUserId, #entityType, #entityId},
)
class SyncOperations extends Table {
  TextColumn get operationId => text()();
  TextColumn get ownerUserId => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get operationType => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextRetryAt => dateTime().nullable()();
  TextColumn get lastErrorCode => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('pending'))();

  @override
  Set<Column<Object>> get primaryKey => {operationId};
}

class SyncMetadata extends Table {
  TextColumn get ownerUserId => text()();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  TextColumn get lastSyncCursor => text().nullable()();
  TextColumn get lastErrorCode => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {ownerUserId};
}

@TableIndex(
  name: 'idx_cached_guides_platform_sort',
  columns: {#platform, #sortOrder, #title},
)
@TableIndex(
  name: 'idx_cached_guides_lang_cat_sort',
  columns: {#actualLanguage, #categorySlug, #sortOrder, #title},
)
class CachedGuides extends Table {
  TextColumn get slug => text()();
  TextColumn get serverId => text()();
  TextColumn get platform => text()();
  TextColumn get categorySlug =>
      text().withDefault(const Constant('android-data-recovery'))();
  TextColumn get categoryName =>
      text().withDefault(const Constant('Android Data Recovery'))();
  TextColumn get title => text()();
  TextColumn get summary => text()();
  TextColumn get disclaimer => text()();
  TextColumn get difficulty => text().withDefault(const Constant('beginner'))();
  IntColumn get estimatedReadMinutes =>
      integer().withDefault(const Constant(4))();
  BoolColumn get isFeatured => boolean().withDefault(const Constant(false))();
  TextColumn get coverImageRef => text().nullable()();
  TextColumn get stepsJson => text()();
  TextColumn get warningsJson => text().withDefault(const Constant('[]'))();
  TextColumn get prerequisitesJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get relatedSlugsJson => text().withDefault(const Constant('[]'))();
  IntColumn get androidMinSdk => integer().withDefault(const Constant(26))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get requestedLanguage =>
      text().withDefault(const Constant('en'))();
  TextColumn get actualLanguage => text().withDefault(const Constant('en'))();
  BoolColumn get isFallbackLanguage =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get serverUpdatedAt => dateTime()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {slug, actualLanguage};
}

@TableIndex(
  name: 'idx_guide_bookmarks_owner_created',
  columns: {#ownerUserId, #createdAt},
)
class GuideBookmarks extends Table {
  TextColumn get ownerUserId =>
      text().withDefault(const Constant(guestOwnerUserId))();
  TextColumn get slug => text()();
  TextColumn get titleSnapshot => text()();
  TextColumn get platform => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {ownerUserId, slug};
}

class GuideReadingStates extends Table {
  TextColumn get ownerUserId =>
      text().withDefault(const Constant(guestOwnerUserId))();
  TextColumn get slug => text()();
  TextColumn get completedStepsJson =>
      text().withDefault(const Constant('[]'))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {ownerUserId, slug};
}

@TableIndex(name: 'idx_writing_owner_updated', columns: {#ownerUserId, #updatedAt})
class WritingRecords extends Table {
  TextColumn get ownerUserId => text()();
  // A generation UUID for history, or an independent draft UUID.
  TextColumn get id => text()();
  TextColumn get toolId => text()();
  TextColumn get title => text()();
  TextColumn get inputText => text()();
  TextColumn get outputText => text().nullable()();
  TextColumn get language => text()();
  TextColumn get tone => text()();
  TextColumn get lengthSetting => text()();
  TextColumn get optionsJson => text()();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {ownerUserId, id};
}

@DriftDatabase(
  tables: [
    WritingRecords,
    FavoriteTools,
    RecentTools,
    ToolExecutionLogs,
    LocalNotes,
    SyncOperations,
    SyncMetadata,
    CachedGuides,
    GuideBookmarks,
    GuideReadingStates,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  factory AppDatabase.inMemory() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    return AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  }

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.alterTable(
          TableMigration(
            favoriteTools,
            newColumns: [
              favoriteTools.ownerUserId,
              favoriteTools.syncStatus,
              favoriteTools.serverId,
            ],
          ),
        );
        await m.alterTable(
          TableMigration(recentTools, newColumns: [recentTools.ownerUserId]),
        );
        await m.alterTable(
          TableMigration(
            toolExecutionLogs,
            newColumns: [
              toolExecutionLogs.ownerUserId,
              toolExecutionLogs.syncStatus,
            ],
          ),
        );
        await m.alterTable(
          TableMigration(
            localNotes,
            newColumns: [
              localNotes.ownerUserId,
              localNotes.syncStatus,
              localNotes.isDeleted,
              localNotes.serverId,
              localNotes.serverVersion,
              localNotes.serverUpdatedAt,
              localNotes.conflictServerTitle,
              localNotes.conflictServerContent,
              localNotes.conflictServerPinned,
              localNotes.conflictServerUpdatedAt,
            ],
          ),
        );
        await m.createTable(syncOperations);
        await m.createTable(syncMetadata);
        await _createV2Indexes();
      }
      if (from < 3) {
        await m.createTable(cachedGuides);
        await m.createTable(guideBookmarks);
        await m.createTable(guideReadingStates);
        await _createV3Indexes();
        await _createV5Indexes();
      }
      if (from >= 2 && from < 4) {
        await m.addColumn(localNotes, localNotes.serverVersion);
        await m.addColumn(syncOperations, syncOperations.lastAttemptAt);
        await m.addColumn(syncMetadata, syncMetadata.lastSyncCursor);
      }
      if (from >= 3 && from < 5) {
        await m.alterTable(
          TableMigration(
            cachedGuides,
            newColumns: [
              cachedGuides.categorySlug,
              cachedGuides.categoryName,
              cachedGuides.difficulty,
              cachedGuides.estimatedReadMinutes,
              cachedGuides.isFeatured,
              cachedGuides.coverImageRef,
              cachedGuides.warningsJson,
              cachedGuides.prerequisitesJson,
              cachedGuides.relatedSlugsJson,
              cachedGuides.requestedLanguage,
              cachedGuides.actualLanguage,
              cachedGuides.isFallbackLanguage,
            ],
          ),
        );
        await _createV5Indexes();
      }
      if (from < 6) {
        await m.createTable(writingRecords);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_writing_owner_updated ON writing_records (owner_user_id, updated_at)',
        );
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Permanently purges all local account-scoped data for [ownerUserId], used
  /// during account deletion while leaving guest or other accounts intact.
  Future<void> purgeOwnerData(String ownerUserId) async {
    final cleaned = ownerUserId.trim();
    if (cleaned.isEmpty) return;
    await transaction(() async {
      await (delete(writingRecords)..where((t) => t.ownerUserId.equals(cleaned))).go();
      await (delete(
        favoriteTools,
      )..where((t) => t.ownerUserId.equals(cleaned))).go();
      await (delete(
        recentTools,
      )..where((t) => t.ownerUserId.equals(cleaned))).go();
      await (delete(
        toolExecutionLogs,
      )..where((t) => t.ownerUserId.equals(cleaned))).go();
      await (delete(
        localNotes,
      )..where((t) => t.ownerUserId.equals(cleaned))).go();
      await (delete(
        syncOperations,
      )..where((t) => t.ownerUserId.equals(cleaned))).go();
      await (delete(
        syncMetadata,
      )..where((t) => t.ownerUserId.equals(cleaned))).go();
      await (delete(
        guideBookmarks,
      )..where((t) => t.ownerUserId.equals(cleaned))).go();
      await (delete(
        guideReadingStates,
      )..where((t) => t.ownerUserId.equals(cleaned))).go();
    });
  }

  Future<void> _createV2Indexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_favorites_owner_created ON favorite_tools (owner_user_id, created_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_recent_tools_owner_last_used ON recent_tools (owner_user_id, last_used_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_exec_logs_owner_executed ON tool_execution_logs (owner_user_id, executed_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_exec_logs_slug ON tool_execution_logs (slug)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_local_notes_owner_pin_updated ON local_notes (owner_user_id, is_pinned, updated_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_sync_ops_owner_status_next ON sync_operations (owner_user_id, status, next_retry_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_sync_ops_entity ON sync_operations (owner_user_id, entity_type, entity_id)',
    );
  }

  Future<void> _createV3Indexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_cached_guides_platform_sort ON cached_guides (platform, sort_order, title)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_guide_bookmarks_owner_created ON guide_bookmarks (owner_user_id, created_at)',
    );
  }

  Future<void> _createV5Indexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_cached_guides_lang_cat_sort ON cached_guides (actual_language, category_slug, sort_order, title)',
    );
  }

  /// Exports a safe, non-sensitive JSON snapshot of tool favorites and usage
  /// metadata for a specific [ownerUserId] (defaults to guest).
  /// Never includes auth tokens, passwords, UPI/Wi-Fi secrets, or note bodies.
  Future<String> exportSafeMetadataSnapshot({
    String ownerUserId = guestOwnerUserId,
  }) async {
    final favorites =
        await (select(favoriteTools)
              ..where((t) => t.ownerUserId.equals(ownerUserId))
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
            .get();
    final recent =
        await (select(recentTools)
              ..where((t) => t.ownerUserId.equals(ownerUserId))
              ..orderBy([(t) => OrderingTerm.desc(t.lastUsedAt)]))
            .get();
    final logs =
        await (select(toolExecutionLogs)
              ..where((t) => t.ownerUserId.equals(ownerUserId))
              ..orderBy([(t) => OrderingTerm.desc(t.executedAt)]))
            .get();

    final payload = <String, dynamic>{
      'schema_version': schemaVersion,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'favorites': favorites
          .map(
            (f) => {
              'slug': f.slug,
              'tool_name': f.toolName,
              'category_slug': f.categorySlug,
              'execution_mode': f.executionMode,
              'sync_status': f.syncStatus,
              'created_at': f.createdAt.toUtc().toIso8601String(),
            },
          )
          .toList(growable: false),
      'recent_tools': recent
          .map(
            (r) => {
              'slug': r.slug,
              'tool_name': r.toolName,
              'execution_count': r.executionCount,
              'last_used_at': r.lastUsedAt.toUtc().toIso8601String(),
            },
          )
          .toList(growable: false),
      'execution_logs_count': logs.length,
    };
    return jsonEncode(payload);
  }
}
