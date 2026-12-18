import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/features/sync/data/sync_models.dart';

part 'sync_api.g.dart';

/// Retrofit API client synchronized with FastAPI `/api/v1/sync`.
@RestApi()
abstract class SyncApi {
  factory SyncApi(Dio dio, {String? baseUrl}) = _SyncApi;

  @GET(ApiEndpoints.syncFavorites)
  Future<List<FavoriteOutDto>> getFavorites({
    @Query('target_type') String? targetType,
    @CancelRequest() CancelToken? cancelToken,
  });

  @PUT(ApiEndpoints.syncFavorites)
  Future<FavoriteOutDto> putFavorite(
    @Body() FavoriteUpsertDto body, {
    @CancelRequest() CancelToken? cancelToken,
  });

  @DELETE('${ApiEndpoints.syncFavorites}/{target_type}/{target_id}')
  Future<SyncMessageResponseDto> deleteFavorite(
    @Path('target_type') String targetType,
    @Path('target_id') String targetId, {
    @CancelRequest() CancelToken? cancelToken,
  });

  @GET(ApiEndpoints.syncNotes)
  Future<List<NoteOutDto>> getNotes({
    @Query('include_deleted') bool includeDeleted = true,
    @CancelRequest() CancelToken? cancelToken,
  });

  @POST(ApiEndpoints.syncNotesBatch)
  Future<List<NoteOutDto>> syncNotesBatch(
    @Body() Map<String, dynamic> body, {
    @CancelRequest() CancelToken? cancelToken,
  });

  @POST(ApiEndpoints.syncHistory)
  Future<ToolHistoryOutDto> postHistory(
    @Body() ToolHistoryCreateDto body, {
    @CancelRequest() CancelToken? cancelToken,
  });

  @DELETE(ApiEndpoints.syncHistory)
  Future<SyncMessageResponseDto> clearHistory({
    @CancelRequest() CancelToken? cancelToken,
  });
}
