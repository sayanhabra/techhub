import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/features/catalog/data/catalog_models.dart';

part 'guides_api.g.dart';

/// Retrofit API client synchronized with FastAPI `/api/v1/guides`.
@RestApi()
abstract class GuidesApi {
  factory GuidesApi(Dio dio, {String? baseUrl}) = _GuidesApi;

  @GET(ApiEndpoints.guides)
  Future<List<RecoveryGuideDto>> getGuides({
    @Query('platform') String? platform,
    @CancelRequest() CancelToken? cancelToken,
  });

  @GET(ApiEndpoints.guideBySlug)
  Future<RecoveryGuideDto> getGuideBySlug(
    @Path('slug') String slug, {
    @CancelRequest() CancelToken? cancelToken,
  });
}
