import 'package:dio/dio.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/dio_logger.dart';
import 'package:techhub_app/core/network/retry_interceptor.dart';

/// Multipart datasource for Phase 16.4 OCR, handwriting, translation & receipt APIs.
///
/// Reuses the shared authenticated [Dio] client, disables automatic retries on
/// billed POST requests, and masks payloads from logs (financial/personal data).
class VisionOcrRemoteDatasource {
  const VisionOcrRemoteDatasource(this._dio);

  final Dio _dio;

  Options get _billedOptions => Options(
    sendTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 45),
    extra: const {
      RetryInterceptor.disableRetryExtra: true,
      DioLogger.privatePayload: true,
    },
  );

  Future<Map<String, dynamic>> extractPrintedText({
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
      ApiEndpoints.aiVisionOcr,
      data: form,
      options: _billedOptions,
      cancelToken: cancelToken,
    );
    return res.data ?? (throw const FormatException('Empty OCR response'));
  }

  Future<Map<String, dynamic>> extractHandwriting({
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
      ApiEndpoints.aiVisionHandwriting,
      data: form,
      options: _billedOptions,
      cancelToken: cancelToken,
    );
    return res.data ??
        (throw const FormatException('Empty handwriting response'));
  }

  Future<Map<String, dynamic>> translateImage({
    required String filePath,
    required String fileName,
    String targetLanguage = 'en',
    CancelToken? cancelToken,
  }) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
      'target_language': targetLanguage,
    });
    final res = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiVisionTranslateImage,
      data: form,
      options: _billedOptions,
      cancelToken: cancelToken,
    );
    return res.data ??
        (throw const FormatException('Empty image translation response'));
  }

  Future<Map<String, dynamic>> scanReceipt({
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
      ApiEndpoints.aiVisionReceipt,
      data: form,
      options: _billedOptions,
      cancelToken: cancelToken,
    );
    return res.data ?? (throw const FormatException('Empty receipt response'));
  }

  Future<Map<String, dynamic>> extractTable({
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
      ApiEndpoints.aiVisionTable,
      data: form,
      options: _billedOptions,
      cancelToken: cancelToken,
    );
    return res.data ?? (throw const FormatException('Empty table response'));
  }
}
