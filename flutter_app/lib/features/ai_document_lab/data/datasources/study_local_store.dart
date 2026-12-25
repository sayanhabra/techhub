import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/study_tools_entities.dart';

/// Local-first study notes & flashcard decks store backed by [SharedPreferences].
///
/// Scoped per `ownerUserId` (or `guest`). Designed to swap cleanly onto
/// additive Drift tables (`StudyNotes`, `FlashcardDecks`, `Flashcards`, etc.)
/// once `build_runner` regeneration is permitted.
class StudyLocalStore {
  const StudyLocalStore(this._prefs);

  final SharedPreferences _prefs;

  String _notesKey(String ownerId) =>
      'ai_doc_study_notes_v1_${ownerId.isEmpty ? 'guest' : ownerId}';
  String _decksKey(String ownerId) =>
      'ai_doc_flashcard_decks_v1_${ownerId.isEmpty ? 'guest' : ownerId}';

  List<SavedStudyNote> loadNotes(String ownerId) {
    final raw = _prefs.getString(_notesKey(ownerId));
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(SavedStudyNote.fromJson)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveNotes(String ownerId, List<SavedStudyNote> notes) async {
    await _prefs.setString(
      _notesKey(ownerId),
      jsonEncode(notes.map((n) => n.toJson()).toList()),
    );
  }

  List<FlashcardDeck> loadDecks(String ownerId) {
    final raw = _prefs.getString(_decksKey(ownerId));
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(FlashcardDeck.fromJson)
          .where((d) => d.id.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveDecks(String ownerId, List<FlashcardDeck> decks) async {
    await _prefs.setString(
      _decksKey(ownerId),
      jsonEncode(decks.map((d) => d.toJson()).toList()),
    );
  }
}

final studyLocalStoreProvider = Provider<StudyLocalStore>((ref) {
  return StudyLocalStore(ref.watch(sharedPreferencesProvider));
});
