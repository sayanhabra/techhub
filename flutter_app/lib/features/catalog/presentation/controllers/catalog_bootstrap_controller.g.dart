// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_bootstrap_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Loads and caches `/api/v1/catalog/bootstrap` (categories, tools, feature flags).

@ProviderFor(CatalogBootstrapController)
final catalogBootstrapControllerProvider =
    CatalogBootstrapControllerProvider._();

/// Loads and caches `/api/v1/catalog/bootstrap` (categories, tools, feature flags).
final class CatalogBootstrapControllerProvider
    extends
        $AsyncNotifierProvider<CatalogBootstrapController, CatalogBootstrap> {
  /// Loads and caches `/api/v1/catalog/bootstrap` (categories, tools, feature flags).
  CatalogBootstrapControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'catalogBootstrapControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogBootstrapControllerHash();

  @$internal
  @override
  CatalogBootstrapController create() => CatalogBootstrapController();
}

String _$catalogBootstrapControllerHash() =>
    r'001e01bf951a0ed61b90c70f562857442b6d3101';

/// Loads and caches `/api/v1/catalog/bootstrap` (categories, tools, feature flags).

abstract class _$CatalogBootstrapController
    extends $AsyncNotifier<CatalogBootstrap> {
  FutureOr<CatalogBootstrap> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<CatalogBootstrap>, CatalogBootstrap>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<CatalogBootstrap>, CatalogBootstrap>,
              AsyncValue<CatalogBootstrap>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
