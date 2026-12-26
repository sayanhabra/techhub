import 'package:dio/dio.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/dio_logger.dart';
import 'package:techhub_app/core/network/retry_interceptor.dart';

/// Multipart datasource for Phase 16.3 AI Vision Intelligence endpoints.
///
/// Reuses the shared authenticated [Dio] client, disables automatic retries on
/// billed POST requests, and prevents logging raw image/response payloads.
class VisionIntelligenceRemoteDatasource {
  const VisionIntelligenceRemoteDatasource(this._dio);

  final Dio _dio;

  Options get _billedOptions => Options(
    sendTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 45),
    extra: const {
      RetryInterceptor.disableRetryExtra: true,
      DioLogger.privatePayload: true,
    },
  );

  Future<Map<String, dynamic>> analyzeImage({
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
      ApiEndpoints.aiVisionAnalyze,
      data: form,
      options: _billedOptions,
      cancelToken: cancelToken,
    );
    return res.data ?? (throw const FormatException('Empty vision response'));
  }

  Future<Map<String, dynamic>> captionImage({
    required String filePath,
    required String fileName,
    String language = 'en',
    String style = 'short',
    int count = 1,
    CancelToken? cancelToken,
  }) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
      'language': language,
      'style': style,
      'count': count,
    });
    final res = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiVisionCaption,
      data: form,
      options: _billedOptions,
      cancelToken: cancelToken,
    );
    return res.data ?? (throw const FormatException('Empty caption response'));
  }

  Future<Map<String, dynamic>> askQuestion({
    required String filePath,
    required String fileName,
    required String question,
    String language = 'en',
    String historySummary = '',
    CancelToken? cancelToken,
  }) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
      'question': question,
      'language': language,
      'history_summary': historySummary,
    });
    final res = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiVisionAsk,
      data: form,
      options: _billedOptions,
      cancelToken: cancelToken,
    );
    return res.data ?? (throw const FormatException('Empty Q&A response'));
  }

  Future<Map<String, dynamic>> analyzeScene({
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
      ApiEndpoints.aiVisionScene,
      data: form,
      options: _billedOptions,
      cancelToken: cancelToken,
    );
    return res.data ?? (throw const FormatException('Empty scene response'));
  }
}
