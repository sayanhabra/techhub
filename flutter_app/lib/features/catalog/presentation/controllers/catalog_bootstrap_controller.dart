import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/features/catalog/data/catalog_local_cache.dart';
import 'package:techhub_app/features/catalog/domain/catalog_bootstrap.dart';

part 'catalog_bootstrap_controller.g.dart';

Duration? _noRetry(int retryCount, Object error) => null;

/// Tracks background catalog refresh status when cached real data is shown
/// during cold-start / retries or offline fallback.
@immutable
class CatalogBootstrapSyncStatus {
  const CatalogBootstrapSyncStatus({
    this.isRefreshing = false,
    this.isShowingCachedData = false,
    this.cachedAt,
    this.refreshError,
  });

  final bool isRefreshing;
  final bool isShowingCachedData;
  final DateTime? cachedAt;
  final ApiException? refreshError;
}

class _CatalogBootstrapSyncStatusNotifier
    extends Notifier<CatalogBootstrapSyncStatus> {
  @override
  CatalogBootstrapSyncStatus build() => const CatalogBootstrapSyncStatus();

  void update(CatalogBootstrapSyncStatus next) {
    state = next;
  }
}

final catalogBootstrapSyncStatusProvider =
    NotifierProvider<
      _CatalogBootstrapSyncStatusNotifier,
      CatalogBootstrapSyncStatus
    >(_CatalogBootstrapSyncStatusNotifier.new);

/// Loads and caches `/api/v1/catalog/bootstrap` (categories, tools, feature flags).
@Riverpod(keepAlive: true, retry: _noRetry)
class CatalogBootstrapController extends _$CatalogBootstrapController {
  Future<CatalogBootstrap>? _bootstrapInFlight;

  @override
  Future<CatalogBootstrap> build() {
    final cancelToken = CancelToken();
    ref.onDispose(() {
      if (!cancelToken.isCancelled) {
        cancelToken.cancel('Provider disposed');
      }
    });

    final cached = ref.read(catalogLocalCacheProvider)?.readBootstrap();
    if (cached != null) {
      Future.microtask(() {
        if (!ref.mounted) return;
        ref
            .read(catalogBootstrapSyncStatusProvider.notifier)
            .update(
              CatalogBootstrapSyncStatus(
                isRefreshing: true,
                isShowingCachedData: true,
                cachedAt: cached.cachedAt,
              ),
            );
        refresh();
      });
      return Future<CatalogBootstrap>.value(cached.bootstrap);
    }

    return _fetchLiveDeduped(cancelToken: cancelToken);
  }

  /// Refreshes catalog data while keeping previous/cached data visible and
  /// deduplicating concurrent requests.
  Future<void> refresh() async {
    final existing = _bootstrapInFlight;
    if (existing != null) {
      try {
        final fresh = await existing;
        if (ref.mounted) {
          state = AsyncData(fresh);
        }
      } catch (_) {
        // Error status is already surfaced by the active caller.
      }
      return;
    }

    final previousStatus = ref.read(catalogBootstrapSyncStatusProvider);
    final hasCachedData = state.hasValue;
    if (ref.mounted) {
      ref
          .read(catalogBootstrapSyncStatusProvider.notifier)
          .update(
            CatalogBootstrapSyncStatus(
              isRefreshing: true,
              isShowingCachedData: hasCachedData,
              cachedAt: previousStatus.cachedAt,
              refreshError: null,
            ),
          );
    }

    final cancelToken = CancelToken();
    final result = await AsyncValue.guard(
      () => _fetchLiveDeduped(cancelToken: cancelToken),
    );
    if (!ref.mounted) return;

    if (result case AsyncData<CatalogBootstrap>(:final value)) {
      state = AsyncData(value);
      ref
          .read(catalogBootstrapSyncStatusProvider.notifier)
          .update(
            CatalogBootstrapSyncStatus(
              isRefreshing: false,
              isShowingCachedData: false,
              cachedAt: DateTime.now(),
              refreshError: null,
            ),
          );
      return;
    }

    final errorObj = result.error ?? StateError('Unknown catalog error');
    final apiError = ApiException.fromObject(errorObj);
    if (state.hasValue) {
      // Preserve real cached catalog while surfacing an honest Retry banner.
      ref
          .read(catalogBootstrapSyncStatusProvider.notifier)
          .update(
            CatalogBootstrapSyncStatus(
              isRefreshing: false,
              isShowingCachedData: true,
              cachedAt: previousStatus.cachedAt,
              refreshError: apiError,
            ),
          );
    } else {
      state = result;
      ref
          .read(catalogBootstrapSyncStatusProvider.notifier)
          .update(
            CatalogBootstrapSyncStatus(
              isRefreshing: false,
              isShowingCachedData: false,
              refreshError: apiError,
            ),
          );
    }
  }

  /// Clears error state (when no cached data exists), shows loading UI, and reloads.
  Future<void> retry() async {
    if (_bootstrapInFlight != null) {
      return refresh();
    }
    if (!state.hasValue) {
      state = const AsyncLoading();
    }
    await refresh();
  }

  Future<CatalogBootstrap> _fetchLiveDeduped({
    required CancelToken cancelToken,
  }) {
    final inFlight = _bootstrapInFlight;
    if (inFlight != null) {
      return inFlight;
    }

    final repo = ref.read(catalogRepositoryContractProvider);
    final future = repo.fetchBootstrap(cancelToken: cancelToken);
    _bootstrapInFlight = future;
    return future.whenComplete(() {
      if (identical(_bootstrapInFlight, future)) {
        _bootstrapInFlight = null;
      }
    });
  }
}
