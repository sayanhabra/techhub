import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:techhub_app/core/storage/app_database.dart';
import 'package:techhub_app/features/guides/domain/entities/guide_entity.dart';

/// Drift-backed offline cache, bookmarks, and step reading progress store
/// for Recovery Guides, keeping user bookmarks/progress isolated per account.
class GuidesLocalDataSource {
  GuidesLocalDataSource(this._db, {String Function()? readOwnerUserId})
    : _readOwnerUserId = readOwnerUserId ?? _defaultOwner;

  static String _defaultOwner() => guestOwnerUserId;

  final AppDatabase _db;
  final String Function() _readOwnerUserId;

  String get _ownerUserId {
    final raw = _readOwnerUserId().trim();
    return raw.isEmpty ? guestOwnerUserId : raw;
  }

  Future<void> upsertGuidesAndReconcile(
    List<GuideEntity> guides, {
    GuidePlatform? scopedPlatform,
  }) async {
    final now = DateTime.now().toUtc();
    final incomingSlugs = {for (final g in guides) g.slug};

    await _db.transaction(() async {
      for (final guide in guides) {
        await _db
            .into(_db.cachedGuides)
            .insert(_toCompanion(guide, now), mode: InsertMode.insertOrReplace);
      }

      // Remove deleted/unpublished guides cleanly for the fetched scope.
      final existingQuery = _db.select(_db.cachedGuides);
      if (scopedPlatform != null) {
        existingQuery.where((t) => t.platform.equals(scopedPlatform.name));
      }
      final existingRows = await existingQuery.get();
      final staleSlugs = existingRows
          .map((e) => e.slug)
          .where((slug) => !incomingSlugs.contains(slug))
          .toList(growable: false);
      if (staleSlugs.isNotEmpty) {
        await (_db.delete(
          _db.cachedGuides,
        )..where((t) => t.slug.isIn(staleSlugs))).go();
      }
    });
  }

  Future<void> upsertSingleGuide(GuideEntity guide) async {
    final now = DateTime.now().toUtc();
    await _db
        .into(_db.cachedGuides)
        .insert(_toCompanion(guide, now), mode: InsertMode.insertOrReplace);
  }

  Future<void> deleteCachedGuideBySlug(String slug) async {
    await (_db.delete(
      _db.cachedGuides,
    )..where((t) => t.slug.equals(slug))).go();
  }

  Future<List<GuideEntity>> getCachedGuides({
    GuidePlatform? platform,
    String query = '',
  }) async {
    final rows = await _buildCachedQuery(
      platform: platform,
      query: query,
    ).get();
    return rows.map(_mapGuide).toList(growable: false);
  }

  Stream<List<GuideEntity>> watchCachedGuides({
    GuidePlatform? platform,
    String query = '',
  }) {
    return _buildCachedQuery(
      platform: platform,
      query: query,
    ).watch().map((rows) => rows.map(_mapGuide).toList(growable: false));
  }

  Future<GuideEntity?> getCachedGuideBySlug(String slug) async {
    final row = await (_db.select(
      _db.cachedGuides,
    )..where((t) => t.slug.equals(slug))).getSingleOrNull();
    return row == null ? null : _mapGuide(row);
  }

  Stream<Set<String>> watchBookmarkedSlugs() {
    final owner = _ownerUserId;
    final query = _db.select(_db.guideBookmarks)
      ..where((t) => t.ownerUserId.equals(owner));
    return query.watch().map((rows) => {for (final r in rows) r.slug});
  }

  Future<bool> toggleBookmark(GuideEntity guide) async {
    final owner = _ownerUserId;
    return _db.transaction(() async {
      final existing =
          await (_db.select(_db.guideBookmarks)..where(
                (t) => t.ownerUserId.equals(owner) & t.slug.equals(guide.slug),
              ))
              .getSingleOrNull();
      if (existing != null) {
        await (_db.delete(_db.guideBookmarks)..where(
              (t) => t.ownerUserId.equals(owner) & t.slug.equals(guide.slug),
            ))
            .go();
        return false;
      }
      await _db
          .into(_db.guideBookmarks)
          .insert(
            GuideBookmarksCompanion.insert(
              ownerUserId: Value(owner),
              slug: guide.slug,
              titleSnapshot: guide.title,
              platform: guide.platform.name,
              createdAt: DateTime.now().toUtc(),
            ),
            mode: InsertMode.insertOrReplace,
          );
      return true;
    });
  }

  Stream<Set<int>> watchCompletedSteps(String slug) {
    final owner = _ownerUserId;
    final query = _db.select(_db.guideReadingStates)
      ..where((t) => t.ownerUserId.equals(owner) & t.slug.equals(slug));
    return query.watchSingleOrNull().map(
      (row) => row == null ? <int>{} : _decodeSteps(row.completedStepsJson),
    );
  }

  Future<Set<int>> toggleStepCompleted(String slug, int stepNumber) {
    final owner = _ownerUserId;
    return _db.transaction(() async {
      final existing =
          await (_db.select(_db.guideReadingStates)..where(
                (t) => t.ownerUserId.equals(owner) & t.slug.equals(slug),
              ))
              .getSingleOrNull();
      final next = existing == null
          ? <int>{}
          : Set<int>.from(_decodeSteps(existing.completedStepsJson));
      if (!next.remove(stepNumber)) {
        next.add(stepNumber);
      }
      final sorted = next.toList()..sort();
      await _db
          .into(_db.guideReadingStates)
          .insert(
            GuideReadingStatesCompanion.insert(
              ownerUserId: Value(owner),
              slug: slug,
              completedStepsJson: Value(jsonEncode(sorted)),
              updatedAt: DateTime.now().toUtc(),
            ),
            mode: InsertMode.insertOrReplace,
          );
      return Set<int>.unmodifiable(next);
    });
  }

  SimpleSelectStatement<$CachedGuidesTable, CachedGuide> _buildCachedQuery({
    GuidePlatform? platform,
    required String query,
  }) {
    final trimmed = query.trim().toLowerCase();
    final stmt = _db.select(_db.cachedGuides)
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.title),
      ]);
    if (platform != null) {
      stmt.where((t) => t.platform.equals(platform.name));
    }
    if (trimmed.isNotEmpty) {
      stmt.where(
        (t) =>
            t.title.lower().contains(trimmed) |
            t.summary.lower().contains(trimmed) |
            t.platform.lower().contains(trimmed),
      );
    }
    return stmt;
  }

  CachedGuidesCompanion _toCompanion(GuideEntity guide, DateTime cachedAt) {
    return CachedGuidesCompanion.insert(
      slug: guide.slug,
      serverId: guide.id,
      platform: guide.platform.name,
      title: guide.title,
      summary: guide.summary,
      disclaimer: guide.disclaimer,
      stepsJson: jsonEncode(
        guide.steps.map((s) => s.toJson()).toList(growable: false),
      ),
      androidMinSdk: Value(guide.androidMinSdk),
      sortOrder: Value(guide.sortOrder),
      serverUpdatedAt: guide.updatedAt.toUtc(),
      cachedAt: cachedAt.toUtc(),
    );
  }

  GuideEntity _mapGuide(CachedGuide row) {
    final decodedSteps = <GuideStepEntity>[];
    try {
      final list = jsonDecode(row.stepsJson);
      if (list is List) {
        for (final item in list.whereType<Map>()) {
          decodedSteps.add(
            GuideStepEntity.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    } catch (_) {
      // Fall back to empty steps safely if corrupted JSON is encountered.
    }
    decodedSteps.sort((a, b) => a.stepNumber.compareTo(b.stepNumber));

    return GuideEntity(
      id: row.serverId,
      slug: row.slug,
      platform: GuidePlatform.fromApi(row.platform),
      title: row.title,
      summary: row.summary,
      disclaimer: row.disclaimer,
      steps: List<GuideStepEntity>.unmodifiable(decodedSteps),
      androidMinSdk: row.androidMinSdk,
      sortOrder: row.sortOrder,
      updatedAt: row.serverUpdatedAt,
      cachedAt: row.cachedAt,
    );
  }

  Set<int> _decodeSteps(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <int>{};
      return decoded.whereType<num>().map((e) => e.toInt()).toSet();
    } catch (_) {
      return <int>{};
    }
  }
}
