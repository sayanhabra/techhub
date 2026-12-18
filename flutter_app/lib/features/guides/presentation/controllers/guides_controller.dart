import 'dart:async';

import 'package:dio/dio.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/core/storage/database_providers.dart';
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
  final cancelToken = CancelToken();
  ref.onDispose(() {
    if (!cancelToken.isCancelled) {
      cancelToken.cancel('Guide detail disposed');
    }
  });
  return ref
      .read(guidesRepositoryProvider)
      .fetchGuideBySlug(slug, cancelToken: cancelToken);
}

@freezed
abstract class GuidesListState with _$GuidesListState {
  const GuidesListState._();

  const factory GuidesListState({
    @Default(<GuideEntity>[]) List<GuideEntity> guides,
    GuidePlatform? selectedPlatform,
    @Default('') String searchQuery,
    @Default(false) bool bookmarkedOnly,
    @Default(false) bool isLoading,
    @Default(false) bool isFromCache,
    DateTime? lastUpdatedAt,
    ApiException? error,
  }) = _GuidesListState;

  bool get hasActiveFilter =>
      selectedPlatform != null ||
      searchQuery.trim().isNotEmpty ||
      bookmarkedOnly;

  List<GuideEntity> filtered(Set<String> bookmarkedSlugs) {
    final needle = searchQuery.trim().toLowerCase();
    return guides
        .where((guide) {
          if (selectedPlatform != null && guide.platform != selectedPlatform) {
            return false;
          }
          if (bookmarkedOnly && !bookmarkedSlugs.contains(guide.slug)) {
            return false;
          }
          if (needle.isEmpty) return true;
          if (guide.title.toLowerCase().contains(needle) ||
              guide.summary.toLowerCase().contains(needle) ||
              guide.platform.name.toLowerCase().contains(needle)) {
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
  Timer? _searchDebounce;
  CancelToken? _inFlightToken;
  int _requestSequence = 0;

  @override
  GuidesListState build(GuidePlatform? initialPlatform) {
    ref.onDispose(() {
      _searchDebounce?.cancel();
      if (_inFlightToken != null && !_inFlightToken!.isCancelled) {
        _inFlightToken!.cancel('GuidesController disposed');
      }
    });

    Future.microtask(() {
      if (ref.mounted) {
        _loadGuides(platform: initialPlatform);
      }
    });

    return GuidesListState(selectedPlatform: initialPlatform, isLoading: true);
  }

  void setSearchQuery(String query) {
    if (query == state.searchQuery) return;
    state = state.copyWith(searchQuery: query);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!ref.mounted) return;
      _loadGuides(
        platform: state.selectedPlatform,
        keepExistingOnLoading: true,
      );
    });
  }

  Future<void> selectPlatform(GuidePlatform? platform) async {
    if (platform == state.selectedPlatform && !state.bookmarkedOnly) return;
    _searchDebounce?.cancel();
    state = state.copyWith(bookmarkedOnly: false);
    await _loadGuides(platform: platform);
  }

  void toggleBookmarkedOnly() {
    state = state.copyWith(bookmarkedOnly: !state.bookmarkedOnly);
  }

  Future<void> clearFilters() async {
    _searchDebounce?.cancel();
    state = state.copyWith(searchQuery: '', bookmarkedOnly: false);
    await _loadGuides(platform: null);
  }

  Future<void> refresh() => _loadGuides(
    platform: state.selectedPlatform,
    keepExistingOnLoading: true,
  );

  Future<bool> toggleBookmark(GuideEntity guide) {
    return ref.read(guidesRepositoryProvider).toggleBookmark(guide);
  }

  Future<void> _loadGuides({
    GuidePlatform? platform,
    bool keepExistingOnLoading = false,
  }) async {
    if (_inFlightToken != null && !_inFlightToken!.isCancelled) {
      _inFlightToken!.cancel('Superseded by newer guides request');
    }
    final cancelToken = CancelToken();
    _inFlightToken = cancelToken;
    final requestSeq = ++_requestSequence;

    state = state.copyWith(
      selectedPlatform: platform,
      isLoading: !keepExistingOnLoading || state.guides.isEmpty,
      error: null,
    );

    try {
      final result = await ref
          .read(guidesRepositoryProvider)
          .fetchGuides(platform: platform, cancelToken: cancelToken);
      if (!ref.mounted || requestSeq != _requestSequence) return;
      state = state.copyWith(
        guides: result.guides,
        isLoading: false,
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
}
