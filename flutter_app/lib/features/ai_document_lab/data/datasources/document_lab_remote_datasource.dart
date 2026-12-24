import 'package:dio/dio.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/retry_interceptor.dart';
import 'package:techhub_app/features/ai_document_lab/data/models/document_lab_catalog_dto.dart';
import 'package:techhub_app/features/ai_document_lab/data/models/pdf_summary_dto.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/document_lab_activity.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/document_lab_catalog.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/pdf_summary_entities.dart';

/// Dio-based remote datasource for AI Document Lab catalog, PDF Summary, and credits.
class DocumentLabRemoteDatasource {
  const DocumentLabRemoteDatasource(this._dio);

  final Dio _dio;

  Future<DocumentLabFeaturesCatalog> fetchFeatures() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.aiDocumentFeatures,
    );
    return DocumentLabCatalogDto.fromJson(response.data ?? const {});
  }

  /// Reuses the existing authenticated `/api/v1/ai/credits` endpoint.
  Future<DocumentLabCreditSummary> fetchCreditBalance() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.aiCredits,
    );
    return DocumentLabCreditSummary.fromJson(response.data ?? const {});
  }

  /// Explicitly uploads a validated PDF for AI summarization.
  ///
  /// Never called automatically upon file selection. Uses caller-owned
  /// [CancelToken] and disables automatic retries to avoid duplicate billing.
  Future<PdfSummaryResult> summarizePdf({
    required SelectedPdfDocument document,
    required PdfSummaryConfig config,
    CancelToken? cancelToken,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        document.filePath,
        filename: document.fileName,
        contentType: DioMediaType('application', 'pdf'),
      ),
      'summary_mode': config.mode.apiValue,
      'output_language': config.outputLanguageCode,
      if (config.customInstruction.trim().isNotEmpty)
        'custom_instruction': config.customInstruction.trim(),
    });

    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiDocumentPdfSummary,
      data: formData,
      cancelToken: cancelToken,
      options: Options(
        receiveTimeout: const Duration(seconds: 90),
        sendTimeout: const Duration(seconds: 60),
        extra: const {RetryInterceptor.disableRetryExtra: true},
      ),
    );
    return PdfSummaryDto.fromJson(response.data ?? const {});
  }

  Future<Map<String, dynamic>> fetchJobStatus(String jobId) async {
    final path = ApiEndpoints.aiDocumentJobById.replaceAll('{job_id}', jobId);
    final response = await _dio.get<Map<String, dynamic>>(path);
    return response.data ?? const {};
  }
}
