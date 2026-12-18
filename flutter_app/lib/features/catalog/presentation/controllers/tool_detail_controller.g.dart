// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tool_detail_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Loads a specific tool by [slug].
///
/// Reuses already-loaded bootstrap catalog data so opened offline tools
/// keep working without network connectivity, falling back to the API for cold deep links.

@ProviderFor(toolDetail)
final toolDetailProvider = ToolDetailFamily._();

/// Loads a specific tool by [slug].
///
/// Reuses already-loaded bootstrap catalog data so opened offline tools
/// keep working without network connectivity, falling back to the API for cold deep links.

final class ToolDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<CatalogTool?>,
          CatalogTool?,
          FutureOr<CatalogTool?>
        >
    with $FutureModifier<CatalogTool?>, $FutureProvider<CatalogTool?> {
  /// Loads a specific tool by [slug].
  ///
  /// Reuses already-loaded bootstrap catalog data so opened offline tools
  /// keep working without network connectivity, falling back to the API for cold deep links.
  ToolDetailProvider._({
    required ToolDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'toolDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$toolDetailHash();

  @override
  String toString() {
    return r'toolDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<CatalogTool?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<CatalogTool?> create(Ref ref) {
    final argument = this.argument as String;
    return toolDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ToolDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$toolDetailHash() => r'eb59b8f11d8b7baab9aa7df7422a25a3c97ecaa8';

/// Loads a specific tool by [slug].
///
/// Reuses already-loaded bootstrap catalog data so opened offline tools
/// keep working without network connectivity, falling back to the API for cold deep links.

final class ToolDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<CatalogTool?>, String> {
  ToolDetailFamily._()
    : super(
        retry: _noRetry,
        name: r'toolDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Loads a specific tool by [slug].
  ///
  /// Reuses already-loaded bootstrap catalog data so opened offline tools
  /// keep working without network connectivity, falling back to the API for cold deep links.

  ToolDetailProvider call(String slug) =>
      ToolDetailProvider._(argument: slug, from: this);

  @override
  String toString() => r'toolDetailProvider';
}
