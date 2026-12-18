import 'package:dio/dio.dart';
import 'package:techhub_app/features/catalog/domain/catalog_bootstrap.dart';
import 'package:techhub_app/features/catalog/domain/catalog_category.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';

/// Domain contract for public catalog retrieval backed by FastAPI.
abstract interface class CatalogRepositoryContract {
  Future<CatalogBootstrap> fetchBootstrap({CancelToken? cancelToken});

  Future<List<CatalogCategory>> fetchCategories({CancelToken? cancelToken});

  Future<List<CatalogTool>> fetchDomainTools({
    String? categorySlug,
    String? executionMode,
    bool? featured,
    CancelToken? cancelToken,
  });

  Future<CatalogTool?> fetchToolBySlug(String slug, {CancelToken? cancelToken});
}
