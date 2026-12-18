import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/features/catalog/data/catalog_models.dart';

part 'catalog_api.g.dart';

/// Retrofit API client synchronized with FastAPI `/api/v1/catalog` and `/api/v1/guides`.
@RestApi()
abstract class CatalogApi {
  factory CatalogApi(Dio dio, {String? baseUrl}) = _CatalogApi;

  @GET(ApiEndpoints.catalogBootstrap)
  Future<CatalogBootstrapDto> getBootstrap({
    @CancelRequest() CancelToken? cancelToken,
  });

  @GET(ApiEndpoints.catalogCategories)
  Future<List<CatalogCategoryDto>> getCategories({
    @CancelRequest() CancelToken? cancelToken,
  });

  @GET(ApiEndpoints.catalogTools)
  Future<List<CatalogToolDto>> getTools({
    @Query('category') String? category,
    @Query('execution_mode') String? executionMode,
    @Query('featured') bool? featured,
    @CancelRequest() CancelToken? cancelToken,
  });

  @GET(ApiEndpoints.catalogFlags)
  Future<List<FeatureFlagDto>> getFeatureFlags({
    @CancelRequest() CancelToken? cancelToken,
  });

  @GET(ApiEndpoints.guideBySlug)
  Future<RecoveryGuideDto> getGuideBySlug(
    @Path('slug') String slug, {
    @CancelRequest() CancelToken? cancelToken,
  });
}
