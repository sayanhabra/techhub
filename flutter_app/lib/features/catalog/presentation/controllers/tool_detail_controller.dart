import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';

part 'tool_detail_controller.g.dart';

Duration? _noRetry(int retryCount, Object error) => null;

/// Loads a specific tool by [slug] from the live backend catalog contract.
@Riverpod(retry: _noRetry)
Future<CatalogTool?> toolDetail(Ref ref, String slug) async {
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
