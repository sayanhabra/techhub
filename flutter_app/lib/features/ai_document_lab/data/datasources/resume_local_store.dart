import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/resume_entities.dart';

/// Local-first resume draft storage backed by [SharedPreferences].
///
/// Scoped per [ownerUserId] (or `guest`). Never uploads drafts automatically.
/// Structured so it can swap transparently onto an additive Drift table once
/// `build_runner` regeneration is run.
class ResumeLocalStore {
  const ResumeLocalStore(this._prefs);

  final SharedPreferences _prefs;

  String _storageKey(String ownerUserId) =>
      'ai_doc_resume_drafts_v1_${ownerUserId.isEmpty ? 'guest' : ownerUserId}';

  List<ResumeDraft> loadDrafts(String ownerUserId) {
    final raw = _prefs.getString(_storageKey(ownerUserId));
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final drafts = decoded
          .whereType<Map<String, dynamic>>()
          .map(ResumeDraft.fromJson)
          .where((d) => d.id.isNotEmpty)
          .toList();
      drafts.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return drafts;
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveAll(String ownerUserId, List<ResumeDraft> drafts) async {
    final encoded = jsonEncode(drafts.map((d) => d.toJson()).toList());
    await _prefs.setString(_storageKey(ownerUserId), encoded);
  }
}
