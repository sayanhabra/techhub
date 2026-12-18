import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/catalog_bootstrap_controller.dart';

part 'tool_detail_controller.g.dart';

Duration? _noRetry(int retryCount, Object error) => null;

/// Loads a specific tool by [slug].
///
/// Reuses already-loaded bootstrap catalog data so opened offline tools
/// keep working without network connectivity, falling back to the API for cold deep links.
@Riverpod(retry: _noRetry)
Future<CatalogTool?> toolDetail(Ref ref, String slug) async {
  final cached = ref
      .read(catalogBootstrapControllerProvider)
      .asData
      ?.value
      .findToolBySlug(slug);
  if (cached != null) {
    return cached;
  }

  final cancelToken = CancelToken();
  ref.onDispose(() {
    if (!cancelToken.isCancelled) {
      cancelToken.cancel('Tool detail provider disposed');
    }
  });

  return ref
      .read(catalogRepositoryContractProvider)
      .fetchToolBySlug(slug, cancelToken: cancelToken);
}
