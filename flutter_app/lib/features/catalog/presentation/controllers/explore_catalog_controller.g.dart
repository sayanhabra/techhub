// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'explore_catalog_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Manages backend category queries, debounced search, cancellation, and refresh.

@ProviderFor(ExploreCatalogController)
final exploreCatalogControllerProvider = ExploreCatalogControllerProvider._();

/// Manages backend category queries, debounced search, cancellation, and refresh.
final class ExploreCatalogControllerProvider
    extends $NotifierProvider<ExploreCatalogController, ExploreCatalogState> {
  /// Manages backend category queries, debounced search, cancellation, and refresh.
  ExploreCatalogControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exploreCatalogControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exploreCatalogControllerHash();

  @$internal
  @override
  ExploreCatalogController create() => ExploreCatalogController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExploreCatalogState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExploreCatalogState>(value),
    );
  }
}

String _$exploreCatalogControllerHash() =>
    r'f116404a20143e96593c54b460ce90a7ab6b8800';

/// Manages backend category queries, debounced search, cancellation, and refresh.

abstract class _$ExploreCatalogController
    extends $Notifier<ExploreCatalogState> {
  ExploreCatalogState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ExploreCatalogState, ExploreCatalogState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ExploreCatalogState, ExploreCatalogState>,
              ExploreCatalogState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
