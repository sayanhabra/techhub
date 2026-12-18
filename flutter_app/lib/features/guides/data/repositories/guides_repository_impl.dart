import 'package:dio/dio.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/features/guides/data/datasources/guides_api.dart';
import 'package:techhub_app/features/guides/data/datasources/guides_local_data_source.dart';
import 'package:techhub_app/features/guides/domain/entities/guide_entity.dart';
import 'package:techhub_app/features/guides/domain/repositories/guides_repository.dart';

/// Offline-first [GuidesRepository] combining FastAPI `/api/v1/guides`
/// with a Drift SQLite local guide cache.
class GuidesRepositoryImpl implements GuidesRepository {
  const GuidesRepositoryImpl({required this._api, required this._local});

  final GuidesApi _api;
  final GuidesLocalDataSource _local;

  @override
  Future<GuidesFetchResult> fetchGuides({
    GuidePlatform? platform,
    CancelToken? cancelToken,
  }) async {
    try {
      final dtos = await _api.getGuides(
        platform: platform?.name,
        cancelToken: cancelToken,
      );
      final now = DateTime.now().toUtc();
      final entities = dtos
          .map((dto) => GuideEntity.fromDto(dto, cachedAt: now))
          .toList(growable: false);

      await _local.upsertGuidesAndReconcile(entities, scopedPlatform: platform);

      final refreshed = await _local.getCachedGuides(platform: platform);
      return GuidesFetchResult(
        guides: refreshed,
        isFromCache: false,
        lastUpdatedAt: now,
      );
    } on DioException catch (error) {
      final apiError = ApiException.fromObject(error);
      if (apiError.type == ApiExceptionType.cancelled) {
        throw apiError;
      }
      final cached = await _local.getCachedGuides(platform: platform);
      if (cached.isNotEmpty) {
        DateTime? latestCacheTime;
        for (final g in cached) {
          if (g.cachedAt != null &&
              (latestCacheTime == null ||
                  g.cachedAt!.isAfter(latestCacheTime))) {
            latestCacheTime = g.cachedAt;
          }
        }
        return GuidesFetchResult(
          guides: cached,
          isFromCache: true,
          lastUpdatedAt: latestCacheTime,
          errorMessage: apiError.message,
        );
      }
      throw apiError;
    } on ApiException catch (apiError) {
      if (apiError.type == ApiExceptionType.cancelled) {
        rethrow;
      }
      final cached = await _local.getCachedGuides(platform: platform);
      if (cached.isNotEmpty) {
        return GuidesFetchResult(
          guides: cached,
          isFromCache: true,
          errorMessage: apiError.message,
        );
      }
      rethrow;
    }
  }

  @override
  Future<GuideDetailFetchResult?> fetchGuideBySlug(
    String slug, {
    CancelToken? cancelToken,
  }) async {
    try {
      final dto = await _api.getGuideBySlug(slug, cancelToken: cancelToken);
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
      final cached = await _local.getCachedGuideBySlug(slug);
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
      final cached = await _local.getCachedGuideBySlug(slug);
      if (cached != null) {
        return GuideDetailFetchResult(guide: cached, isFromCache: true);
      }
      rethrow;
    }
  }

  @override
  Stream<List<GuideEntity>> watchCachedGuides({
    GuidePlatform? platform,
    String query = '',
  }) {
    return _local.watchCachedGuides(platform: platform, query: query);
  }

  @override
  Stream<Set<String>> watchBookmarkedSlugs() => _local.watchBookmarkedSlugs();

  @override
  Future<bool> toggleBookmark(GuideEntity guide) =>
      _local.toggleBookmark(guide);

  @override
  Stream<Set<int>> watchCompletedSteps(String slug) =>
      _local.watchCompletedSteps(slug);

  @override
  Future<Set<int>> toggleStepCompleted(String slug, int stepNumber) =>
      _local.toggleStepCompleted(slug, stepNumber);
}
