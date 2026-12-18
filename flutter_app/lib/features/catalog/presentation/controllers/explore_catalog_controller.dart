import 'dart:async';

import 'package:dio/dio.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';

part 'explore_catalog_controller.freezed.dart';
part 'explore_catalog_controller.g.dart';

/// Immutable state for Explore catalog filtering, debounced client search, and loading/error UI.
@freezed
abstract class ExploreCatalogState with _$ExploreCatalogState {
  const ExploreCatalogState._();

  const factory ExploreCatalogState({
    @Default(<CatalogTool>[]) List<CatalogTool> tools,
    String? selectedCategorySlug,
    @Default('') String searchQuery,
    @Default('') String debouncedQuery,
    @Default(true) bool isLoading,
    @Default(false) bool isRefreshing,
    @Default(false) bool hasLoadedOnce,
    ApiException? error,
  }) = _ExploreCatalogState;

  /// Filters fetched backend tools locally against [debouncedQuery] without duplicates.
  ///
  /// Backend `GET /api/v1/catalog/tools` supports `category`, `execution_mode`,
  /// and `featured`, but does not yet provide a server-side search query param.
  List<CatalogTool> get filteredTools {
    final query = debouncedQuery.trim().toLowerCase();
    final seen = <String>{};
    final result = <CatalogTool>[];

    for (final tool in tools) {
      if (!seen.add(tool.slug)) continue;
      if (query.isEmpty ||
          tool.name.toLowerCase().contains(query) ||
          tool.shortDescription.toLowerCase().contains(query) ||
          tool.slug.toLowerCase().contains(query)) {
        result.add(tool);
      }
    }
    return result;
  }

  bool get hasActiveFilter =>
      selectedCategorySlug != null || debouncedQuery.trim().isNotEmpty;
}

/// Manages backend category queries, debounced search, cancellation, and refresh.
@Riverpod(keepAlive: true)
class ExploreCatalogController extends _$ExploreCatalogController {
  static const Duration searchDebounceDuration = Duration(milliseconds: 400);

  Timer? _debounceTimer;
  CancelToken? _activeCancelToken;
  int _requestSequence = 0;
  bool _manualFetchStarted = false;

  @override
  ExploreCatalogState build() {
    _manualFetchStarted = false;
    ref.onDispose(() {
      _debounceTimer?.cancel();
      _cancelActiveRequest();
    });
    Future.microtask(() {
      if (!ref.mounted || _manualFetchStarted) return;
      _fetchTools(categorySlug: state.selectedCategorySlug);
    });
    return const ExploreCatalogState();
  }

  /// Ensures Explore loads data once if mounted directly without initial load.
  Future<void> ensureLoaded() async {
    if (state.hasLoadedOnce || state.isLoading) return;
    await _fetchTools(categorySlug: state.selectedCategorySlug);
  }

  /// Updates search text immediately and debounces search execution by 400ms.
  void setSearchQuery(String query) {
    if (state.searchQuery == query) return;
    state = state.copyWith(searchQuery: query);

    _debounceTimer?.cancel();
    _debounceTimer = Timer(searchDebounceDuration, () {
      if (!ref.mounted) return;
      state = state.copyWith(debouncedQuery: query);
      if (!state.hasLoadedOnce && !state.isLoading) {
        _fetchTools(categorySlug: state.selectedCategorySlug);
      }
    });
  }

  /// Clears only the search text immediately without waiting for debounce.
  void clearSearchQuery() {
    _debounceTimer?.cancel();
    state = state.copyWith(searchQuery: '', debouncedQuery: '');
  }

  /// Selects or clears a category slug and triggers a fresh backend query.
  Future<void> selectCategory(String? categorySlug) async {
    final normalized = (categorySlug == null || categorySlug.trim().isEmpty)
        ? null
        : categorySlug.trim();
    if (state.selectedCategorySlug == normalized && state.hasLoadedOnce) {
      return;
    }

    _manualFetchStarted = true;
    state = state.copyWith(selectedCategorySlug: normalized);
    await _fetchTools(categorySlug: normalized);
  }

  /// Clears search query and active category filter cleanly.
  Future<void> clearFilters() async {
    _debounceTimer?.cancel();
    _manualFetchStarted = true;
    final categoryChanged = state.selectedCategorySlug != null;
    state = state.copyWith(
      searchQuery: '',
      debouncedQuery: '',
      selectedCategorySlug: null,
    );
    if (categoryChanged || !state.hasLoadedOnce) {
      await _fetchTools(categorySlug: null);
    }
  }

  /// Refreshes the currently selected category listing from the backend.
  Future<void> refresh() {
    _manualFetchStarted = true;
    return _fetchTools(
      categorySlug: state.selectedCategorySlug,
      isRefresh: true,
    );
  }

  Future<void> _fetchTools({
    required String? categorySlug,
    bool isRefresh = false,
  }) async {
    _cancelActiveRequest();
    final cancelToken = CancelToken();
    _activeCancelToken = cancelToken;
    final seq = ++_requestSequence;

    state = state.copyWith(
      isLoading: !isRefresh,
      isRefreshing: isRefresh,
      error: null,
    );

    try {
      final tools = await ref
          .read(catalogRepositoryContractProvider)
          .fetchDomainTools(
            categorySlug: categorySlug,
            cancelToken: cancelToken,
          );
      if (!ref.mounted || seq != _requestSequence) return;
      state = state.copyWith(
        tools: tools,
        isLoading: false,
        isRefreshing: false,
        hasLoadedOnce: true,
        error: null,
      );
    } on ApiException catch (error) {
      if (!ref.mounted || seq != _requestSequence) return;
      if (error.type == ApiExceptionType.cancelled) return;
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        error: error,
      );
    } catch (_) {
      if (!ref.mounted || seq != _requestSequence) return;
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        error: const ApiException(
          type: ApiExceptionType.unknown,
          errorCode: 'UNKNOWN_ERROR',
          message: 'Unable to load tools right now. Please try again.',
        ),
      );
    }
  }

  void _cancelActiveRequest() {
    final token = _activeCancelToken;
    if (token != null && !token.isCancelled) {
      token.cancel('Superseded by newer catalog request');
    }
    _activeCancelToken = null;
  }
}
