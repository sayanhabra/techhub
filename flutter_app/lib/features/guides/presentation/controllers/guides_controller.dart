import 'dart:async';

import 'package:dio/dio.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:techhub_app/core/localization/locale_controller.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/core/storage/database_providers.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/guides/data/datasources/guides_local_data_source.dart';
import 'package:techhub_app/features/guides/data/repositories/guides_repository_impl.dart';
import 'package:techhub_app/features/guides/domain/entities/guide_entity.dart';
import 'package:techhub_app/features/guides/domain/repositories/guides_repository.dart';
import 'package:techhub_app/features/sync/presentation/sync_controller.dart';

part 'guides_controller.freezed.dart';
part 'guides_controller.g.dart';

Duration? _noRetry(int retryCount, Object error) => null;

@Riverpod(keepAlive: true)
GuidesLocalDataSource guidesLocalDataSource(Ref ref) {
  return GuidesLocalDataSource(
    ref.watch(appDatabaseProvider),
    readOwnerUserId: () => ref.read(activeOwnerUserIdProvider),
  );
}

@Riverpod(keepAlive: true)
GuidesRepository guidesRepository(Ref ref) {
  return GuidesRepositoryImpl(
    api: ref.watch(guidesApiProvider),
    local: ref.watch(guidesLocalDataSourceProvider),
    isAuthenticated: () => ref.read(authControllerProvider).isAuthenticated,
  );
}

@riverpod
Stream<Set<String>> bookmarkedGuideSlugs(Ref ref) {
  ref.watch(activeOwnerUserIdProvider);
  return ref.watch(guidesRepositoryProvider).watchBookmarkedSlugs();
}

@riverpod
Stream<Set<int>> guideCompletedSteps(Ref ref, String slug) {
  ref.watch(activeOwnerUserIdProvider);
  return ref.watch(guidesRepositoryProvider).watchCompletedSteps(slug);
}

@Riverpod(retry: _noRetry)
Future<GuideDetailFetchResult?> guideDetail(Ref ref, String slug) async {
  final languageCode = ref.watch(localeControllerProvider).languageCode;
  final cancelToken = CancelToken();
  ref.onDispose(() {
    if (!cancelToken.isCancelled) {
      cancelToken.cancel('Guide detail disposed');
    }
  });
  return ref
      .read(guidesRepositoryProvider)
      .fetchGuideBySlug(
        slug,
        languageCode: languageCode,
        cancelToken: cancelToken,
      );
}

@freezed
abstract class GuidesListState with _$GuidesListState {
  const GuidesListState._();

  const factory GuidesListState({
    @Default(<GuideEntity>[]) List<GuideEntity> guides,
    @Default(<GuideCategoryEntity>[]) List<GuideCategoryEntity> categories,
    GuidePlatform? selectedPlatform,
    String? selectedCategorySlug,
    @Default('') String searchQuery,
    @Default(false) bool featuredOnly,
    @Default(false) bool bookmarkedOnly,
    @Default('order') String sortBy,
    @Default(false) bool isLoading,
    @Default(false) bool isLoadingMore,
    @Default(false) bool hasMore,
    @Default(0) int total,
    @Default(false) bool isFromCache,
    DateTime? lastUpdatedAt,
    ApiException? error,
  }) = _GuidesListState;

  bool get hasActiveFilter =>
      selectedPlatform != null ||
      (selectedCategorySlug != null && selectedCategorySlug!.isNotEmpty) ||
      searchQuery.trim().isNotEmpty ||
      featuredOnly ||
      bookmarkedOnly;

  List<GuideEntity> filtered(Set<String> bookmarkedSlugs) {
    final needle = searchQuery.trim().toLowerCase();
    return guides
        .where((guide) {
          if (selectedPlatform != null && guide.platform != selectedPlatform) {
            return false;
          }
          if (selectedCategorySlug != null &&
              selectedCategorySlug!.isNotEmpty &&
              guide.categorySlug != selectedCategorySlug) {
            return false;
          }
          if (featuredOnly && !guide.isFeatured) {
            return false;
          }
          if (bookmarkedOnly && !bookmarkedSlugs.contains(guide.slug)) {
            return false;
          }
          if (needle.isEmpty) return true;
          if (guide.title.toLowerCase().contains(needle) ||
              guide.summary.toLowerCase().contains(needle) ||
              guide.categoryName.toLowerCase().contains(needle) ||
              guide.platform.apiValue.toLowerCase().contains(needle)) {
            return true;
          }
          return guide.steps.any(
            (step) =>
                step.title.toLowerCase().contains(needle) ||
                step.instruction.toLowerCase().contains(needle),
          );
        })
        .toList(growable: false);
  }
}

@riverpod
class GuidesController extends _$GuidesController {
  static const int _pageSize = 20;

  Timer? _searchDebounce;
  CancelToken? _inFlightToken;
  int _requestSequence = 0;

  @override
  GuidesListState build(GuidePlatform? initialPlatform) {
    final languageCode = ref.watch(localeControllerProvider).languageCode;
    ref.onDispose(() {
      _searchDebounce?.cancel();
      if (_inFlightToken != null && !_inFlightToken!.isCancelled) {
        _inFlightToken!.cancel('GuidesController disposed');
      }
    });

    Future.microtask(() {
      if (ref.mounted) {
        unawaited(
          ref
              .read(guidesRepositoryProvider)
              .syncUserGuideStateIfAuthenticated(),
        );
        unawaited(
          _loadGuides(
            platform: initialPlatform,
            languageCode: languageCode,
            loadCategories: true,
          ),
        );
      }
    });

    return GuidesListState(selectedPlatform: initialPlatform, isLoading: true);
  }

  String get _currentLang => ref.read(localeControllerProvider).languageCode;

  void setSearchQuery(String query) {
    if (query == state.searchQuery) return;
    state = state.copyWith(searchQuery: query);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!ref.mounted) return;
      _loadGuides(
        platform: state.selectedPlatform,
        categorySlug: state.selectedCategorySlug,
        featuredOnly: state.featuredOnly,
        sortBy: state.sortBy,
        languageCode: _currentLang,
        keepExistingOnLoading: true,
      );
    });
  }

  Future<void> selectPlatform(GuidePlatform? platform) async {
    if (platform == state.selectedPlatform &&
        state.selectedCategorySlug == null &&
        !state.bookmarkedOnly) {
      return;
    }
    _searchDebounce?.cancel();
    state = state.copyWith(bookmarkedOnly: false, selectedCategorySlug: null);
    await _loadGuides(
      platform: platform,
      categorySlug: null,
      featuredOnly: state.featuredOnly,
      sortBy: state.sortBy,
      languageCode: _currentLang,
    );
  }

  Future<void> selectCategory(String? categorySlug) async {
    if (categorySlug == state.selectedCategorySlug &&
        state.selectedPlatform == null &&
        !state.bookmarkedOnly) {
      return;
    }
    _searchDebounce?.cancel();
    state = state.copyWith(bookmarkedOnly: false, selectedPlatform: null);
    await _loadGuides(
      platform: null,
      categorySlug: categorySlug,
      featuredOnly: state.featuredOnly,
      sortBy: state.sortBy,
      languageCode: _currentLang,
    );
  }

  Future<void> toggleFeaturedOnly() async {
    final nextFeatured = !state.featuredOnly;
    await _loadGuides(
      platform: state.selectedPlatform,
      categorySlug: state.selectedCategorySlug,
      featuredOnly: nextFeatured,
      sortBy: state.sortBy,
      languageCode: _currentLang,
      keepExistingOnLoading: true,
    );
  }

  void toggleBookmarkedOnly() {
    state = state.copyWith(bookmarkedOnly: !state.bookmarkedOnly);
  }

  Future<void> clearFilters() async {
    _searchDebounce?.cancel();
    state = state.copyWith(
      searchQuery: '',
      bookmarkedOnly: false,
      featuredOnly: false,
      selectedCategorySlug: null,
    );
    await _loadGuides(
      platform: null,
      categorySlug: null,
      featuredOnly: false,
      sortBy: state.sortBy,
      languageCode: _currentLang,
    );
  }

  Future<void> refresh() => _loadGuides(
    platform: state.selectedPlatform,
    categorySlug: state.selectedCategorySlug,
    featuredOnly: state.featuredOnly,
    sortBy: state.sortBy,
    languageCode: _currentLang,
    keepExistingOnLoading: true,
    loadCategories: true,
  );

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;
    final cancelToken = CancelToken();
    _inFlightToken = cancelToken;
    final requestSeq = ++_requestSequence;
    state = state.copyWith(isLoadingMore: true);

    try {
      final result = await ref
          .read(guidesRepositoryProvider)
          .fetchGuides(
            platform: state.selectedPlatform,
            categorySlug: state.selectedCategorySlug,
            query: state.searchQuery,
            featured: state.featuredOnly ? true : null,
            languageCode: _currentLang,
            sort: state.sortBy,
            limit: _pageSize,
            offset: state.guides.length,
            cancelToken: cancelToken,
          );
      if (!ref.mounted || requestSeq != _requestSequence) return;
      final existingSlugs = {for (final g in state.guides) g.slug};
      final appended = [
        ...state.guides,
        ...result.guides.where((g) => !existingSlugs.contains(g.slug)),
      ];
      state = state.copyWith(
        guides: appended,
        isLoadingMore: false,
        hasMore: result.hasMore,
        total: result.total ?? appended.length,
        isFromCache: result.isFromCache,
        lastUpdatedAt: result.lastUpdatedAt ?? state.lastUpdatedAt,
      );
    } on ApiException catch (apiError) {
      if (apiError.type == ApiExceptionType.cancelled) return;
      if (!ref.mounted || requestSeq != _requestSequence) return;
      state = state.copyWith(isLoadingMore: false);
    }
  }

  Future<bool> toggleBookmark(GuideEntity guide) {
    return ref.read(guidesRepositoryProvider).toggleBookmark(guide);
  }

  Future<void> _loadGuides({
    GuidePlatform? platform,
    String? categorySlug,
    bool featuredOnly = false,
    String sortBy = 'order',
    required String languageCode,
    bool keepExistingOnLoading = false,
    bool loadCategories = false,
  }) async {
    if (_inFlightToken != null && !_inFlightToken!.isCancelled) {
      _inFlightToken!.cancel('Superseded by newer guides request');
    }
    final cancelToken = CancelToken();
    _inFlightToken = cancelToken;
    final requestSeq = ++_requestSequence;

    state = state.copyWith(
      selectedPlatform: platform,
      selectedCategorySlug: categorySlug,
      featuredOnly: featuredOnly,
      sortBy: sortBy,
      isLoading: !keepExistingOnLoading || state.guides.isEmpty,
      error: null,
    );

    try {
      final repo = ref.read(guidesRepositoryProvider);
      final result = await repo.fetchGuides(
        platform: platform,
        categorySlug: categorySlug,
        query: state.searchQuery,
        featured: featuredOnly ? true : null,
        languageCode: languageCode,
        sort: sortBy,
        limit: _pageSize,
        offset: 0,
        cancelToken: cancelToken,
      );
      if (!ref.mounted || requestSeq != _requestSequence) return;

      var categories = state.categories;
      if (loadCategories && platform == null && categorySlug == null) {
        if (result.hasMore) {
          categories = await repo.fetchCategories(
            languageCode: languageCode,
            cancelToken: cancelToken,
          );
          if (!ref.mounted || requestSeq != _requestSequence) return;
        } else {
          categories = _deriveCategories(result.guides);
        }
      }

      state = state.copyWith(
        guides: result.guides,
        categories: categories,
        isLoading: false,
        hasMore: result.hasMore,
        total: result.total ?? result.guides.length,
        isFromCache: result.isFromCache,
        lastUpdatedAt: result.lastUpdatedAt,
        error: null,
      );
    } on ApiException catch (apiError) {
      if (apiError.type == ApiExceptionType.cancelled) return;
      if (!ref.mounted || requestSeq != _requestSequence) return;
      state = state.copyWith(
        isLoading: false,
        error: state.guides.isEmpty ? apiError : null,
        isFromCache: state.guides.isNotEmpty,
      );
    }
  }

  List<GuideCategoryEntity> _deriveCategories(List<GuideEntity> guides) {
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
}
