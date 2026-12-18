// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_history_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Device-only local execution history persisted in [SharedPreferences].
///
/// Cross-device history sync (`/api/v1/sync/history`) is deferred to Phase 8.

@ProviderFor(LocalHistoryController)
final localHistoryControllerProvider = LocalHistoryControllerProvider._();

/// Device-only local execution history persisted in [SharedPreferences].
///
/// Cross-device history sync (`/api/v1/sync/history`) is deferred to Phase 8.
final class LocalHistoryControllerProvider
    extends
        $NotifierProvider<LocalHistoryController, List<LocalExecutionRecord>> {
  /// Device-only local execution history persisted in [SharedPreferences].
  ///
  /// Cross-device history sync (`/api/v1/sync/history`) is deferred to Phase 8.
  LocalHistoryControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localHistoryControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localHistoryControllerHash();

  @$internal
  @override
  LocalHistoryController create() => LocalHistoryController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<LocalExecutionRecord> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<LocalExecutionRecord>>(value),
    );
  }
}

String _$localHistoryControllerHash() =>
    r'323a6c9fd83a06d83b59fcc1812acf4759cdb215';

/// Device-only local execution history persisted in [SharedPreferences].
///
/// Cross-device history sync (`/api/v1/sync/history`) is deferred to Phase 8.

abstract class _$LocalHistoryController
    extends $Notifier<List<LocalExecutionRecord>> {
  List<LocalExecutionRecord> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<List<LocalExecutionRecord>, List<LocalExecutionRecord>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                List<LocalExecutionRecord>,
                List<LocalExecutionRecord>
              >,
              List<LocalExecutionRecord>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
