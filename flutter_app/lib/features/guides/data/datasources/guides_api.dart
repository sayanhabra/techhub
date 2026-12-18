import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/auth_models.dart';
import 'package:techhub_app/features/catalog/data/catalog_models.dart';
import 'package:techhub_app/features/guides/data/models/guides_models.dart';

part 'guides_api.g.dart';

/// Retrofit API client synchronized with FastAPI `/api/v1/guides`.
@RestApi()
abstract class GuidesApi {
  factory GuidesApi(Dio dio, {String? baseUrl}) = _GuidesApi;

  @GET(ApiEndpoints.guides)
  Future<List<RecoveryGuideDto>> getGuides({
    @Query('platform') String? platform,
    @Query('category') String? category,
    @Query('q') String? q,
    @Query('featured') bool? featured,
    @Query('difficulty') String? difficulty,
    @Query('lang') String? lang,
    @Query('sort') String? sort,
    @Query('limit') int? limit,
    @Query('offset') int? offset,
    @CancelRequest() CancelToken? cancelToken,
  });

  @GET(ApiEndpoints.guidesCategories)
  Future<List<GuideCategoryDto>> getCategories({
    @Query('lang') String? lang,
    @CancelRequest() CancelToken? cancelToken,
  });

  @GET(ApiEndpoints.guidesBrowse)
  Future<PaginatedResponse<RecoveryGuideDto>> browseGuides({
    @Query('platform') String? platform,
    @Query('category') String? category,
    @Query('q') String? q,
    @Query('featured') bool? featured,
    @Query('difficulty') String? difficulty,
    @Query('lang') String? lang,
    @Query('sort') String? sort,
    @Query('limit') int? limit,
    @Query('offset') int? offset,
    @CancelRequest() CancelToken? cancelToken,
  });

  @GET(ApiEndpoints.guideBySlug)
  Future<RecoveryGuideDto> getGuideBySlug(
    @Path('slug') String slug, {
    @Query('lang') String? lang,
    @CancelRequest() CancelToken? cancelToken,
  });

  @GET(ApiEndpoints.guidesMyBookmarks)
  Future<List<GuideBookmarkDto>> getMyBookmarks({
    @CancelRequest() CancelToken? cancelToken,
  });

  @PUT(ApiEndpoints.guideBookmark)
  Future<GuideBookmarkDto> putBookmark(
    @Path('slug') String slug, {
    @CancelRequest() CancelToken? cancelToken,
  });

  @DELETE(ApiEndpoints.guideBookmark)
  Future<MessageResponse> deleteBookmark(
    @Path('slug') String slug, {
    @CancelRequest() CancelToken? cancelToken,
  });

  @GET(ApiEndpoints.guidesMyProgress)
  Future<List<GuideProgressDto>> getMyProgress({
    @CancelRequest() CancelToken? cancelToken,
  });

  @PUT(ApiEndpoints.guideProgress)
  Future<GuideProgressDto> putProgress(
    @Path('slug') String slug,
    @Body() GuideProgressUpdateRequestDto body, {
    @CancelRequest() CancelToken? cancelToken,
  });
}
