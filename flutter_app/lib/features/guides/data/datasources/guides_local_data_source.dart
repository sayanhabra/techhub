import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:techhub_app/core/storage/app_database.dart';
import 'package:techhub_app/features/guides/domain/entities/guide_entity.dart';

/// Drift-backed offline cache, bookmarks, and step reading progress store
/// for Recovery Guides, keeping user bookmarks/progress isolated per account
/// and caching localized guide payloads per `(slug, actualLanguage)`.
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
    String? scopedCategorySlug,
    bool allowStaleReconcile = true,
  }) async {
    final now = DateTime.now().toUtc();
    final incomingSlugs = {for (final g in guides) g.slug};

    await _db.transaction(() async {
      for (final guide in guides) {
        await _db
            .into(_db.cachedGuides)
            .insert(_toCompanion(guide, now), mode: InsertMode.insertOrReplace);
      }

      if (!allowStaleReconcile) return;

      // Remove deleted/unpublished guides cleanly for the fetched scope.
      final existingQuery = _db.select(_db.cachedGuides);
      if (scopedPlatform != null) {
        existingQuery.where((t) => t.platform.equals(scopedPlatform.apiValue));
      }
      if (scopedCategorySlug != null && scopedCategorySlug.isNotEmpty) {
        existingQuery.where((t) => t.categorySlug.equals(scopedCategorySlug));
      }
      final existingRows = await existingQuery.get();
      final staleSlugs = existingRows
          .map((e) => e.slug)
          .where((slug) => !incomingSlugs.contains(slug))
          .toSet()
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
    String? categorySlug,
    String languageCode = 'en',
    String query = '',
    bool? featured,
  }) async {
    final rows = await _buildCachedQuery(
      platform: platform,
      categorySlug: categorySlug,
      featured: featured,
      query: query,
    ).get();
    return _deduplicateByPreferredLanguage(rows, languageCode);
  }

  Stream<List<GuideEntity>> watchCachedGuides({
    GuidePlatform? platform,
    String? categorySlug,
    String languageCode = 'en',
    String query = '',
  }) {
    return _buildCachedQuery(
      platform: platform,
      categorySlug: categorySlug,
      query: query,
    ).watch().map(
      (rows) => _deduplicateByPreferredLanguage(rows, languageCode),
    );
  }

  Future<GuideEntity?> getCachedGuideBySlug(
    String slug, {
    String languageCode = 'en',
  }) async {
    final rows = await (_db.select(
      _db.cachedGuides,
    )..where((t) => t.slug.equals(slug))).get();
    if (rows.isEmpty) return null;
    final exact = rows.where((r) => r.actualLanguage == languageCode).toList();
    if (exact.isNotEmpty) {
      return _mapGuide(exact.first, requestedLanguage: languageCode);
    }
    final english = rows.where((r) => r.actualLanguage == 'en').toList();
    final chosen = english.isNotEmpty ? english.first : rows.first;
    return _mapGuide(chosen, requestedLanguage: languageCode);
  }

  Future<List<GuideCategoryEntity>> getCachedCategories({
    String languageCode = 'en',
  }) async {
    final guides = await getCachedGuides(languageCode: languageCode);
    final counts = <String, (String, int)>{};
    for (final g in guides) {
      final prev = counts[g.categorySlug];
      if (prev == null) {
        counts[g.categorySlug] = (g.categoryName, 1);
      } else {
        counts[g.categorySlug] = (prev.$1, prev.$2 + 1);
      }
    }
    return counts.entries
        .map(
          (e) => GuideCategoryEntity(
            slug: e.key,
            name: e.value.$1,
            guideCount: e.value.$2,
          ),
        )
        .toList(growable: false);
  }

  Stream<Set<String>> watchBookmarkedSlugs() {
    final owner = _ownerUserId;
    final query = _db.select(_db.guideBookmarks)
      ..where((t) => t.ownerUserId.equals(owner));
    return query.watch().map((rows) => {for (final r in rows) r.slug});
  }

  Future<void> replaceRemoteBookmarks(Set<String> slugs) async {
    final owner = _ownerUserId;
    if (owner == guestOwnerUserId) return;
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      for (final slug in slugs) {
        await _db
            .into(_db.guideBookmarks)
            .insert(
              GuideBookmarksCompanion.insert(
                ownerUserId: Value(owner),
                slug: slug,
                titleSnapshot: slug,
                platform: 'android',
                createdAt: now,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
    });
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
              platform: guide.platform.apiValue,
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

  Future<void> upsertRemoteReadingProgress(
    String slug,
    List<int> completedSteps,
  ) async {
    final owner = _ownerUserId;
    if (owner == guestOwnerUserId) return;
    await _db.transaction(() async {
      final existing =
          await (_db.select(_db.guideReadingStates)..where(
                (t) => t.ownerUserId.equals(owner) & t.slug.equals(slug),
              ))
              .getSingleOrNull();
      final merged = <int>{
        if (existing != null) ..._decodeSteps(existing.completedStepsJson),
        ...completedSteps,
      }.toList()..sort();
      await _db
          .into(_db.guideReadingStates)
          .insert(
            GuideReadingStatesCompanion.insert(
              ownerUserId: Value(owner),
              slug: slug,
              completedStepsJson: Value(jsonEncode(merged)),
              updatedAt: DateTime.now().toUtc(),
            ),
            mode: InsertMode.insertOrReplace,
          );
    });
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
    String? categorySlug,
    bool? featured,
    required String query,
  }) {
    final trimmed = query.trim().toLowerCase();
    final stmt = _db.select(_db.cachedGuides)
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.title),
      ]);
    if (platform != null) {
      stmt.where((t) => t.platform.equals(platform.apiValue));
    }
    if (categorySlug != null && categorySlug.isNotEmpty) {
      stmt.where((t) => t.categorySlug.equals(categorySlug));
    }
    if (featured != null) {
      stmt.where((t) => t.isFeatured.equals(featured));
    }
    if (trimmed.isNotEmpty) {
      stmt.where(
        (t) =>
            t.title.lower().contains(trimmed) |
            t.summary.lower().contains(trimmed) |
            t.categoryName.lower().contains(trimmed) |
            t.platform.lower().contains(trimmed),
      );
    }
    return stmt;
  }

  List<GuideEntity> _deduplicateByPreferredLanguage(
    List<CachedGuide> rows,
    String preferredLanguage,
  ) {
    final chosen = <String, CachedGuide>{};
    for (final row in rows) {
      final existing = chosen[row.slug];
      if (existing == null) {
        chosen[row.slug] = row;
      } else if (row.actualLanguage == preferredLanguage) {
        chosen[row.slug] = row;
      } else if (existing.actualLanguage != preferredLanguage &&
          row.actualLanguage == 'en') {
        chosen[row.slug] = row;
      }
    }
    return chosen.values
        .map((r) => _mapGuide(r, requestedLanguage: preferredLanguage))
        .toList(growable: false);
  }

  CachedGuidesCompanion _toCompanion(GuideEntity guide, DateTime cachedAt) {
    return CachedGuidesCompanion.insert(
      slug: guide.slug,
      serverId: guide.id,
      platform: guide.platform.apiValue,
      categorySlug: Value(guide.categorySlug),
      categoryName: Value(guide.categoryName),
      title: guide.title,
      summary: guide.summary,
      disclaimer: guide.disclaimer,
      difficulty: Value(guide.difficulty.name),
      estimatedReadMinutes: Value(guide.estimatedReadMinutes),
      isFeatured: Value(guide.isFeatured),
      coverImageRef: Value(guide.coverImageRef),
      stepsJson: jsonEncode(
        guide.steps.map((s) => s.toJson()).toList(growable: false),
      ),
      warningsJson: Value(jsonEncode(guide.warnings)),
      prerequisitesJson: Value(jsonEncode(guide.prerequisites)),
      relatedSlugsJson: Value(jsonEncode(guide.relatedSlugs)),
      androidMinSdk: Value(guide.androidMinSdk),
      sortOrder: Value(guide.sortOrder),
      requestedLanguage: Value(guide.requestedLanguage),
      actualLanguage: Value(guide.actualLanguage),
      isFallbackLanguage: Value(guide.isFallbackLanguage),
      serverUpdatedAt: guide.updatedAt.toUtc(),
      cachedAt: cachedAt.toUtc(),
    );
  }

  GuideEntity _mapGuide(CachedGuide row, {required String requestedLanguage}) {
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
    } catch (_) {}
    decodedSteps.sort((a, b) => a.stepNumber.compareTo(b.stepNumber));

    return GuideEntity(
      id: row.serverId,
      slug: row.slug,
      platform: GuidePlatform.fromApi(row.platform),
      categorySlug: row.categorySlug,
      categoryName: row.categoryName,
      title: row.title,
      summary: row.summary,
      disclaimer: row.disclaimer,
      difficulty: GuideDifficulty.fromApi(row.difficulty),
      estimatedReadMinutes: row.estimatedReadMinutes,
      isFeatured: row.isFeatured,
      coverImageRef: row.coverImageRef,
      steps: List<GuideStepEntity>.unmodifiable(decodedSteps),
      warnings: _decodeStringList(row.warningsJson),
      prerequisites: _decodeStringList(row.prerequisitesJson),
      relatedSlugs: _decodeStringList(row.relatedSlugsJson),
      androidMinSdk: row.androidMinSdk,
      sortOrder: row.sortOrder,
      requestedLanguage: requestedLanguage,
      actualLanguage: row.actualLanguage,
      isFallbackLanguage: row.actualLanguage != requestedLanguage,
      updatedAt: row.serverUpdatedAt,
      cachedAt: row.cachedAt,
    );
  }

  List<String> _decodeStringList(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const <String>[];
      return List<String>.unmodifiable(decoded.map((e) => e.toString()));
    } catch (_) {
      return const <String>[];
    }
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
