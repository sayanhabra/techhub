import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/core/storage/app_database.dart' hide LocalNote;
import 'package:techhub_app/features/tools/data/local_history_store.dart';
import 'package:techhub_app/features/tools/data/local_notes_store.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';

/// Result of the one-time, non-destructive migration from Phase 7
/// [SharedPreferences] JSON lists into the Drift SQLite database.
@immutable
class LegacyMigrationReport {
  const LegacyMigrationReport({
    required this.notesMigrated,
    required this.recentToolsMigrated,
    required this.alreadyMigrated,
    this.failed = false,
  });

  final int notesMigrated;
  final int recentToolsMigrated;
  final bool alreadyMigrated;
  final bool failed;
}

/// Safely migrates existing Phase 7 notes and recently used records from
/// [SharedPreferences] into [AppDatabase] without deleting legacy keys.
class LegacyDataMigrator {
  LegacyDataMigrator({required this._db, required this._prefs});

  static const String migratedFlagKey = 'techhub_drift_legacy_migrated_v1';

  final AppDatabase _db;
  final SharedPreferences _prefs;
  Future<LegacyMigrationReport>? _inFlight;

  Future<LegacyMigrationReport> migrateIfNeeded() {
    if (_prefs.getBool(migratedFlagKey) == true) {
      return Future.value(
        const LegacyMigrationReport(
          notesMigrated: 0,
          recentToolsMigrated: 0,
          alreadyMigrated: true,
        ),
      );
    }
    return _inFlight ??= _runMigration();
  }

  Future<LegacyMigrationReport> _runMigration() async {
    try {
      final legacyNotes = _readLegacyNotes();
      final legacyHistory = _readLegacyHistory();

      var notesInserted = 0;
      var historyInserted = 0;

      await _db.transaction(() async {
        for (var i = 0; i < legacyNotes.length; i++) {
          final note = legacyNotes[i];
          final safeId = note.id.trim().isNotEmpty
              ? note.id.trim()
              : 'migrated-note-${note.updatedAt.microsecondsSinceEpoch}-$i';
          if (note.title.trim().isEmpty && note.content.trim().isEmpty) {
            continue;
          }
          await _db
              .into(_db.localNotes)
              .insert(
                LocalNotesCompanion.insert(
                  id: safeId,
                  title: note.title.trim().isEmpty
                      ? 'Untitled Note'
                      : note.title.trim(),
                  content: note.content,
                  isPinned: const Value(false),
                  createdAt: note.updatedAt,
                  updatedAt: note.updatedAt,
                ),
                mode: InsertMode.insertOrIgnore,
              );
          notesInserted++;
        }

        for (final record in legacyHistory) {
          final slug = record.slug.trim();
          if (slug.isEmpty) continue;
          await _db
              .into(_db.recentTools)
              .insert(
                RecentToolsCompanion.insert(
                  slug: slug,
                  toolName: record.toolName.trim().isEmpty
                      ? slug
                      : record.toolName.trim(),
                  lastSummary: Value(record.summary),
                  lastUsedAt: record.executedAt,
                  executionCount: const Value(1),
                ),
                mode: InsertMode.insertOrIgnore,
              );
          historyInserted++;
        }
      });

      await _prefs.setBool(migratedFlagKey, true);
      return LegacyMigrationReport(
        notesMigrated: notesInserted,
        recentToolsMigrated: historyInserted,
        alreadyMigrated: false,
      );
    } catch (error) {
      debugPrint('LegacyDataMigrator failed: ${error.runtimeType}');
      return const LegacyMigrationReport(
        notesMigrated: 0,
        recentToolsMigrated: 0,
        alreadyMigrated: false,
        failed: true,
      );
    } finally {
      _inFlight = null;
    }
  }

  List<LocalNote> _readLegacyNotes() {
    final raw = _prefs.getString(SharedPrefsNotesStore.storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((item) => LocalNote.fromJson(Map<String, dynamic>.from(item)))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  List<LocalExecutionRecord> _readLegacyHistory() {
    final raw = _prefs.getString(LocalHistoryController.storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map(
            (item) =>
                LocalExecutionRecord.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }
}
