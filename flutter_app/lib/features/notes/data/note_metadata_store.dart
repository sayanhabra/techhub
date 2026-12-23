import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/core/storage/app_database.dart'
    show guestOwnerUserId;
import 'package:techhub_app/features/notes/domain/note_metadata.dart';

/// Persists per-note organizational metadata (`isFavorite`, `category`, `tags`)
/// scoped per user without modifying cloud sync schema contracts.
class NoteMetadataStore {
  NoteMetadataStore({this._prefs, String Function()? readOwnerUserId})
    : _readOwnerUserId = readOwnerUserId ?? _defaultOwner;

  static const String _keyPrefix = 'techhub_note_metadata_v1_';
  static String _defaultOwner() => guestOwnerUserId;

  final SharedPreferences? _prefs;
  final String Function() _readOwnerUserId;
  final Map<String, Map<String, NoteMetadata>> _memoryFallback = {};

  String get _ownerKey {
    final raw = _readOwnerUserId().trim();
    return raw.isEmpty ? guestOwnerUserId : raw;
  }

  Future<Map<String, NoteMetadata>> loadAll() async {
    final owner = _ownerKey;
    final prefs = _prefs;
    if (prefs == null) {
      return Map<String, NoteMetadata>.from(_memoryFallback[owner] ?? const {});
    }
    final raw = prefs.getString('$_keyPrefix$owner');
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const {};
      final result = <String, NoteMetadata>{};
      decoded.forEach((key, value) {
        if (key is String && value is Map) {
          result[key] = NoteMetadata.fromJson(Map<String, dynamic>.from(value));
        }
      });
      return result;
    } catch (_) {
      return const {};
    }
  }

  Future<NoteMetadata> getForNote(String noteId) async {
    final all = await loadAll();
    return all[noteId] ?? const NoteMetadata();
  }

  Future<void> saveForNote(String noteId, NoteMetadata metadata) async {
    final owner = _ownerKey;
    final all = Map<String, NoteMetadata>.from(await loadAll());
    all[noteId] = metadata;
    await _persistAll(owner, all);
  }

  Future<void> deleteForNote(String noteId) async {
    final owner = _ownerKey;
    final all = Map<String, NoteMetadata>.from(await loadAll());
    if (all.remove(noteId) != null) {
      await _persistAll(owner, all);
    }
  }

  Future<void> _persistAll(String owner, Map<String, NoteMetadata> map) async {
    final prefs = _prefs;
    if (prefs == null) {
      _memoryFallback[owner] = map;
      return;
    }
    final jsonMap = <String, dynamic>{};
    map.forEach((key, value) {
      jsonMap[key] = value.toJson();
    });
    await prefs.setString('$_keyPrefix$owner', jsonEncode(jsonMap));
  }
}
