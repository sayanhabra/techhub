import 'package:dio/dio.dart';
import 'package:techhub_app/core/network/dio_client.dart';
import 'package:techhub_app/features/catalog/data/catalog_api.dart';
import 'package:techhub_app/features/catalog/data/catalog_models.dart';
import 'package:techhub_app/features/catalog/domain/catalog_bootstrap.dart';
import 'package:techhub_app/features/catalog/domain/catalog_category.dart';
import 'package:techhub_app/features/catalog/domain/catalog_repository.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';

/// Concrete catalog repository wrapping [CatalogApi] with [guardApiCall]
/// so callers receive sanitized [ApiException] values and typed domain models.
class CatalogRepository implements CatalogRepositoryContract {
  const CatalogRepository(this._api);

  final CatalogApi _api;

  @override
  Future<CatalogBootstrap> fetchBootstrap({CancelToken? cancelToken}) async {
    final dto = await guardApiCall(
      () => _api.getBootstrap(cancelToken: cancelToken),
    );
    return CatalogBootstrap.fromDto(dto);
  }

  @override
  Future<List<CatalogCategory>> fetchCategories({
    CancelToken? cancelToken,
  }) async {
    final dtos = await guardApiCall(
      () => _api.getCategories(cancelToken: cancelToken),
    );
    return dtos
        .where((c) => c.isActive)
        .map(CatalogCategory.fromDto)
        .toList(growable: false);
  }

  @override
  Future<List<CatalogTool>> fetchDomainTools({
    String? categorySlug,
    String? executionMode,
    bool? featured,
    CancelToken? cancelToken,
  }) async {
    final dtos = await fetchTools(
      category: categorySlug,
      executionMode: executionMode,
      featured: featured,
      cancelToken: cancelToken,
    );
    return dtos
        .where((t) => t.isActive)
        .map(CatalogTool.fromDto)
        .toList(growable: false);
  }

  @override
  Future<CatalogTool?> fetchToolBySlug(
    String slug, {
    CancelToken? cancelToken,
  }) async {
    // FastAPI currently exposes `GET /catalog/tools` (without `/tools/{slug}`),
    // so tool details resolve by matching `slug` against the live catalog list.
    final tools = await fetchDomainTools(cancelToken: cancelToken);
    for (final tool in tools) {
      if (tool.slug == slug) {
        return tool;
      }
    }
    return null;
  }

  /// Raw DTO fetch retained for Phase 4 Retrofit foundation verification.
  Future<List<CatalogToolDto>> fetchTools({
    String? category,
    String? executionMode,
    bool? featured,
    CancelToken? cancelToken,
  }) {
    return guardApiCall(
      () => _api.getTools(
        category: category,
        executionMode: executionMode,
        featured: featured,
        cancelToken: cancelToken,
      ),
    );
  }

  Future<RecoveryGuideDto> fetchGuideBySlug(
    String slug, {
    CancelToken? cancelToken,
  }) {
    return guardApiCall(
      () => _api.getGuideBySlug(slug, cancelToken: cancelToken),
    );
  }
}
