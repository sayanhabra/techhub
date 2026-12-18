import 'package:flutter/services.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/network/auth_models.dart';
import 'package:techhub_app/core/network/dio_client.dart';
import 'package:techhub_app/core/storage/secure_token_storage.dart';
import 'package:techhub_app/features/auth/data/auth_api.dart';
import 'package:techhub_app/features/auth/domain/auth_repository.dart';
import 'package:techhub_app/features/auth/domain/auth_user.dart';

/// Concrete [AuthRepository] backed by [AuthApi] and [TokenStorage].
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required this._authApi,
    required this._tokenStorage,
  });

  final AuthApi _authApi;
  final TokenStorage _tokenStorage;

  @override
  Future<SessionRestoreResult> restoreSession() async {
    final bool hasStoredTokens;
    try {
      hasStoredTokens = await _tokenStorage.hasTokens();
    } on MissingPluginException {
      return const SessionGuest();
    } catch (_) {
      return const SessionGuest();
    }

    if (!hasStoredTokens) {
      return const SessionGuest();
    }

    try {
      // Validate stored credentials against `/api/v1/users/me`.
      // If access token is expired, AuthInterceptor transparently rotates
      // via `/api/v1/auth/refresh` and retries `/users/me`.
      final userDto = await guardApiCall(_authApi.getCurrentUser);
      return SessionRestored(AuthUser.fromDto(userDto));
    } on ApiException catch (error) {
      if (error.type == ApiExceptionType.unauthorized ||
          error.type == ApiExceptionType.forbidden) {
        await clearLocalSession();
        return SessionExpired(
          errorCode: error.errorCode,
          message: error.message,
        );
      }

      // On transient offline/timeout errors during cold start, keep stored
      // tokens for later retry and allow offline guest usage rather than
      // falsely assuming the user is authenticated.
      return const SessionGuest();
    }
  }

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
    String? deviceName,
  }) async {
    final response = await guardApiCall(
      () => _authApi.login(
        LoginRequest(
          email: email.trim(),
          password: password,
          deviceName: deviceName,
        ),
      ),
    );
    await _persistTokens(response);
    return AuthUser.fromDto(response.user);
  }

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
    required String fullName,
    String? deviceName,
  }) async {
    final response = await guardApiCall(
      () => _authApi.register(
        RegisterRequest(
          email: email.trim(),
          password: password,
          fullName: fullName.trim(),
          deviceName: deviceName,
        ),
      ),
    );
    await _persistTokens(response);
    return AuthUser.fromDto(response.user);
  }

  @override
  Future<void> logout() async {
    try {
      final accessToken = await _tokenStorage.getAccessToken();
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (accessToken != null &&
          accessToken.isNotEmpty &&
          refreshToken != null &&
          refreshToken.isNotEmpty) {
        await guardApiCall(
          () => _authApi.logout(LogoutRequest(refreshToken: refreshToken)),
        );
      }
    } catch (_) {
      // Even if backend logout fails (offline, expired token, etc.),
      // local session credentials must always be cleared safely.
    } finally {
      await clearLocalSession();
    }
  }

  @override
  Future<void> deleteAccount() async {
    await guardApiCall(_authApi.deleteAccount);
    await clearLocalSession();
  }

  @override
  Future<void> clearLocalSession() async {
    try {
      await _tokenStorage.clearTokens();
    } on MissingPluginException {
      // Safe fallback in environments without platform secure storage plugin.
    }
  }

  Future<void> _persistTokens(TokenPairResponse response) {
    return _tokenStorage.saveTokens(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
    );
  }
}
