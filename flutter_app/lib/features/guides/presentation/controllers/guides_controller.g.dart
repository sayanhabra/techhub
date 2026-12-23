// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'guides_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(guidesLocalDataSource)
final guidesLocalDataSourceProvider = GuidesLocalDataSourceProvider._();

final class GuidesLocalDataSourceProvider
    extends
        $FunctionalProvider<
          GuidesLocalDataSource,
          GuidesLocalDataSource,
          GuidesLocalDataSource
        >
    with $Provider<GuidesLocalDataSource> {
  GuidesLocalDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'guidesLocalDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$guidesLocalDataSourceHash();

  @$internal
  @override
  $ProviderElement<GuidesLocalDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GuidesLocalDataSource create(Ref ref) {
    return guidesLocalDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GuidesLocalDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GuidesLocalDataSource>(value),
    );
  }
}

String _$guidesLocalDataSourceHash() =>
    r'4b7a7d5de9a7e65f5c2d32ba8fbddae9388a429d';

@ProviderFor(guidesRepository)
final guidesRepositoryProvider = GuidesRepositoryProvider._();

final class GuidesRepositoryProvider
    extends
        $FunctionalProvider<
          GuidesRepository,
          GuidesRepository,
          GuidesRepository
        >
    with $Provider<GuidesRepository> {
  GuidesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'guidesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$guidesRepositoryHash();

  @$internal
  @override
  $ProviderElement<GuidesRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GuidesRepository create(Ref ref) {
    return guidesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GuidesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GuidesRepository>(value),
    );
  }
}

String _$guidesRepositoryHash() => r'0c0ed28d57b41a5a3a42e5299e67207a215946c9';

@ProviderFor(bookmarkedGuideSlugs)
final bookmarkedGuideSlugsProvider = BookmarkedGuideSlugsProvider._();

final class BookmarkedGuideSlugsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          Stream<Set<String>>
        >
    with $FutureModifier<Set<String>>, $StreamProvider<Set<String>> {
  BookmarkedGuideSlugsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bookmarkedGuideSlugsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bookmarkedGuideSlugsHash();

  @$internal
  @override
  $StreamProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Set<String>> create(Ref ref) {
    return bookmarkedGuideSlugs(ref);
  }
}

String _$bookmarkedGuideSlugsHash() =>
    r'3bc14a09e5d6d961cc933ff5a60c1e96651a2672';

@ProviderFor(guideCompletedSteps)
final guideCompletedStepsProvider = GuideCompletedStepsFamily._();

final class GuideCompletedStepsProvider
    extends
        $FunctionalProvider<AsyncValue<Set<int>>, Set<int>, Stream<Set<int>>>
    with $FutureModifier<Set<int>>, $StreamProvider<Set<int>> {
  GuideCompletedStepsProvider._({
    required GuideCompletedStepsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'guideCompletedStepsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$guideCompletedStepsHash();

  @override
  String toString() {
    return r'guideCompletedStepsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Set<int>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Set<int>> create(Ref ref) {
    final argument = this.argument as String;
    return guideCompletedSteps(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GuideCompletedStepsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$guideCompletedStepsHash() =>
    r'adcd148a8bb070eedfccd5a8436b5a01c45ee408';

final class GuideCompletedStepsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Set<int>>, String> {
  GuideCompletedStepsFamily._()
    : super(
        retry: null,
        name: r'guideCompletedStepsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GuideCompletedStepsProvider call(String slug) =>
      GuideCompletedStepsProvider._(argument: slug, from: this);

  @override
  String toString() => r'guideCompletedStepsProvider';
}

@ProviderFor(guideDetail)
final guideDetailProvider = GuideDetailFamily._();

final class GuideDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<GuideDetailFetchResult?>,
          GuideDetailFetchResult?,
          FutureOr<GuideDetailFetchResult?>
        >
    with
        $FutureModifier<GuideDetailFetchResult?>,
        $FutureProvider<GuideDetailFetchResult?> {
  GuideDetailProvider._({
    required GuideDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'guideDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$guideDetailHash();

  @override
  String toString() {
    return r'guideDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<GuideDetailFetchResult?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<GuideDetailFetchResult?> create(Ref ref) {
    final argument = this.argument as String;
    return guideDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GuideDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$guideDetailHash() => r'ab10f2aaf301e51fb603054932467fc47abdbd34';

final class GuideDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<GuideDetailFetchResult?>, String> {
  GuideDetailFamily._()
    : super(
        retry: _noRetry,
        name: r'guideDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GuideDetailProvider call(String slug) =>
      GuideDetailProvider._(argument: slug, from: this);

  @override
  String toString() => r'guideDetailProvider';
}

@ProviderFor(GuidesController)
final guidesControllerProvider = GuidesControllerFamily._();

final class GuidesControllerProvider
    extends $NotifierProvider<GuidesController, GuidesListState> {
  GuidesControllerProvider._({
    required GuidesControllerFamily super.from,
    required GuidePlatform? super.argument,
  }) : super(
         retry: null,
         name: r'guidesControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$guidesControllerHash();

  @override
  String toString() {
    return r'guidesControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  GuidesController create() => GuidesController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GuidesListState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GuidesListState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GuidesControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$guidesControllerHash() => r'6a35f3824f8dca42df23349866a50f16267d360c';

final class GuidesControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          GuidesController,
          GuidesListState,
          GuidesListState,
          GuidesListState,
          GuidePlatform?
        > {
  GuidesControllerFamily._()
    : super(
        retry: null,
        name: r'guidesControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GuidesControllerProvider call(GuidePlatform? initialPlatform) =>
      GuidesControllerProvider._(argument: initialPlatform, from: this);

  @override
  String toString() => r'guidesControllerProvider';
}

abstract class _$GuidesController extends $Notifier<GuidesListState> {
  late final _$args = ref.$arg as GuidePlatform?;
  GuidePlatform? get initialPlatform => _$args;

  GuidesListState build(GuidePlatform? initialPlatform);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<GuidesListState, GuidesListState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<GuidesListState, GuidesListState>,
              GuidesListState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
