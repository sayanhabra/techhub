import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/features/ai_vision_studio/domain/models/vision_history_item.dart';

/// Owner-scoped local history store for AI Vision Studio.
///
/// Uses [SharedPreferences] (no speculative Drift migrations) and performs
/// reference-counted file deletion so shared files referenced by other valid
/// records are never deleted accidentally.
class VisionHistoryStore {
  const VisionHistoryStore(this._prefs);

  final SharedPreferences _prefs;

  String _key(String ownerId) =>
      'ai_vision_history_v1_${ownerId.trim().isEmpty ? 'guest' : ownerId.trim()}';

  String _normalizeOwner(String ownerId) =>
      ownerId.trim().isEmpty ? 'guest' : ownerId.trim();

  String _normalizePath(String path) =>
      File(path).absolute.uri.normalizePath().toFilePath();

  List<VisionHistoryItem> load(String ownerId) {
    final owner = _normalizeOwner(ownerId);
    final raw = _prefs.getString(_key(owner));
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(VisionHistoryItem.fromJson)
          .where((item) => item.id.isNotEmpty && item.ownerUserId == owner)
          .toList(growable: false)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (_) {
      return const [];
    }
  }

  Future<void> _saveAll(String ownerId, List<VisionHistoryItem> items) async {
    final owner = _normalizeOwner(ownerId);
    final filtered = items
        .where((item) => item.ownerUserId == owner)
        .toList(growable: false);
    await _prefs.setString(
      _key(owner),
      jsonEncode(filtered.map((e) => e.toJson()).toList(growable: false)),
    );
  }

  Future<List<VisionHistoryItem>> upsert(
    String ownerId,
    VisionHistoryItem item,
  ) async {
    final owner = _normalizeOwner(ownerId);
    if (item.ownerUserId != owner) {
      throw StateError('Cross-owner Vision history write rejected');
    }
    final current = List<VisionHistoryItem>.from(load(owner));
    final idx = current.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      current[idx] = item;
    } else {
      current.insert(0, item);
    }
    current.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    await _saveAll(owner, current);
    return current;
  }

  Future<List<VisionHistoryItem>> toggleFavorite(
    String ownerId,
    String id,
  ) async {
    final owner = _normalizeOwner(ownerId);
    final current = List<VisionHistoryItem>.from(load(owner));
    final idx = current.indexWhere((e) => e.id == id);
    if (idx < 0) return current;
    current[idx] = current[idx].copyWith(isFavorite: !current[idx].isFavorite);
    await _saveAll(owner, current);
    return current;
  }

  Future<List<VisionHistoryItem>> deleteItem(
    String ownerId,
    String id,
  ) async {
    final owner = _normalizeOwner(ownerId);
    final current = List<VisionHistoryItem>.from(load(owner));
    final idx = current.indexWhere((e) => e.id == id);
    if (idx < 0) return current;

    final removed = current.removeAt(idx);
    await _saveAll(owner, current);
    await _deleteUnreferencedFiles(
      candidates: [removed.thumbnailPath, removed.resultRef],
      remainingRecords: current,
    );
    return current;
  }

  Future<void> clearAll(String ownerId) async {
    final owner = _normalizeOwner(ownerId);
    final existing = load(owner);
    await _prefs.remove(_key(owner));
    await _deleteUnreferencedFiles(
      candidates: [
        for (final item in existing) ...[item.thumbnailPath, item.resultRef],
      ],
      remainingRecords: const [],
    );
  }

  /// Removes cached thumbnail references from disk while preserving text results
  /// and skipping any file still referenced by an image output record.
  Future<int> clearCachedThumbnails(String ownerId) async {
    final owner = _normalizeOwner(ownerId);
    final current = List<VisionHistoryItem>.from(load(owner));
    final candidates = <String?>[];
    final updated = <VisionHistoryItem>[];

    for (final item in current) {
      if (item.thumbnailPath != null && item.thumbnailPath!.isNotEmpty) {
        candidates.add(item.thumbnailPath);
        updated.add(item.copyWith(clearThumbnail: true));
      } else {
        updated.add(item);
      }
    }

    await _saveAll(owner, updated);
    return _deleteUnreferencedFiles(
      candidates: candidates,
      remainingRecords: updated,
    );
  }

  /// Applies [VisionRetentionPolicy] per item type while keeping favorites
  /// unless the user explicitly deletes them.
  Future<List<VisionHistoryItem>> pruneExpired(
    String ownerId, {
    DateTime? now,
  }) async {
    final owner = _normalizeOwner(ownerId);
    final timestamp = (now ?? DateTime.now()).toUtc();
    final current = load(owner);
    final kept = <VisionHistoryItem>[];
    final expiredCandidates = <String?>[];

    for (final item in current) {
      if (!item.isFavorite && item.isExpired(timestamp)) {
        expiredCandidates.add(item.thumbnailPath);
        expiredCandidates.add(item.resultRef);
      } else {
        kept.add(item);
      }
    }

    if (kept.length != current.length) {
      await _saveAll(owner, kept);
      await _deleteUnreferencedFiles(
        candidates: expiredCandidates,
        remainingRecords: kept,
      );
    }
    return kept;
  }

  /// Collects all active normalized file paths still referenced by [records].
  Set<String> _activeRefs(List<VisionHistoryItem> records) {
    final refs = <String>{};
    for (final item in records) {
      if (item.thumbnailPath != null && item.thumbnailPath!.isNotEmpty) {
        refs.add(_normalizePath(item.thumbnailPath!));
      }
      if (item.resultRef != null && item.resultRef!.isNotEmpty) {
        refs.add(_normalizePath(item.resultRef!));
      }
    }
    return refs;
  }

  /// Deletes candidate files safely only when unreferenced by any remaining record.
  Future<int> _deleteUnreferencedFiles({
    required List<String?> candidates,
    required List<VisionHistoryItem> remainingRecords,
  }) async {
    final active = _activeRefs(remainingRecords);
    final uniquePaths = <String>{};
    for (final raw in candidates) {
      if (raw != null && raw.trim().isNotEmpty) {
        uniquePaths.add(_normalizePath(raw));
      }
    }

    var deleted = 0;
    for (final path in uniquePaths) {
      if (active.contains(path)) continue;
      try {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
          deleted++;
        }
      } catch (_) {
        // Non-fatal: file may already be cleaned up by the OS cache manager.
      }
    }
    return deleted;
  }
}
