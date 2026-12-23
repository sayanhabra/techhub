// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tool_execution_controllers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(GstCalculatorController)
final gstCalculatorControllerProvider = GstCalculatorControllerProvider._();

final class GstCalculatorControllerProvider
    extends
        $NotifierProvider<
          GstCalculatorController,
          ToolRunState<GstCalculatorOutput>
        > {
  GstCalculatorControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gstCalculatorControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gstCalculatorControllerHash();

  @$internal
  @override
  GstCalculatorController create() => GstCalculatorController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ToolRunState<GstCalculatorOutput> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ToolRunState<GstCalculatorOutput>>(
        value,
      ),
    );
  }
}

String _$gstCalculatorControllerHash() =>
    r'cb96a79ac5994600e3905d09c3b6e8c6e382f9c1';

abstract class _$GstCalculatorController
    extends $Notifier<ToolRunState<GstCalculatorOutput>> {
  ToolRunState<GstCalculatorOutput> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              ToolRunState<GstCalculatorOutput>,
              ToolRunState<GstCalculatorOutput>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                ToolRunState<GstCalculatorOutput>,
                ToolRunState<GstCalculatorOutput>
              >,
              ToolRunState<GstCalculatorOutput>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(GstSessionHistory)
final gstSessionHistoryProvider = GstSessionHistoryProvider._();

final class GstSessionHistoryProvider
    extends $NotifierProvider<GstSessionHistory, List<GstCalculatorOutput>> {
  GstSessionHistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gstSessionHistoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gstSessionHistoryHash();

  @$internal
  @override
  GstSessionHistory create() => GstSessionHistory();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<GstCalculatorOutput> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<GstCalculatorOutput>>(value),
    );
  }
}

String _$gstSessionHistoryHash() => r'7fa69d7d73d1d06f1d37021b225e7baaa3357955';

abstract class _$GstSessionHistory
    extends $Notifier<List<GstCalculatorOutput>> {
  List<GstCalculatorOutput> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<List<GstCalculatorOutput>, List<GstCalculatorOutput>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<GstCalculatorOutput>, List<GstCalculatorOutput>>,
              List<GstCalculatorOutput>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(UpiQrController)
final upiQrControllerProvider = UpiQrControllerProvider._();

final class UpiQrControllerProvider
    extends $NotifierProvider<UpiQrController, ToolRunState<QrPayloadOutput>> {
  UpiQrControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'upiQrControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$upiQrControllerHash();

  @$internal
  @override
  UpiQrController create() => UpiQrController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ToolRunState<QrPayloadOutput> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ToolRunState<QrPayloadOutput>>(
        value,
      ),
    );
  }
}

String _$upiQrControllerHash() => r'fc199d88ee77750a3a2c8881982cb61cf865ad57';

abstract class _$UpiQrController
    extends $Notifier<ToolRunState<QrPayloadOutput>> {
  ToolRunState<QrPayloadOutput> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              ToolRunState<QrPayloadOutput>,
              ToolRunState<QrPayloadOutput>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                ToolRunState<QrPayloadOutput>,
                ToolRunState<QrPayloadOutput>
              >,
              ToolRunState<QrPayloadOutput>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(WifiQrController)
final wifiQrControllerProvider = WifiQrControllerProvider._();

final class WifiQrControllerProvider
    extends $NotifierProvider<WifiQrController, ToolRunState<QrPayloadOutput>> {
  WifiQrControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'wifiQrControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$wifiQrControllerHash();

  @$internal
  @override
  WifiQrController create() => WifiQrController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ToolRunState<QrPayloadOutput> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ToolRunState<QrPayloadOutput>>(
        value,
      ),
    );
  }
}

String _$wifiQrControllerHash() => r'05b7c651c2af4c326d4d8d10af9d58cb1f671678';

abstract class _$WifiQrController
    extends $Notifier<ToolRunState<QrPayloadOutput>> {
  ToolRunState<QrPayloadOutput> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              ToolRunState<QrPayloadOutput>,
              ToolRunState<QrPayloadOutput>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                ToolRunState<QrPayloadOutput>,
                ToolRunState<QrPayloadOutput>
              >,
              ToolRunState<QrPayloadOutput>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(DigitalNotesController)
final digitalNotesControllerProvider = DigitalNotesControllerProvider._();

final class DigitalNotesControllerProvider
    extends
        $NotifierProvider<
          DigitalNotesController,
          ToolRunState<DigitalNotesOutput>
        > {
  DigitalNotesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'digitalNotesControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$digitalNotesControllerHash();

  @$internal
  @override
  DigitalNotesController create() => DigitalNotesController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ToolRunState<DigitalNotesOutput> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ToolRunState<DigitalNotesOutput>>(
        value,
      ),
    );
  }
}

String _$digitalNotesControllerHash() =>
    r'64eed265cb18d1e1c6536b70097cdfb35429b683';

abstract class _$DigitalNotesController
    extends $Notifier<ToolRunState<DigitalNotesOutput>> {
  ToolRunState<DigitalNotesOutput> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              ToolRunState<DigitalNotesOutput>,
              ToolRunState<DigitalNotesOutput>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                ToolRunState<DigitalNotesOutput>,
                ToolRunState<DigitalNotesOutput>
              >,
              ToolRunState<DigitalNotesOutput>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ImageCompressController)
final imageCompressControllerProvider = ImageCompressControllerProvider._();

final class ImageCompressControllerProvider
    extends
        $NotifierProvider<
          ImageCompressController,
          ToolRunState<ImageCompressOutput>
        > {
  ImageCompressControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'imageCompressControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$imageCompressControllerHash();

  @$internal
  @override
  ImageCompressController create() => ImageCompressController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ToolRunState<ImageCompressOutput> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ToolRunState<ImageCompressOutput>>(
        value,
      ),
    );
  }
}

String _$imageCompressControllerHash() =>
    r'c58abfb8e6ac8924b246b71be0b8f3a611816a95';

abstract class _$ImageCompressController
    extends $Notifier<ToolRunState<ImageCompressOutput>> {
  ToolRunState<ImageCompressOutput> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              ToolRunState<ImageCompressOutput>,
              ToolRunState<ImageCompressOutput>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                ToolRunState<ImageCompressOutput>,
                ToolRunState<ImageCompressOutput>
              >,
              ToolRunState<ImageCompressOutput>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ImageBatchController)
final imageBatchControllerProvider = ImageBatchControllerProvider._();

final class ImageBatchControllerProvider
    extends $NotifierProvider<ImageBatchController, ImageBatchState> {
  ImageBatchControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'imageBatchControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$imageBatchControllerHash();

  @$internal
  @override
  ImageBatchController create() => ImageBatchController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ImageBatchState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ImageBatchState>(value),
    );
  }
}

String _$imageBatchControllerHash() =>
    r'83b4d98c951767aa32feb405f97573697252712e';

abstract class _$ImageBatchController extends $Notifier<ImageBatchState> {
  ImageBatchState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ImageBatchState, ImageBatchState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ImageBatchState, ImageBatchState>,
              ImageBatchState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ImageExportController)
final imageExportControllerProvider = ImageExportControllerProvider._();

final class ImageExportControllerProvider
    extends $NotifierProvider<ImageExportController, ImageExportState> {
  ImageExportControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'imageExportControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$imageExportControllerHash();

  @$internal
  @override
  ImageExportController create() => ImageExportController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ImageExportState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ImageExportState>(value),
    );
  }
}

String _$imageExportControllerHash() =>
    r'f4cf04016a040eaa3c75679f431156c1a6e027b4';

abstract class _$ImageExportController extends $Notifier<ImageExportState> {
  ImageExportState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ImageExportState, ImageExportState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ImageExportState, ImageExportState>,
              ImageExportState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
