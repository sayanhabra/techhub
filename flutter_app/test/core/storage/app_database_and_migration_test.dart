import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/core/storage/app_database.dart';
import 'package:techhub_app/core/storage/legacy_data_migrator.dart';
import 'package:techhub_app/features/tools/data/local_history_store.dart';
import 'package:techhub_app/features/tools/data/local_notes_store.dart';

void main() {
  group('AppDatabase v3 schema, migrations, and safe export', () {
    test('initializes v3 tables, indexes, CRUD, and duplicate guards', () async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      expect(db.schemaVersion, 5);

      final fkRows = await db.customSelect('PRAGMA foreign_keys').get();
      expect(fkRows.single.data['foreign_keys'], 1);

      final indexRows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%'",
          )
          .get();
      final indexNames = indexRows.map((r) => r.data['name'] as String).toSet();
      expect(
        indexNames,
        containsAll([
          'idx_favorites_owner_created',
          'idx_recent_tools_owner_last_used',
          'idx_exec_logs_owner_executed',
          'idx_exec_logs_slug',
          'idx_local_notes_owner_pin_updated',
          'idx_sync_ops_owner_status_next',
          'idx_sync_ops_entity',
          'idx_cached_guides_platform_sort',
          'idx_guide_bookmarks_owner_created',
        ]),
      );

      final now = DateTime.utc(2026, 12, 18, 10, 0);
      await db
          .into(db.favoriteTools)
          .insert(
            FavoriteToolsCompanion.insert(
              slug: 'gst-calculator',
              toolName: 'GST Calculator',
              createdAt: now,
            ),
            mode: InsertMode.insertOrReplace,
          );
      // Re-inserting same (ownerUserId, slug) updates without duplicating.
      await db
          .into(db.favoriteTools)
          .insert(
            FavoriteToolsCompanion.insert(
              slug: 'gst-calculator',
              toolName: 'GST Calculator Updated',
              createdAt: now.add(const Duration(minutes: 1)),
            ),
            mode: InsertMode.insertOrReplace,
          );
      final favorites = await db.select(db.favoriteTools).get();
      expect(favorites, hasLength(1));
      expect(favorites.single.toolName, 'GST Calculator Updated');

      await db
          .into(db.localNotes)
          .insert(
            LocalNotesCompanion.insert(
              id: 'n1',
              title: 'Secret Note',
              content: 'Private user text',
              createdAt: now,
              updatedAt: now,
            ),
          );
      final snapshotJson = await db.exportSafeMetadataSnapshot();
      final decoded = jsonDecode(snapshotJson) as Map<String, dynamic>;
      expect(decoded['schema_version'], 5);
      expect((decoded['favorites'] as List), hasLength(1));
      expect(snapshotJson, isNot(contains('Private user text')));
    });

    test('persists records across SQLite database close and reopen', () async {
      final tempDir = Directory.systemTemp.createTempSync('techhub_db_reopen_');
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });
      final dbFile = File('${tempDir.path}/techhub_test.sqlite');

      final db1 = AppDatabase(NativeDatabase(dbFile));
      await db1
          .into(db1.favoriteTools)
          .insert(
            FavoriteToolsCompanion.insert(
              slug: 'upi-qr-generator',
              toolName: 'UPI QR Generator',
              createdAt: DateTime.utc(2026, 12, 18, 12, 0),
            ),
          );
      await db1
          .into(db1.localNotes)
          .insert(
            LocalNotesCompanion.insert(
              id: 'note-persist',
              title: 'Saved Offline',
              content: 'Reopen test body',
              isPinned: const Value(true),
              createdAt: DateTime.utc(2026, 12, 18, 12, 0),
              updatedAt: DateTime.utc(2026, 12, 18, 12, 0),
            ),
          );
      await db1.close();

      // Reopen a brand new database instance pointing to the same SQLite file.
      final db2 = AppDatabase(NativeDatabase(dbFile));
      addTearDown(db2.close);

      final favs = await db2.select(db2.favoriteTools).get();
      final notes = await db2.select(db2.localNotes).get();
      expect(favs, hasLength(1));
      expect(favs.single.slug, 'upi-qr-generator');
      expect(notes, hasLength(1));
      expect(notes.single.title, 'Saved Offline');
      expect(notes.single.isPinned, isTrue);
    });

    test(
      'upgrades existing Phase 8 v1 SQLite database to v2 without losing user data',
      () async {
        final tempDir = Directory.systemTemp.createTempSync(
          'techhub_v1_to_v2_',
        );
        addTearDown(() {
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        });
        final dbFile = File('${tempDir.path}/legacy_v1.sqlite');

        final v1Seeded = AppDatabase(
          NativeDatabase(
            dbFile,
            setup: (rawDb) {
              if (rawDb.userVersion == 0) {
                rawDb.execute('''
                CREATE TABLE favorite_tools (
                  slug TEXT NOT NULL PRIMARY KEY,
                  tool_name TEXT NOT NULL,
                  category_slug TEXT NULL,
                  category_name TEXT NULL,
                  short_description TEXT NOT NULL DEFAULT '',
                  icon_name TEXT NOT NULL DEFAULT 'build',
                  execution_mode TEXT NOT NULL DEFAULT 'offline',
                  is_premium INTEGER NOT NULL DEFAULT 0,
                  created_at INTEGER NOT NULL
                );
                CREATE TABLE recent_tools (
                  slug TEXT NOT NULL PRIMARY KEY,
                  tool_name TEXT NOT NULL,
                  category_slug TEXT NULL,
                  category_name TEXT NULL,
                  last_summary TEXT NOT NULL DEFAULT '',
                  last_used_at INTEGER NOT NULL,
                  execution_count INTEGER NOT NULL DEFAULT 1
                );
                CREATE TABLE tool_execution_logs (
                  id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                  slug TEXT NOT NULL,
                  tool_name TEXT NOT NULL,
                  status TEXT NOT NULL,
                  safe_summary TEXT NOT NULL,
                  duration_ms INTEGER NULL,
                  executed_at INTEGER NOT NULL
                );
                CREATE TABLE local_notes (
                  id TEXT NOT NULL PRIMARY KEY,
                  title TEXT NOT NULL,
                  content TEXT NOT NULL,
                  is_pinned INTEGER NOT NULL DEFAULT 0,
                  created_at INTEGER NOT NULL,
                  updated_at INTEGER NOT NULL
                );
                INSERT INTO favorite_tools (slug, tool_name, created_at)
                  VALUES ('gst-calculator', 'GST Calculator', 1766052000);
                INSERT INTO recent_tools (slug, tool_name, last_summary, last_used_at, execution_count)
                  VALUES ('gst-calculator', 'GST Calculator', 'GST 18%', 1766052000, 3);
                INSERT INTO tool_execution_logs (slug, tool_name, status, safe_summary, executed_at)
                  VALUES ('gst-calculator', 'GST Calculator', 'success', 'GST 18%', 1766052000);
                INSERT INTO local_notes (id, title, content, is_pinned, created_at, updated_at)
                  VALUES ('v1-note', 'Existing Note', 'Preserved body', 1, 1766052000, 1766052000);
                PRAGMA user_version = 1;
              ''');
              }
            },
          ),
        );
        addTearDown(v1Seeded.close);

        final favs = await v1Seeded.select(v1Seeded.favoriteTools).get();
        final recents = await v1Seeded.select(v1Seeded.recentTools).get();
        final logs = await v1Seeded.select(v1Seeded.toolExecutionLogs).get();
        final notes = await v1Seeded.select(v1Seeded.localNotes).get();
        final syncOps = await v1Seeded.select(v1Seeded.syncOperations).get();

        expect(favs, hasLength(1));
        expect(favs.single.ownerUserId, guestOwnerUserId);
        expect(favs.single.syncStatus, 'localOnly');
        expect(recents, hasLength(1));
        expect(recents.single.executionCount, 3);
        expect(logs, hasLength(1));
        expect(notes, hasLength(1));
        expect(notes.single.title, 'Existing Note');
        expect(notes.single.isPinned, isTrue);
        expect(syncOps, isEmpty);
      },
    );

    test(
      'upgrades existing Phase 9 v2 SQLite database to v3 without losing data and creates guide tables',
      () async {
        final tempDir = Directory.systemTemp.createTempSync(
          'techhub_v2_to_v3_',
        );
        addTearDown(() {
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        });
        final dbFile = File('${tempDir.path}/legacy_v2.sqlite');

        final upgraded = AppDatabase(
          NativeDatabase(
            dbFile,
            setup: (rawDb) {
              if (rawDb.userVersion == 0) {
                rawDb.execute('''
                CREATE TABLE favorite_tools (
                  owner_user_id TEXT NOT NULL DEFAULT 'guest',
                  slug TEXT NOT NULL,
                  tool_name TEXT NOT NULL,
                  category_slug TEXT NULL,
                  category_name TEXT NULL,
                  short_description TEXT NOT NULL DEFAULT '',
                  icon_name TEXT NOT NULL DEFAULT 'build',
                  execution_mode TEXT NOT NULL DEFAULT 'offline',
                  is_premium INTEGER NOT NULL DEFAULT 0,
                  created_at INTEGER NOT NULL,
                  sync_status TEXT NOT NULL DEFAULT 'localOnly',
                  last_synced_at INTEGER NULL,
                  is_pending_delete INTEGER NOT NULL DEFAULT 0,
                  PRIMARY KEY (owner_user_id, slug)
                );
                CREATE TABLE recent_tools (
                  owner_user_id TEXT NOT NULL DEFAULT 'guest',
                  slug TEXT NOT NULL,
                  tool_name TEXT NOT NULL,
                  category_slug TEXT NULL,
                  category_name TEXT NULL,
                  last_summary TEXT NOT NULL DEFAULT '',
                  last_used_at INTEGER NOT NULL,
                  execution_count INTEGER NOT NULL DEFAULT 1,
                  PRIMARY KEY (owner_user_id, slug)
                );
                CREATE TABLE tool_execution_logs (
                  id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                  owner_user_id TEXT NOT NULL DEFAULT 'guest',
                  slug TEXT NOT NULL,
                  tool_name TEXT NOT NULL,
                  status TEXT NOT NULL,
                  safe_summary TEXT NOT NULL,
                  duration_ms INTEGER NULL,
                  executed_at INTEGER NOT NULL
                );
                CREATE TABLE local_notes (
                  id TEXT NOT NULL PRIMARY KEY,
                  owner_user_id TEXT NOT NULL DEFAULT 'guest',
                  title TEXT NOT NULL,
                  content TEXT NOT NULL,
                  is_pinned INTEGER NOT NULL DEFAULT 0,
                  created_at INTEGER NOT NULL,
                  updated_at INTEGER NOT NULL,
                  server_id TEXT NULL,
                  sync_status TEXT NOT NULL DEFAULT 'localOnly',
                  last_synced_at INTEGER NULL,
                  is_deleted INTEGER NOT NULL DEFAULT 0,
                  has_conflict INTEGER NOT NULL DEFAULT 0
                );
                CREATE TABLE sync_operations (
                  operation_id TEXT NOT NULL PRIMARY KEY,
                  owner_user_id TEXT NOT NULL,
                  entity_type TEXT NOT NULL,
                  entity_id TEXT NOT NULL,
                  operation_type TEXT NOT NULL,
                  payload_json TEXT NOT NULL,
                  created_at INTEGER NOT NULL,
                  retry_count INTEGER NOT NULL DEFAULT 0,
                  next_retry_at INTEGER NULL,
                  last_error_code TEXT NULL,
                  status TEXT NOT NULL DEFAULT 'pending'
                );
                CREATE TABLE sync_metadata (
                  owner_user_id TEXT NOT NULL PRIMARY KEY,
                  last_synced_at INTEGER NULL,
                  last_error_code TEXT NULL
                );
                INSERT INTO favorite_tools (owner_user_id, slug, tool_name, created_at)
                  VALUES ('user-1', 'age-calculator', 'Age Calculator', 1766052000);
                INSERT INTO local_notes (id, owner_user_id, title, content, created_at, updated_at)
                  VALUES ('v2-note', 'user-1', 'V2 Note', 'Keep me safe', 1766052000, 1766052000);
                PRAGMA user_version = 2;
              ''');
              }
            },
          ),
        );
        addTearDown(upgraded.close);

        expect(upgraded.schemaVersion, 5);
        final favs = await upgraded.select(upgraded.favoriteTools).get();
        final notes = await upgraded.select(upgraded.localNotes).get();
        expect(favs, hasLength(1));
        expect(favs.single.ownerUserId, 'user-1');
        expect(favs.single.slug, 'age-calculator');
        expect(notes, hasLength(1));
        expect(notes.single.title, 'V2 Note');

        final now = DateTime.utc(2026, 12, 18, 12, 0);
        await upgraded
            .into(upgraded.cachedGuides)
            .insert(
              CachedGuidesCompanion.insert(
                slug: 'whatsapp-google-drive-restore',
                serverId: 'g-1',
                platform: 'whatsapp',
                title: 'Restore WhatsApp Chats',
                summary: 'Step-by-step backup restore',
                disclaimer: 'Informational recovery steps only.',
                stepsJson: '[]',
                serverUpdatedAt: now,
                cachedAt: now,
              ),
            );
        await upgraded
            .into(upgraded.guideBookmarks)
            .insert(
              GuideBookmarksCompanion.insert(
                slug: 'whatsapp-google-drive-restore',
                titleSnapshot: 'Restore WhatsApp Chats',
                platform: 'whatsapp',
                createdAt: now,
              ),
            );
        await upgraded
            .into(upgraded.guideReadingStates)
            .insert(
              GuideReadingStatesCompanion.insert(
                slug: 'whatsapp-google-drive-restore',
                completedStepsJson: const Value('[1]'),
                updatedAt: now,
              ),
            );

        expect(
          await upgraded.select(upgraded.cachedGuides).get(),
          hasLength(1),
        );
        expect(
          await upgraded.select(upgraded.guideBookmarks).get(),
          hasLength(1),
        );
        expect(
          await upgraded.select(upgraded.guideReadingStates).get(),
          hasLength(1),
        );
      },
    );

    test(
      'upgrades v3 database to v4, adds lastAttemptAt/lastSyncCursor/serverVersion, and purges owner data safely',
      () async {
        final tempDir = Directory.systemTemp.createTempSync(
          'techhub_v3_to_v4_',
        );
        addTearDown(() {
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        });
        final dbFile = File('${tempDir.path}/legacy_v3.sqlite');

        final upgraded = AppDatabase(
          NativeDatabase(
            dbFile,
            setup: (rawDb) {
              if (rawDb.userVersion == 0) {
                rawDb.execute('''
                CREATE TABLE favorite_tools (
                  owner_user_id TEXT NOT NULL DEFAULT 'guest',
                  slug TEXT NOT NULL,
                  tool_name TEXT NOT NULL,
                  category_slug TEXT NULL,
                  category_name TEXT NULL,
                  short_description TEXT NOT NULL DEFAULT '',
                  icon_name TEXT NOT NULL DEFAULT 'build',
                  execution_mode TEXT NOT NULL DEFAULT 'offline',
                  is_premium INTEGER NOT NULL DEFAULT 0,
                  sync_status TEXT NOT NULL DEFAULT 'localOnly',
                  server_id TEXT NULL,
                  created_at INTEGER NOT NULL,
                  PRIMARY KEY (owner_user_id, slug)
                );
                CREATE TABLE recent_tools (
                  owner_user_id TEXT NOT NULL DEFAULT 'guest',
                  slug TEXT NOT NULL,
                  tool_name TEXT NOT NULL,
                  category_slug TEXT NULL,
                  category_name TEXT NULL,
                  last_summary TEXT NOT NULL DEFAULT '',
                  last_used_at INTEGER NOT NULL,
                  execution_count INTEGER NOT NULL DEFAULT 1,
                  PRIMARY KEY (owner_user_id, slug)
                );
                CREATE TABLE tool_execution_logs (
                  id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                  owner_user_id TEXT NOT NULL DEFAULT 'guest',
                  slug TEXT NOT NULL,
                  tool_name TEXT NOT NULL,
                  status TEXT NOT NULL,
                  safe_summary TEXT NOT NULL,
                  duration_ms INTEGER NULL,
                  sync_status TEXT NOT NULL DEFAULT 'localOnly',
                  executed_at INTEGER NOT NULL
                );
                CREATE TABLE local_notes (
                  owner_user_id TEXT NOT NULL DEFAULT 'guest',
                  id TEXT NOT NULL,
                  title TEXT NOT NULL,
                  content TEXT NOT NULL,
                  is_pinned INTEGER NOT NULL DEFAULT 0,
                  sync_status TEXT NOT NULL DEFAULT 'localOnly',
                  is_deleted INTEGER NOT NULL DEFAULT 0,
                  server_id TEXT NULL,
                  server_updated_at INTEGER NULL,
                  conflict_server_title TEXT NULL,
                  conflict_server_content TEXT NULL,
                  conflict_server_pinned INTEGER NULL,
                  conflict_server_updated_at INTEGER NULL,
                  created_at INTEGER NOT NULL,
                  updated_at INTEGER NOT NULL,
                  PRIMARY KEY (owner_user_id, id)
                );
                CREATE TABLE sync_operations (
                  operation_id TEXT NOT NULL PRIMARY KEY,
                  owner_user_id TEXT NOT NULL,
                  entity_type TEXT NOT NULL,
                  entity_id TEXT NOT NULL,
                  operation_type TEXT NOT NULL,
                  payload_json TEXT NOT NULL,
                  created_at INTEGER NOT NULL,
                  retry_count INTEGER NOT NULL DEFAULT 0,
                  next_retry_at INTEGER NULL,
                  last_error_code TEXT NULL,
                  status TEXT NOT NULL DEFAULT 'pending'
                );
                CREATE TABLE sync_metadata (
                  owner_user_id TEXT NOT NULL PRIMARY KEY,
                  last_synced_at INTEGER NULL,
                  last_error_code TEXT NULL
                );
                CREATE TABLE cached_guides (
                  slug TEXT NOT NULL PRIMARY KEY,
                  server_id TEXT NOT NULL,
                  platform TEXT NOT NULL,
                  title TEXT NOT NULL,
                  summary TEXT NOT NULL,
                  disclaimer TEXT NOT NULL,
                  steps_json TEXT NOT NULL,
                  android_min_sdk INTEGER NOT NULL DEFAULT 26,
                  sort_order INTEGER NOT NULL DEFAULT 0,
                  server_updated_at INTEGER NOT NULL,
                  cached_at INTEGER NOT NULL
                );
                CREATE TABLE guide_bookmarks (
                  owner_user_id TEXT NOT NULL DEFAULT 'guest',
                  slug TEXT NOT NULL,
                  title_snapshot TEXT NOT NULL,
                  platform TEXT NOT NULL,
                  created_at INTEGER NOT NULL,
                  PRIMARY KEY (owner_user_id, slug)
                );
                CREATE TABLE guide_reading_states (
                  owner_user_id TEXT NOT NULL DEFAULT 'guest',
                  slug TEXT NOT NULL,
                  completed_steps_json TEXT NOT NULL DEFAULT '[]',
                  updated_at INTEGER NOT NULL,
                  PRIMARY KEY (owner_user_id, slug)
                );
                INSERT INTO favorite_tools (owner_user_id, slug, tool_name, created_at)
                  VALUES ('user-del', 'gst-calculator', 'GST Calculator', 1766052000),
                         ('guest', 'upi-qr-generator', 'UPI QR', 1766052000);
                INSERT INTO local_notes (owner_user_id, id, title, content, created_at, updated_at)
                  VALUES ('user-del', 'n-del', 'Delete Me', 'Body', 1766052000, 1766052000);
                INSERT INTO sync_operations (operation_id, owner_user_id, entity_type, entity_id, operation_type, payload_json, created_at)
                  VALUES ('op-v3', 'user-del', 'note', 'n-del', 'upsert', '{}', 1766052000);
                INSERT INTO sync_metadata (owner_user_id, last_synced_at)
                  VALUES ('user-del', 1766052000);
                PRAGMA user_version = 3;
              ''');
              }
            },
          ),
        );
        addTearDown(upgraded.close);

        expect(upgraded.schemaVersion, 5);
        final op = await upgraded.select(upgraded.syncOperations).getSingle();
        expect(op.lastAttemptAt, isNull);
        final note = await upgraded.select(upgraded.localNotes).getSingle();
        expect(note.serverVersion, isNull);
        final meta = await upgraded.select(upgraded.syncMetadata).getSingle();
        expect(meta.lastSyncCursor, isNull);

        await upgraded.purgeOwnerData('user-del');
        final remainingFavs = await upgraded
            .select(upgraded.favoriteTools)
            .get();
        expect(remainingFavs, hasLength(1));
        expect(remainingFavs.single.ownerUserId, guestOwnerUserId);
        expect(await upgraded.select(upgraded.localNotes).get(), isEmpty);
        expect(await upgraded.select(upgraded.syncOperations).get(), isEmpty);
        expect(await upgraded.select(upgraded.syncMetadata).get(), isEmpty);
      },
    );

    test(
      'upgrades v4 cached_guides to v5 composite key (slug, actual_language) cleanly',
      () async {
        final tempDir = Directory.systemTemp.createTempSync(
          'techhub_v4_to_v5_',
        );
        addTearDown(() {
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        });
        final dbFile = File('${tempDir.path}/legacy_v4.sqlite');

        final upgraded = AppDatabase(
          NativeDatabase(
            dbFile,
            setup: (rawDb) {
              if (rawDb.userVersion == 0) {
                rawDb.execute('''
                CREATE TABLE favorite_tools (
                  owner_user_id TEXT NOT NULL DEFAULT 'guest',
                  slug TEXT NOT NULL,
                  tool_name TEXT NOT NULL,
                  category_slug TEXT NULL,
                  category_name TEXT NULL,
                  short_description TEXT NOT NULL DEFAULT '',
                  icon_name TEXT NOT NULL DEFAULT 'build',
                  execution_mode TEXT NOT NULL DEFAULT 'offline',
                  is_premium INTEGER NOT NULL DEFAULT 0,
                  sync_status TEXT NOT NULL DEFAULT 'localOnly',
                  server_id TEXT NULL,
                  created_at INTEGER NOT NULL,
                  PRIMARY KEY (owner_user_id, slug)
                );
                CREATE TABLE recent_tools (
                  owner_user_id TEXT NOT NULL DEFAULT 'guest',
                  slug TEXT NOT NULL,
                  tool_name TEXT NOT NULL,
                  category_slug TEXT NULL,
                  category_name TEXT NULL,
                  last_summary TEXT NOT NULL DEFAULT '',
                  last_used_at INTEGER NOT NULL,
                  execution_count INTEGER NOT NULL DEFAULT 1,
                  PRIMARY KEY (owner_user_id, slug)
                );
                CREATE TABLE tool_execution_logs (
                  id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                  owner_user_id TEXT NOT NULL DEFAULT 'guest',
                  slug TEXT NOT NULL,
                  tool_name TEXT NOT NULL,
                  status TEXT NOT NULL,
                  safe_summary TEXT NOT NULL,
                  duration_ms INTEGER NULL,
                  sync_status TEXT NOT NULL DEFAULT 'localOnly',
                  executed_at INTEGER NOT NULL
                );
                CREATE TABLE local_notes (
                  owner_user_id TEXT NOT NULL DEFAULT 'guest',
                  id TEXT NOT NULL,
                  title TEXT NOT NULL,
                  content TEXT NOT NULL,
                  is_pinned INTEGER NOT NULL DEFAULT 0,
                  sync_status TEXT NOT NULL DEFAULT 'localOnly',
                  is_deleted INTEGER NOT NULL DEFAULT 0,
                  server_id TEXT NULL,
                  server_version INTEGER NULL,
                  server_updated_at INTEGER NULL,
                  conflict_server_title TEXT NULL,
                  conflict_server_content TEXT NULL,
                  conflict_server_pinned INTEGER NULL,
                  conflict_server_updated_at INTEGER NULL,
                  created_at INTEGER NOT NULL,
                  updated_at INTEGER NOT NULL,
                  PRIMARY KEY (owner_user_id, id)
                );
                CREATE TABLE sync_operations (
                  operation_id TEXT NOT NULL PRIMARY KEY,
                  owner_user_id TEXT NOT NULL,
                  entity_type TEXT NOT NULL,
                  entity_id TEXT NOT NULL,
                  operation_type TEXT NOT NULL,
                  payload_json TEXT NOT NULL,
                  created_at INTEGER NOT NULL,
                  last_attempt_at INTEGER NULL,
                  retry_count INTEGER NOT NULL DEFAULT 0,
                  next_retry_at INTEGER NULL,
                  last_error_code TEXT NULL,
                  status TEXT NOT NULL DEFAULT 'pending'
                );
                CREATE TABLE sync_metadata (
                  owner_user_id TEXT NOT NULL PRIMARY KEY,
                  last_synced_at INTEGER NULL,
                  last_sync_cursor TEXT NULL,
                  last_error_code TEXT NULL
                );
                CREATE TABLE cached_guides (
                  slug TEXT NOT NULL PRIMARY KEY,
                  server_id TEXT NOT NULL,
                  platform TEXT NOT NULL,
                  title TEXT NOT NULL,
                  summary TEXT NOT NULL,
                  disclaimer TEXT NOT NULL,
                  steps_json TEXT NOT NULL,
                  android_min_sdk INTEGER NOT NULL DEFAULT 26,
                  sort_order INTEGER NOT NULL DEFAULT 0,
                  server_updated_at INTEGER NOT NULL,
                  cached_at INTEGER NOT NULL
                );
                CREATE TABLE guide_bookmarks (
                  owner_user_id TEXT NOT NULL DEFAULT 'guest',
                  slug TEXT NOT NULL,
                  title_snapshot TEXT NOT NULL,
                  platform TEXT NOT NULL,
                  created_at INTEGER NOT NULL,
                  PRIMARY KEY (owner_user_id, slug)
                );
                CREATE TABLE guide_reading_states (
                  owner_user_id TEXT NOT NULL DEFAULT 'guest',
                  slug TEXT NOT NULL,
                  completed_steps_json TEXT NOT NULL DEFAULT '[]',
                  updated_at INTEGER NOT NULL,
                  PRIMARY KEY (owner_user_id, slug)
                );
                INSERT INTO cached_guides (slug, server_id, platform, title, summary, disclaimer, steps_json, server_updated_at, cached_at)
                  VALUES ('wa-guide', 'srv-1', 'whatsapp', 'Old EN Title', 'Summary', 'Disclaimer', '[]', 1766052000, 1766052000);
                PRAGMA user_version = 4;
              ''');
              }
            },
          ),
        );
        addTearDown(upgraded.close);

        expect(upgraded.schemaVersion, 5);
        final rowsBefore = await upgraded.select(upgraded.cachedGuides).get();
        expect(rowsBefore, hasLength(1));
        expect(rowsBefore.single.actualLanguage, 'en');

        final now = DateTime.utc(2026, 12, 19, 10, 0);
        await upgraded
            .into(upgraded.cachedGuides)
            .insert(
              CachedGuidesCompanion.insert(
                slug: 'wa-guide',
                serverId: 'srv-1',
                platform: 'whatsapp',
                title: 'বাংলা শিরোনাম',
                summary: 'সারাংশ',
                disclaimer: 'সতর্কতা',
                stepsJson: '[]',
                actualLanguage: const Value('bn'),
                requestedLanguage: const Value('bn'),
                serverUpdatedAt: now,
                cachedAt: now,
              ),
            );
        final rowsAfter = await upgraded.select(upgraded.cachedGuides).get();
        expect(rowsAfter, hasLength(2));
      },
    );
  });

  group('LegacyDataMigrator', () {
    test(
      'migrates SharedPreferences notes & history once without deleting legacy data',
      () async {
        SharedPreferences.setMockInitialValues({
          SharedPrefsNotesStore.storageKey: jsonEncode([
            {
              'id': 'legacy-1',
              'title': 'Legacy Title',
              'content': 'Legacy Body',
              'updated_at': '2026-12-18T08:00:00Z',
            },
          ]),
          LocalHistoryController.storageKey: jsonEncode([
            {
              'slug': 'gst-calculator',
              'tool_name': 'GST Calculator',
              'summary': 'GST 18% • ₹1180.00',
              'executed_at': '2026-12-18T09:00:00Z',
            },
          ]),
        });
        final prefs = await SharedPreferences.getInstance();
        final db = AppDatabase.inMemory();
        addTearDown(db.close);

        final migrator = LegacyDataMigrator(db: db, prefs: prefs);
        final report1 = await migrator.migrateIfNeeded();
        expect(report1.failed, isFalse);
        expect(report1.alreadyMigrated, isFalse);
        expect(report1.notesMigrated, 1);
        expect(report1.recentToolsMigrated, 1);

        expect(prefs.getString(SharedPrefsNotesStore.storageKey), isNotNull);
        expect(prefs.getString(LocalHistoryController.storageKey), isNotNull);
        expect(prefs.getBool(LegacyDataMigrator.migratedFlagKey), isTrue);

        final report2 = await migrator.migrateIfNeeded();
        expect(report2.alreadyMigrated, isTrue);
        expect(report2.notesMigrated, 0);

        final notes = await db.select(db.localNotes).get();
        final recent = await db.select(db.recentTools).get();
        expect(notes, hasLength(1));
        expect(notes.single.title, 'Legacy Title');
        expect(recent, hasLength(1));
        expect(recent.single.slug, 'gst-calculator');
      },
    );

    test('handles malformed legacy JSON gracefully without crashing', () async {
      SharedPreferences.setMockInitialValues({
        SharedPrefsNotesStore.storageKey: '{corrupted-json',
        LocalHistoryController.storageKey: 'not-a-list',
      });
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      final migrator = LegacyDataMigrator(db: db, prefs: prefs);
      final report = await migrator.migrateIfNeeded();
      expect(report.failed, isFalse);
      expect(report.notesMigrated, 0);
      expect(report.recentToolsMigrated, 0);
    });
  });
}
