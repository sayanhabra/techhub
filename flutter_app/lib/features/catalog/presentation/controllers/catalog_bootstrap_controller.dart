import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/features/catalog/domain/catalog_bootstrap.dart';

part 'catalog_bootstrap_controller.g.dart';

Duration? _noRetry(int retryCount, Object error) => null;

/// Loads and caches `/api/v1/catalog/bootstrap` (categories, tools, feature flags).
@Riverpod(keepAlive: true, retry: _noRetry)
class CatalogBootstrapController extends _$CatalogBootstrapController {
  Future<void>? _refreshInFlight;

  @override
  Future<CatalogBootstrap> build() {
    final cancelToken = CancelToken();
    ref.onDispose(() {
      if (!cancelToken.isCancelled) {
        cancelToken.cancel('Provider disposed');
      }
    });
    return ref
        .read(catalogRepositoryContractProvider)
        .fetchBootstrap(cancelToken: cancelToken);
  }

  /// Refreshes catalog data while keeping previous data visible during pull-to-refresh.
  Future<void> refresh() {
    final inFlight = _refreshInFlight;
    if (inFlight != null) return inFlight;

    final future = _performRefresh();
    _refreshInFlight = future;
    return future.whenComplete(() {
      if (identical(_refreshInFlight, future)) {
        _refreshInFlight = null;
      }
    });
  }

  /// Clears error state, shows loading UI, and reloads bootstrap from backend.
  Future<void> retry() async {
    state = const AsyncLoading();
    await refresh();
  }

  Future<void> _performRefresh() async {
    final cancelToken = CancelToken();
    final repo = ref.read(catalogRepositoryContractProvider);
    final result = await AsyncValue.guard(
      () => repo.fetchBootstrap(cancelToken: cancelToken),
    );
    if (!ref.mounted) return;
    state = result;
  }
}
