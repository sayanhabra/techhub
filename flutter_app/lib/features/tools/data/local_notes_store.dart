import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/features/notes/domain/notes_repository.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';

/// Abstraction over local device-only note persistence for testability.
abstract interface class LocalNotesStore {
  Future<List<LocalNote>> loadNotes();

  Future<void> saveNotes(List<LocalNote> notes);
}

/// Adapter backing [LocalNotesStore] with the Drift [NotesRepository].
class DriftLocalNotesStore implements LocalNotesStore {
  const DriftLocalNotesStore(this._repository);

  final NotesRepository _repository;

  @override
  Future<List<LocalNote>> loadNotes() async {
    final items = await _repository.getNotes();
    return items
        .map(
          (n) => LocalNote(
            id: n.id,
            title: n.title,
            content: n.content,
            isPinned: n.isPinned,
            createdAt: n.createdAt,
            updatedAt: n.updatedAt,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<void> saveNotes(List<LocalNote> notes) async {
    for (final note in notes) {
      await _repository.saveNote(
        id: note.id,
        title: note.title,
        content: note.content,
        isPinned: note.isPinned,
      );
    }
  }
}

/// Legacy Phase 7 note store backed by [SharedPreferences].
///
/// Retained solely for one-time non-destructive migration via [LegacyDataMigrator]
/// and backwards-compatible unit tests.
class SharedPrefsNotesStore implements LocalNotesStore {
  const SharedPrefsNotesStore(this._prefs);

  static const String storageKey = 'techhub_local_digital_notes_v1';

  final SharedPreferences _prefs;

  @override
  Future<List<LocalNote>> loadNotes() async {
    final raw = _prefs.getString(storageKey);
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

  @override
  Future<void> saveNotes(List<LocalNote> notes) async {
    final encoded = jsonEncode(notes.map((n) => n.toJson()).toList());
    await _prefs.setString(storageKey, encoded);
  }
}
