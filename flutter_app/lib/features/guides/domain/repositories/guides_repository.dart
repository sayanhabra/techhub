import 'package:dio/dio.dart';
import 'package:techhub_app/features/guides/domain/entities/guide_entity.dart';

/// Repository abstraction over backend Recovery Guides and Drift offline cache.
abstract interface class GuidesRepository {
  Future<GuidesFetchResult> fetchGuides({
    GuidePlatform? platform,
    CancelToken? cancelToken,
  });

  Future<GuideDetailFetchResult?> fetchGuideBySlug(
    String slug, {
    CancelToken? cancelToken,
  });

  Stream<List<GuideEntity>> watchCachedGuides({
    GuidePlatform? platform,
    String query = '',
  });

  Stream<Set<String>> watchBookmarkedSlugs();

  Future<bool> toggleBookmark(GuideEntity guide);

  Stream<Set<int>> watchCompletedSteps(String slug);

  Future<Set<int>> toggleStepCompleted(String slug, int stepNumber);
}
