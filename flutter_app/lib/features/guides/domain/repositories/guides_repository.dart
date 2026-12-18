import 'package:dio/dio.dart';
import 'package:techhub_app/features/guides/domain/entities/guide_entity.dart';

/// Repository abstraction over backend Recovery Guides and Drift offline cache.
abstract interface class GuidesRepository {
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
  });

  Future<List<GuideCategoryEntity>> fetchCategories({
    String languageCode = 'en',
    CancelToken? cancelToken,
  });

  Future<GuideDetailFetchResult?> fetchGuideBySlug(
    String slug, {
    String languageCode = 'en',
    CancelToken? cancelToken,
  });

  Stream<List<GuideEntity>> watchCachedGuides({
    GuidePlatform? platform,
    String? categorySlug,
    String languageCode = 'en',
    String query = '',
  });

  Stream<Set<String>> watchBookmarkedSlugs();

  Future<bool> toggleBookmark(GuideEntity guide);

  Stream<Set<int>> watchCompletedSteps(String slug);

  Future<Set<int>> toggleStepCompleted(String slug, int stepNumber);

  Future<void> syncUserGuideStateIfAuthenticated();
}
