import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/network/auth_models.dart';
import 'package:techhub_app/core/storage/secure_token_storage.dart';

/// Handles Bearer token injection, single-flight token refresh on `401`,
/// request retry, and token cleanup on unrecoverable refresh failure.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._dio,
    required this._tokenStorage,
    this._onSessionExpired,
  });

  static const String skipAuthHeaderExtra = '_skipAuthHeader';
  static const String skipAuthRefreshExtra = '_skipAuthRefresh';
  static const String retriedExtra = '_authRetried';
  static const String usedAccessTokenExtra = '_usedAccessToken';

  final Dio _dio;
  final TokenStorage _tokenStorage;
  final VoidCallback? _onSessionExpired;

  Future<String?>? _refreshInFlight;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final skipHeader =
        options.extra[skipAuthHeaderExtra] == true ||
        ApiEndpoints.isRefreshExcluded(options.path);

    if (!skipHeader && !options.headers.containsKey('Authorization')) {
      final token = await _tokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
        options.extra[usedAccessTokenExtra] = token;
      }
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final options = err.requestOptions;

    final isExcluded =
        options.extra[skipAuthRefreshExtra] == true ||
        options.extra[retriedExtra] == true ||
        ApiEndpoints.isRefreshExcluded(options.path);

    if (statusCode != 401 || isExcluded) {
      handler.next(err);
      return;
    }

    final failedToken = options.extra[usedAccessTokenExtra] as String?;
    final newAccessToken = await _getOrRefreshAccessToken(failedToken);

    if (newAccessToken == null || newAccessToken.isEmpty) {
      handler.next(err);
      return;
    }

    final retryHeaders = Map<String, dynamic>.from(options.headers)
      ..['Authorization'] = 'Bearer $newAccessToken';
    final retryExtra = Map<String, dynamic>.from(options.extra)
      ..[retriedExtra] = true
      ..[usedAccessTokenExtra] = newAccessToken;

    final retryOptions = options.copyWith(
      headers: retryHeaders,
      extra: retryExtra,
    );

    try {
      final response = await _dio.fetch<dynamic>(retryOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<String?> _getOrRefreshAccessToken(String? failedWithToken) {
    final inFlight = _refreshInFlight;
    if (inFlight != null) {
      return inFlight;
    }

    final future = _performRefresh(failedWithToken);
    _refreshInFlight = future;
    return future.whenComplete(() {
      if (identical(_refreshInFlight, future)) {
        _refreshInFlight = null;
      }
    });
  }

  Future<String?> _performRefresh(String? failedWithToken) async {
    // If another request already rotated the access token before this error
    // handler ran, reuse the newly stored token instead of reusing an old refresh token.
    final currentAccessToken = await _tokenStorage.getAccessToken();
    if (currentAccessToken != null &&
        currentAccessToken.isNotEmpty &&
        failedWithToken != null &&
        currentAccessToken != failedWithToken) {
      return currentAccessToken;
    }

    final refreshToken = await _tokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _clearSession();
      return null;
    }

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.refresh,
        data: RefreshRequest(refreshToken: refreshToken).toJson(),
        options: Options(
          extra: const {skipAuthHeaderExtra: true, skipAuthRefreshExtra: true},
        ),
      );

      final payload = response.data;
      if (payload == null) {
        await _clearSession();
        return null;
      }

      final tokens = TokenPairResponse.fromJson(payload);
      await _tokenStorage.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      return tokens.accessToken;
    } on DioException catch (refreshError) {
      final status = refreshError.response?.statusCode;
      // Clear local credentials on unrecoverable auth/validation rejection.
      if (status != null &&
          (status == 400 || status == 401 || status == 403 || status == 422)) {
        await _clearSession();
      }
      return null;
    } catch (_) {
      await _clearSession();
      return null;
    }
  }

  Future<void> _clearSession() async {
    await _tokenStorage.clearTokens();
    _onSessionExpired?.call();
  }
}

/// Converts raw [DioException] errors into sanitized [ApiException] values.
class ErrorMappingInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final mapped = ApiException.fromDioException(err);
    handler.next(err.copyWith(error: mapped));
  }
}

/// Development-only logger that prints path, status, and request ID while
/// strictly redacting authorization headers and token values.
class SafeLoggingInterceptor extends Interceptor {
  SafeLoggingInterceptor({void Function(String line)? logSink})
    : _logSink = logSink ?? debugPrint;

  final void Function(String line) _logSink;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logSink('[API] --> ${options.method} ${options.path}');
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final requestId = response.headers.value('x-request-id') ?? '-';
    _logSink(
      '[API] <-- ${response.statusCode} ${response.requestOptions.method} '
      '${response.requestOptions.path} (request_id=$requestId)',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final status = err.response?.statusCode ?? 'NETWORK';
    final requestId = err.response?.headers.value('x-request-id') ?? '-';
    _logSink(
      '[API] <-- ERROR $status ${err.requestOptions.method} '
      '${err.requestOptions.path} (request_id=$requestId)',
    );
    handler.next(err);
  }
}
