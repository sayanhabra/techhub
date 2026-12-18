import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/auth_models.dart';

part 'auth_api.g.dart';

/// Retrofit client for backend authentication and current-user endpoints (`API_CONTRACT.md`).
@RestApi()
abstract class AuthApi {
  factory AuthApi(Dio dio, {String? baseUrl}) = _AuthApi;

  @POST(ApiEndpoints.register)
  Future<TokenPairResponse> register(@Body() RegisterRequest request);

  @POST(ApiEndpoints.login)
  Future<TokenPairResponse> login(@Body() LoginRequest request);

  @POST(ApiEndpoints.refresh)
  Future<TokenPairResponse> refresh(@Body() RefreshRequest request);

  @POST(ApiEndpoints.logout)
  Future<MessageResponse> logout(@Body() LogoutRequest request);

  @DELETE(ApiEndpoints.account)
  Future<MessageResponse> deleteAccount();

  @GET(ApiEndpoints.currentUser)
  Future<UserPublicDto> getCurrentUser();
}
