import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/core/storage/app_database.dart' show AppDatabase;
import 'package:techhub_app/core/storage/legacy_data_migrator.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/features/favorites/data/drift_favorites_repository.dart';
import 'package:techhub_app/features/favorites/domain/favorite_tool.dart';
import 'package:techhub_app/features/history/data/drift_history_repository.dart';
import 'package:techhub_app/features/history/data/safe_history_sanitizer.dart';
import 'package:techhub_app/features/history/domain/tool_execution_log.dart';
import 'package:techhub_app/features/notes/data/drift_notes_repository.dart';
import 'package:techhub_app/features/tools/data/local_notes_store.dart';
import 'package:techhub_app/features/tools/domain/tool_capability.dart';

void main() {
  group('DriftFavoritesRepository', () {
    test(
      'adds, toggles, deduplicates, sorts newest-first, and persists across reopen',
      () async {
        final tempDir = Directory.systemTemp.createTempSync(
          'techhub_fav_repo_',
        );
        addTearDown(() {
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        });
        final dbFile = File('${tempDir.path}/favs.sqlite');

        final db1 = AppDatabase(NativeDatabase(dbFile));
        final repo1 = DriftFavoritesRepository(db1);

        final gst = FavoriteTool(
          slug: 'gst-calculator',
          toolName: 'GST Calculator',
          categorySlug: 'everyday-tools',
          categoryName: 'Everyday Tools',
          shortDescription: 'Calculate GST',
          iconName: 'calculate',
          executionMode: ToolExecutionMode.offline,
          isPremium: false,
          createdAt: DateTime.utc(2026, 12, 18, 10, 0),
        );
        final upi = FavoriteTool(
          slug: 'upi-qr-generator',
          toolName: 'UPI QR Generator',
          categorySlug: 'qr-barcode',
          categoryName: 'QR & Barcode',
          shortDescription: 'Build UPI QR',
          iconName: 'qr_code',
          executionMode: ToolExecutionMode.offline,
          isPremium: false,
          createdAt: DateTime.utc(2026, 12, 18, 10, 5),
        );

        await repo1.addFavorite(gst);
        await repo1.addFavorite(gst); // Duplicate add should not create 2 rows
        await repo1.addFavorite(upi);

        final list = await repo1.getFavorites();
        expect(list.map((e) => e.slug), ['upi-qr-generator', 'gst-calculator']);
        expect(await repo1.isFavorite('gst-calculator'), isTrue);

        final toggledOff = await repo1.toggleFavorite(gst);
        expect(toggledOff, isFalse);
        expect(await repo1.isFavorite('gst-calculator'), isFalse);

        await db1.close();

        // Recreate database + repository from the same file.
        final db2 = AppDatabase(NativeDatabase(dbFile));
        addTearDown(db2.close);
        final repo2 = DriftFavoritesRepository(db2);

        final restored = await repo2.getFavorites();
        expect(restored, hasLength(1));
        expect(restored.single.slug, 'upi-qr-generator');
        expect(restored.single.categoryName, 'QR & Barcode');

        await repo2.removeFavorite('upi-qr-generator');
        expect(await repo2.getFavorites(), isEmpty);
      },
    );
  });

  group('DriftHistoryRepository & SafeHistorySanitizer', () {
    test(
      'tracks successful runs, increments counts, excludes failures from recent tools, and enforces caps',
      () async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        final repo = DriftHistoryRepository(
          db: db,
          maxRecentTools: 2,
          maxExecutionLogs: 3,
        );

        await repo.recordSuccess(
          slug: 'gst-calculator',
          toolName: 'GST Calculator',
          categorySlug: 'everyday-tools',
          categoryName: 'Everyday Tools',
          safeSummary: 'GST 18% • ₹1180.00',
          durationMs: 2,
          executedAt: DateTime.utc(2026, 12, 18, 10, 0),
        );
        await repo.recordSuccess(
          slug: 'gst-calculator',
          toolName: 'GST Calculator',
          categorySlug: 'everyday-tools',
          categoryName: 'Everyday Tools',
          safeSummary: 'GST 12% • ₹1120.00',
          durationMs: 1,
          executedAt: DateTime.utc(2026, 12, 18, 10, 1),
        );
        // Record failure -> must appear in logs ONLY, never in recent_tools!
        await repo.recordFailure(
          slug: 'wifi-qr-generator',
          toolName: 'Wi-Fi QR Generator',
          safeFailureSummary: SafeHistorySanitizer.sanitizeFailureCode(
            ToolValidationCode.weakWifiPassword,
          ),
          executedAt: DateTime.utc(2026, 12, 18, 10, 2),
        );

        final recentAfterFail = await repo.getRecentTools();
        expect(recentAfterFail, hasLength(1));
        expect(recentAfterFail.single.slug, 'gst-calculator');
        expect(recentAfterFail.single.executionCount, 2);
        expect(recentAfterFail.single.lastSummary, 'GST 12% • ₹1120.00');

        // Add two more distinct successful tools -> recent cap (2) trims oldest.
        await repo.recordSuccess(
          slug: 'upi-qr-generator',
          toolName: 'UPI QR Generator',
          safeSummary: 'merchant@upi ₹500',
          executedAt: DateTime.utc(2026, 12, 18, 10, 3),
        );
        await repo.recordSuccess(
          slug: 'image-compress',
          toolName: 'Image Compressor',
          safeSummary: '200 KB → 80 KB',
          executedAt: DateTime.utc(2026, 12, 18, 10, 4),
        );

        final recentCapped = await repo.getRecentTools();
        expect(recentCapped.map((e) => e.slug), [
          'image-compress',
          'upi-qr-generator',
        ]);

        // Logs capped at 3 newest entries, sanitized against private UPI data.
        final logs = await repo.getExecutionLogs();
        expect(logs, hasLength(3));
        expect(logs.map((e) => e.slug), [
          'image-compress',
          'upi-qr-generator',
          'wifi-qr-generator',
        ]);
        expect(logs[1].safeSummary, 'UPI QR generated');
        expect(logs[1].safeSummary, isNot(contains('merchant@upi')));
        expect(logs[2].status, ToolExecutionLogStatus.failure);

        await repo.clearAll();
        expect(await repo.getRecentTools(), isEmpty);
        expect(await repo.getExecutionLogs(), isEmpty);
      },
    );

    test(
      'SafeHistorySanitizer strips sensitive Wi-Fi, UPI, and Note details',
      () {
        expect(
          SafeHistorySanitizer.sanitizeSuccessSummary(
            slug: 'wifi-qr-generator',
            rawSummary: 'Wi-Fi QR generated (WPA) MySecretPass',
          ),
          'Wi-Fi QR generated (WPA)',
        );
        expect(
          SafeHistorySanitizer.sanitizeSuccessSummary(
            slug: 'digital-notes',
            rawSummary: 'Private secret title',
          ),
          'Local note updated',
        );
      },
    );
  });

  group('DriftNotesRepository', () {
    test(
      'creates, edits, pins/unpins, searches, deletes, and migrates legacy notes',
      () async {
        SharedPreferences.setMockInitialValues({
          SharedPrefsNotesStore.storageKey: jsonEncode([
            {
              'id': 'migrated-1',
              'title': 'Migrated Groceries',
              'content': 'Milk and Tea',
              'updated_at': '2026-12-18T08:00:00Z',
            },
          ]),
        });
        final prefs = await SharedPreferences.getInstance();
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        final migrator = LegacyDataMigrator(db: db, prefs: prefs);
        final repo = DriftNotesRepository(db: db, migrator: migrator);

        // Initial read automatically runs legacy migration.
        final initial = await repo.getNotes();
        expect(initial, hasLength(1));
        expect(initial.single.title, 'Migrated Groceries');

        // Create a newer unpinned note, then pin the older migrated note -> pinned comes first!
        final created = await repo.saveNote(
          title: 'Tax Checklist',
          content: 'GST invoice review',
        );
        await repo.togglePin('migrated-1');

        final sorted = await repo.getNotes();
        expect(sorted.map((n) => n.id), ['migrated-1', created.id]);
        expect(sorted.first.isPinned, isTrue);

        // Edit existing note preserves createdAt and pinned status when null.
        final edited = await repo.saveNote(
          id: 'migrated-1',
          title: 'Migrated Groceries Updated',
          content: 'Milk, Tea, Coffee',
        );
        expect(edited.isPinned, isTrue);
        expect(edited.createdAt, initial.single.createdAt);

        // Case-insensitive search across title & content.
        final searchTitle = await repo.getNotes(query: 'checklist');
        expect(searchTitle.map((n) => n.id), [created.id]);

        final searchBody = await repo.getNotes(query: 'COFFEE');
        expect(searchBody.map((n) => n.id), ['migrated-1']);

        // Unpin restores chronological updatedAt order, and delete removes note.
        await repo.togglePin('migrated-1');
        await repo.deleteNote(created.id);
        final remaining = await repo.getNotes();
        expect(remaining.map((n) => n.id), ['migrated-1']);
        expect(remaining.single.isPinned, isFalse);
      },
    );
  });
}
