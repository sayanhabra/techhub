// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(historyRepository)
final historyRepositoryProvider = HistoryRepositoryProvider._();

final class HistoryRepositoryProvider
    extends
        $FunctionalProvider<
          HistoryRepository,
          HistoryRepository,
          HistoryRepository
        >
    with $Provider<HistoryRepository> {
  HistoryRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyRepositoryHash();

  @$internal
  @override
  $ProviderElement<HistoryRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  HistoryRepository create(Ref ref) {
    return historyRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HistoryRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HistoryRepository>(value),
    );
  }
}

String _$historyRepositoryHash() => r'97c0ab1d038cf265ceeae751334b50961240b8f8';

@ProviderFor(recentToolsList)
final recentToolsListProvider = RecentToolsListProvider._();

final class RecentToolsListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RecentToolEntry>>,
          List<RecentToolEntry>,
          Stream<List<RecentToolEntry>>
        >
    with
        $FutureModifier<List<RecentToolEntry>>,
        $StreamProvider<List<RecentToolEntry>> {
  RecentToolsListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentToolsListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentToolsListHash();

  @$internal
  @override
  $StreamProviderElement<List<RecentToolEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<RecentToolEntry>> create(Ref ref) {
    return recentToolsList(ref);
  }
}

String _$recentToolsListHash() => r'28b17000c6316a39cb5b09229be863ab5ef6183d';

@ProviderFor(executionLogsList)
final executionLogsListProvider = ExecutionLogsListProvider._();

final class ExecutionLogsListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ToolExecutionLogEntry>>,
          List<ToolExecutionLogEntry>,
          Stream<List<ToolExecutionLogEntry>>
        >
    with
        $FutureModifier<List<ToolExecutionLogEntry>>,
        $StreamProvider<List<ToolExecutionLogEntry>> {
  ExecutionLogsListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'executionLogsListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$executionLogsListHash();

  @$internal
  @override
  $StreamProviderElement<List<ToolExecutionLogEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ToolExecutionLogEntry>> create(Ref ref) {
    return executionLogsList(ref);
  }
}

String _$executionLogsListHash() => r'62a1b9f0bec6176e21decd138f997c45814539c1';

@ProviderFor(HistoryController)
final historyControllerProvider = HistoryControllerProvider._();

final class HistoryControllerProvider
    extends $NotifierProvider<HistoryController, void> {
  HistoryControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyControllerHash();

  @$internal
  @override
  HistoryController create() => HistoryController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$historyControllerHash() => r'9cb88d6ae776859775d27aad776b85fd0e0a13fa';

abstract class _$HistoryController extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
