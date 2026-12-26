import 'package:dio/dio.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/dio_logger.dart';
import 'package:techhub_app/core/network/retry_interceptor.dart';

/// Datasource for Phase 16.7 alt text & social/poster creative text APIs.
///
/// Reuses the shared authenticated [Dio] client with auto-retry disabled on
/// billed POST requests and private payload logging enabled.
class VisionCreativeRemoteDatasource {
  const VisionCreativeRemoteDatasource(this._dio);

  final Dio _dio;

  Options get _billedOptions => Options(
    sendTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 45),
    extra: const {
      RetryInterceptor.disableRetryExtra: true,
      DioLogger.privatePayload: true,
    },
  );

  Future<Map<String, dynamic>> generateAltText({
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
      ApiEndpoints.aiVisionAltText,
      data: form,
      options: _billedOptions,
      cancelToken: cancelToken,
    );
    return res.data ?? (throw const FormatException('Empty alt text response'));
  }

  Future<Map<String, dynamic>> generateCreativeText({
    required String creativeType,
    required String topic,
    String language = 'en',
    String tone = 'friendly',
    CancelToken? cancelToken,
  }) async {
    final form = FormData.fromMap({
      'creative_type': creativeType,
      'topic': topic,
      'language': language,
      'tone': tone,
    });
    final res = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiVisionCreativeText,
      data: form,
      options: _billedOptions,
      cancelToken: cancelToken,
    );
    return res.data ??
        (throw const FormatException('Empty creative text response'));
  }
}
