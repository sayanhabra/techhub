import 'package:dio/dio.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/dio_logger.dart';
import 'package:techhub_app/core/network/retry_interceptor.dart';

/// Multipart datasource for Phase 16.5 Business & E-commerce Vision APIs.
///
/// Reuses the shared authenticated [Dio] client, disables automatic retries on
/// billed POST requests, and masks payloads from logs.
class VisionCommerceRemoteDatasource {
  const VisionCommerceRemoteDatasource(this._dio);

  final Dio _dio;

  Options get _billedOptions => Options(
    sendTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 45),
    extra: const {
      RetryInterceptor.disableRetryExtra: true,
      DioLogger.privatePayload: true,
    },
  );

  Future<Map<String, dynamic>> generateProductDescription({
    required String filePath,
    required String fileName,
    String language = 'en',
    String tone = 'professional',
    Map<String, String> details = const {},
    CancelToken? cancelToken,
  }) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
      'language': language,
      'tone': tone,
      ...details,
    });
    final res = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiVisionProductDescription,
      data: form,
      options: _billedOptions,
      cancelToken: cancelToken,
    );
    return res.data ??
        (throw const FormatException('Empty product description response'));
  }

  Future<Map<String, dynamic>> generateProductListing({
    required String filePath,
    required String fileName,
    String marketplace = 'generic',
    String details = '',
    String language = 'en',
    CancelToken? cancelToken,
  }) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
      'marketplace': marketplace,
      'details': details,
      'language': language,
    });
    final res = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiVisionProductListing,
      data: form,
      options: _billedOptions,
      cancelToken: cancelToken,
    );
    return res.data ??
        (throw const FormatException('Empty product listing response'));
  }

  Future<Map<String, dynamic>> analyzeProductPhoto({
    required String filePath,
    required String fileName,
    String language = 'en',
    CancelToken? cancelToken,
  }) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
      'language': language,
    });
    final res = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiVisionProductPhoto,
      data: form,
      options: _billedOptions,
      cancelToken: cancelToken,
    );
    return res.data ??
        (throw const FormatException('Empty product photo response'));
  }

  Future<Map<String, dynamic>> generateVisualAd({
    required String filePath,
    required String fileName,
    String platform = 'instagram',
    String tone = 'friendly',
    String details = '',
    String language = 'en',
    CancelToken? cancelToken,
  }) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
      'platform': platform,
      'tone': tone,
      'details': details,
      'language': language,
    });
    final res = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiVisionVisualAd,
      data: form,
      options: _billedOptions,
      cancelToken: cancelToken,
    );
    return res.data ?? (throw const FormatException('Empty ad copy response'));
  }
}
