import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/auth_models.dart';
import 'package:techhub_app/features/sync/data/sync_models.dart';

part 'sync_api.g.dart';

/// Retrofit API client synchronized with FastAPI `/api/v1/sync` and `/api/v1/users/me/preferences`.
@RestApi()
abstract class SyncApi {
  factory SyncApi(Dio dio, {String? baseUrl}) = _SyncApi;

  @GET(ApiEndpoints.syncFavorites)
  Future<List<FavoriteOutDto>> getFavorites({
    @Query('target_type') String? targetType,
    @Query('since') String? since,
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
    @Query('since') String? since,
    @CancelRequest() CancelToken? cancelToken,
  });

  @POST(ApiEndpoints.syncNotesBatch)
  Future<List<NoteOutDto>> syncNotesBatch(
    @Body() Map<String, dynamic> body, {
    @CancelRequest() CancelToken? cancelToken,
  });

  @POST(ApiEndpoints.syncNotesSync)
  Future<NoteSyncResponseDto> syncNotesOptimistic(
    @Body() Map<String, dynamic> body, {
    @CancelRequest() CancelToken? cancelToken,
  });

  @GET(ApiEndpoints.syncHistory)
  Future<PaginatedResponse<ToolHistoryOutDto>> getHistory({
    @Query('limit') int limit = 50,
    @Query('offset') int offset = 0,
    @Query('since') String? since,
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

  @GET(ApiEndpoints.userPreferences)
  Future<UserPreferenceOutDto> getPreferences({
    @CancelRequest() CancelToken? cancelToken,
  });

  @PATCH(ApiEndpoints.userPreferences)
  Future<UserPreferenceOutDto> patchPreferences(
    @Body() UpdatePreferencesRequestDto body, {
    @CancelRequest() CancelToken? cancelToken,
  });
}
