import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:techhub_app/core/config/app_config.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/network/api_interceptors.dart';
import 'package:techhub_app/core/storage/secure_token_storage.dart';

/// Builds the single centralized [Dio] instance for the application.
Dio createDioClient({
  required AppConfig config,
  required TokenStorage tokenStorage,
  HttpClientAdapter? httpClientAdapter,
  VoidCallback? onSessionExpired,
  void Function(String line)? logSink,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: config.apiBaseUrl,
      connectTimeout: config.connectTimeout,
      receiveTimeout: config.receiveTimeout,
      sendTimeout: config.sendTimeout,
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      headers: const {Headers.acceptHeader: Headers.jsonContentType},
    ),
  );

  if (httpClientAdapter != null) {
    dio.httpClientAdapter = httpClientAdapter;
  }

  dio.interceptors.addAll([
    AuthInterceptor(
      dio: dio,
      tokenStorage: tokenStorage,
      onSessionExpired: onSessionExpired,
    ),
    ErrorMappingInterceptor(),
    if (config.enableHttpLogging) SafeLoggingInterceptor(logSink: logSink),
  ]);

  return dio;
}

/// Executes an API or repository call and propagates typed [ApiException]s.
Future<T> guardApiCall<T>(Future<T> Function() action) async {
  try {
    return await action();
  } catch (error) {
    throw ApiException.fromObject(error);
  }
}
