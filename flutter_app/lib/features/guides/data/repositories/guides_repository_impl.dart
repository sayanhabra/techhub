import 'package:dio/dio.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/features/guides/data/datasources/guides_api.dart';
import 'package:techhub_app/features/guides/data/datasources/guides_local_data_source.dart';
import 'package:techhub_app/features/guides/data/models/guides_models.dart';
import 'package:techhub_app/features/guides/domain/entities/guide_entity.dart';
import 'package:techhub_app/features/guides/domain/repositories/guides_repository.dart';

/// Offline-first [GuidesRepository] combining FastAPI `/api/v1/guides`
/// with language-aware Drift SQLite caching and optional authenticated bookmark/progress sync.
class GuidesRepositoryImpl implements GuidesRepository {
  const GuidesRepositoryImpl({
    required this._api,
    required this._local,
    this._isAuthenticated,
  });

  final GuidesApi _api;
  final GuidesLocalDataSource _local;
  final bool Function()? _isAuthenticated;

  @override
  Future<GuidesFetchResult> fetchGuides({
    GuidePlatform? platform,
    String? categorySlug,
    String? query,
    bool? featured,
    String? difficulty,
    String languageCode = 'en',
    String sort = 'order',
    int limit = 20,
    int offset = 0,
    CancelToken? cancelToken,
  }) async {
    final cleanQuery = query?.trim();
    try {
      final requestLimit = limit + 1;
      final dtos = await _api.getGuides(
        platform: platform?.apiValue,
        category: categorySlug,
        q: (cleanQuery != null && cleanQuery.isNotEmpty) ? cleanQuery : null,
        featured: featured,
        difficulty: difficulty,
        lang: languageCode,
        sort: sort,
        limit: requestLimit,
        offset: offset,
        cancelToken: cancelToken,
      );

      final hasMore = dtos.length > limit;
      final pageDtos = hasMore
          ? dtos.take(limit).toList(growable: false)
          : dtos;

      final now = DateTime.now().toUtc();
      final entities = pageDtos
          .map((dto) => GuideEntity.fromDto(dto, cachedAt: now))
          .toList(growable: false);

      final isUnpaginatedFirstPage =
          offset == 0 &&
          !hasMore &&
          (cleanQuery == null || cleanQuery.isEmpty) &&
          featured == null &&
          difficulty == null;

      await _local.upsertGuidesAndReconcile(
        entities,
        scopedPlatform: platform,
        scopedCategorySlug: categorySlug,
        allowStaleReconcile: isUnpaginatedFirstPage,
      );

      return GuidesFetchResult(
        guides: entities,
        isFromCache: false,
        total: hasMore ? null : offset + entities.length,
        hasMore: hasMore,
        lastUpdatedAt: now,
      );
    } on DioException catch (error) {
      final apiError = ApiException.fromObject(error);
      if (apiError.type == ApiExceptionType.cancelled) {
        throw apiError;
      }
      return _offlineFallback(
        apiError,
        platform: platform,
        categorySlug: categorySlug,
        languageCode: languageCode,
        query: cleanQuery ?? '',
        featured: featured,
      );
    } on ApiException catch (apiError) {
      if (apiError.type == ApiExceptionType.cancelled) {
        rethrow;
      }
      return _offlineFallback(
        apiError,
        platform: platform,
        categorySlug: categorySlug,
        languageCode: languageCode,
        query: cleanQuery ?? '',
        featured: featured,
      );
    }
  }

  Future<GuidesFetchResult> _offlineFallback(
    ApiException apiError, {
    GuidePlatform? platform,
    String? categorySlug,
    required String languageCode,
    required String query,
    bool? featured,
  }) async {
    final cached = await _local.getCachedGuides(
      platform: platform,
      categorySlug: categorySlug,
      languageCode: languageCode,
      query: query,
      featured: featured,
    );
    if (cached.isNotEmpty) {
      DateTime? latestCacheTime;
      for (final g in cached) {
        if (g.cachedAt != null &&
            (latestCacheTime == null || g.cachedAt!.isAfter(latestCacheTime))) {
          latestCacheTime = g.cachedAt;
        }
      }
      return GuidesFetchResult(
        guides: cached,
        isFromCache: true,
        total: cached.length,
        hasMore: false,
        lastUpdatedAt: latestCacheTime,
        errorMessage: apiError.message,
      );
    }
    throw apiError;
  }

  @override
  Future<List<GuideCategoryEntity>> fetchCategories({
    String languageCode = 'en',
    CancelToken? cancelToken,
  }) async {
    try {
      final dtos = await _api.getCategories(
        lang: languageCode,
        cancelToken: cancelToken,
      );
      return dtos.map(GuideCategoryEntity.fromDto).toList(growable: false);
    } on DioException catch (error) {
      final apiError = ApiException.fromObject(error);
      if (apiError.type == ApiExceptionType.cancelled) rethrow;
      return _local.getCachedCategories(languageCode: languageCode);
    } on TypeError {
      return _local.getCachedCategories(languageCode: languageCode);
    }
  }

  @override
  Future<GuideDetailFetchResult?> fetchGuideBySlug(
    String slug, {
    String languageCode = 'en',
    CancelToken? cancelToken,
  }) async {
    try {
      final dto = await _api.getGuideBySlug(
        slug,
        lang: languageCode,
        cancelToken: cancelToken,
      );
      final now = DateTime.now().toUtc();
      final entity = GuideEntity.fromDto(dto, cachedAt: now);
      await _local.upsertSingleGuide(entity);
      return GuideDetailFetchResult(guide: entity, isFromCache: false);
    } on DioException catch (error) {
      final apiError = ApiException.fromObject(error);
      if (apiError.type == ApiExceptionType.cancelled) {
        throw apiError;
      }
      if (apiError.statusCode == 404 ||
          apiError.type == ApiExceptionType.notFound) {
        await _local.deleteCachedGuideBySlug(slug);
        return null;
      }
      final cached = await _local.getCachedGuideBySlug(
        slug,
        languageCode: languageCode,
      );
      if (cached != null) {
        return GuideDetailFetchResult(guide: cached, isFromCache: true);
      }
      throw apiError;
    } on ApiException catch (apiError) {
      if (apiError.type == ApiExceptionType.cancelled) {
        rethrow;
      }
      if (apiError.statusCode == 404 ||
          apiError.type == ApiExceptionType.notFound) {
        await _local.deleteCachedGuideBySlug(slug);
        return null;
      }
      final cached = await _local.getCachedGuideBySlug(
        slug,
        languageCode: languageCode,
      );
      if (cached != null) {
        return GuideDetailFetchResult(guide: cached, isFromCache: true);
      }
      rethrow;
    }
  }

  @override
  Stream<List<GuideEntity>> watchCachedGuides({
    GuidePlatform? platform,
    String? categorySlug,
    String languageCode = 'en',
    String query = '',
  }) {
    return _local.watchCachedGuides(
      platform: platform,
      categorySlug: categorySlug,
      languageCode: languageCode,
      query: query,
    );
  }

  @override
  Stream<Set<String>> watchBookmarkedSlugs() => _local.watchBookmarkedSlugs();

  @override
  Future<bool> toggleBookmark(GuideEntity guide) async {
    final added = await _local.toggleBookmark(guide);
    if (_isAuthenticated?.call() == true) {
      try {
        if (added) {
          await _api.putBookmark(guide.slug);
        } else {
          await _api.deleteBookmark(guide.slug);
        }
      } catch (_) {
        // Offline-first: local bookmark remains persisted safely.
      }
    }
    return added;
  }

  @override
  Stream<Set<int>> watchCompletedSteps(String slug) =>
      _local.watchCompletedSteps(slug);

  @override
  Future<Set<int>> toggleStepCompleted(String slug, int stepNumber) async {
    final updated = await _local.toggleStepCompleted(slug, stepNumber);
    if (_isAuthenticated?.call() == true) {
      try {
        await _api.putProgress(
          slug,
          GuideProgressUpdateRequestDto(
            completedSteps: updated.toList()..sort(),
          ),
        );
      } catch (_) {
        // Offline-first: step completion stays safely in Drift.
      }
    }
    return updated;
  }

  @override
  Future<void> syncUserGuideStateIfAuthenticated() async {
    if (_isAuthenticated?.call() != true) return;
    try {
      final bookmarks = await _api.getMyBookmarks();
      await _local.replaceRemoteBookmarks({
        for (final b in bookmarks) b.guideSlug,
      });
      final progressRows = await _api.getMyProgress();
      for (final p in progressRows) {
        await _local.upsertRemoteReadingProgress(p.guideSlug, p.completedSteps);
      }
    } catch (_) {
      // Ignore transient network errors or legacy partial mocks gracefully.
    }
  }
}
