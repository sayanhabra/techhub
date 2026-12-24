import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/pdf_summary_entities.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/providers/document_lab_providers.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/features/pdf_tools/core/exceptions/pdf_processing_exception.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_file_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_metadata_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_validation_service.dart';

/// Default client-side PDF upload cap matching backend `AI_PDF_SUMMARY_MAX_FILE_MB`.
const int kPdfSummaryMaxUploadBytes = 10 * 1024 * 1024;
const String kPdfSummaryToolId = 'ai-doc-pdf-summary';

/// Reuses existing TechHub+ PDF file picker, validator, and metadata services.
final documentLabPdfFileServiceProvider = Provider<PdfFileService>(
  (ref) => DefaultPdfFileService(),
);

final documentLabPdfValidationServiceProvider = Provider<PdfValidationService>(
  (ref) => const DefaultPdfValidationService(
    maxFileSizeBytes: kPdfSummaryMaxUploadBytes,
  ),
);

final documentLabPdfMetadataServiceProvider = Provider<PdfMetadataService>(
  (ref) => DefaultPdfMetadataService(
    validationService: ref.watch(documentLabPdfValidationServiceProvider),
  ),
);

/// Riverpod controller orchestrating AI PDF Summary selection, configuration,
/// explicit upload (with CancelToken), and Drift history persistence.
class PdfSummaryController extends Notifier<PdfSummaryState> {
  CancelToken? _activeCancelToken;

  @override
  PdfSummaryState build() {
    ref.onDispose(() {
      _activeCancelToken?.cancel('Controller disposed');
      _activeCancelToken = null;
    });
    return const PdfSummaryState();
  }

  /// Selects and validates a PDF locally. NEVER uploads automatically.
  Future<void> pickPdf() async {
    if (state.step == PdfSummaryStep.processing ||
        state.step == PdfSummaryStep.picking) {
      return;
    }

    state = state.copyWith(
      step: PdfSummaryStep.picking,
      clearError: true,
    );

    try {
      final fileService = ref.read(documentLabPdfFileServiceProvider);
      final picked = await fileService.pickPdfFiles(allowMultiple: false);
      if (!ref.mounted) return;

      if (picked.isEmpty) {
        state = state.copyWith(
          step: state.selectedDocument != null
              ? PdfSummaryStep.ready
              : PdfSummaryStep.idle,
          clearError: true,
        );
        return;
      }

      final file = picked.first;
      final metadataService = ref.read(documentLabPdfMetadataServiceProvider);

      int? pageCount;
      bool isEncrypted = false;
      int sizeBytes = file.sizeBytes ?? 0;

      try {
        final doc = await metadataService.inspectDocument(
          file.path,
          includePageDetails: false,
        );
        pageCount = doc.pageCount;
        isEncrypted = doc.isEncrypted;
        sizeBytes = doc.fileSizeBytes;
      } on PdfProcessingException catch (pdfError) {
        if (!ref.mounted) return;
        final isEncryptionIssue =
            pdfError.code == PdfErrorCode.passwordRequired ||
            pdfError.code == PdfErrorCode.incorrectPassword;
        if (isEncryptionIssue) {
          isEncrypted = true;
          if (sizeBytes <= 0) {
            sizeBytes = await fileService.getFileSizeBytes(file.path);
          }
        } else {
          state = state.copyWith(
            step: PdfSummaryStep.error,
            errorMessage: pdfError.userMessage,
            errorCode: pdfError.code.name,
            clearDocument: true,
          );
          return;
        }
      }

      if (!ref.mounted) return;

      state = state.copyWith(
        step: isEncrypted ? PdfSummaryStep.error : PdfSummaryStep.ready,
        selectedDocument: SelectedPdfDocument(
          filePath: file.path,
          fileName: file.name,
          fileSizeBytes: sizeBytes,
          pageCount: pageCount,
          isEncrypted: isEncrypted,
        ),
        clearResult: true,
        errorMessage: isEncrypted
            ? 'Password-protected PDFs cannot be summarized. Please unlock the file first.'
            : null,
        errorCode: isEncrypted ? 'PDF_ENCRYPTED' : null,
        clearError: !isEncrypted,
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        step: PdfSummaryStep.error,
        errorMessage: error is PdfProcessingException
            ? error.userMessage
            : null,
        errorCode: error is PdfProcessingException
            ? error.code.name
            : 'PICK_FAILED',
      );
    }
  }

  void removeSelectedFile() {
    if (state.step == PdfSummaryStep.processing) return;
    state = PdfSummaryState(config: state.config);
  }

  void updateConfig(PdfSummaryConfig config) {
    state = state.copyWith(config: config);
  }

  void setDefaultLanguageIfUnset(String localeCode, List<String> supported) {
    if (state.config.outputLanguageCode == localeCode) return;
    if (!supported.contains(localeCode)) return;
    state = state.copyWith(
      config: state.config.copyWith(outputLanguageCode: localeCode),
    );
  }

  /// Explicitly uploads the selected PDF and runs AI summarization.
  ///
  /// Requires user confirmation via button tap and authenticated session.
  /// Never automatically retries on failure to prevent duplicate billing.
  Future<void> generateSummary({required String localizedToolName}) async {
    final doc = state.selectedDocument;
    if (doc == null || !state.canGenerate) return;

    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated) {
      state = state.copyWith(
        step: PdfSummaryStep.error,
        errorMessage: 'Please sign in to run AI PDF Summary.',
        errorCode: 'AUTH_REQUIRED',
      );
      return;
    }

    _activeCancelToken?.cancel('Superseded');
    final cancelToken = CancelToken();
    _activeCancelToken = cancelToken;

    state = state.copyWith(
      step: PdfSummaryStep.processing,
      clearResult: true,
      clearError: true,
    );

    final startedAt = DateTime.now();

    try {
      final result = await ref
          .read(documentLabRemoteDatasourceProvider)
          .summarizePdf(
            document: doc,
            config: state.config,
            cancelToken: cancelToken,
          );
      if (!ref.mounted) return;

      _activeCancelToken = null;
      ref.invalidate(documentLabCreditBalanceProvider);

      // Persist completed run summary metadata in existing Drift history (no PDF content).
      try {
        await ref.read(historyControllerProvider.notifier).recordSuccess(
          slug: kPdfSummaryToolId,
          toolName: localizedToolName,
          summary:
              '${result.metadata.pageCount}p • ${result.summaryMode.apiValue} • ${result.metadata.fileName}',
          durationMs: DateTime.now().difference(startedAt).inMilliseconds,
        );
      } catch (_) {
        // Non-fatal history write error must not discard completed summary.
      }

      if (!ref.mounted) return;
      state = state.copyWith(
        step: PdfSummaryStep.completed,
        result: result,
        clearError: true,
      );
    } on DioException catch (dioError) {
      if (!ref.mounted) return;
      _activeCancelToken = null;

      if (dioError.type == DioExceptionType.cancel ||
          cancelToken.isCancelled) {
        state = state.copyWith(
          step: PdfSummaryStep.cancelled,
          clearError: true,
        );
        return;
      }

      final inner = dioError.error;
      String? code;
      String message = 'PDF summarization failed. Please try again.';

      final data = dioError.response?.data;
      if (data is Map && data['error'] is Map) {
        final errMap = Map<String, dynamic>.from(data['error'] as Map);
        code = errMap['code'] as String?;
        final serverMsg = errMap['message'] as String?;
        if (serverMsg != null && serverMsg.trim().isNotEmpty) {
          message = serverMsg.trim();
        }
      } else if (inner is ApiException) {
        message = inner.message;
        code = inner.type.name;
      }

      state = state.copyWith(
        step: PdfSummaryStep.error,
        errorMessage: message,
        errorCode: code ?? 'SUMMARY_ERROR',
      );
    } catch (error) {
      if (!ref.mounted) return;
      _activeCancelToken = null;
      state = state.copyWith(
        step: PdfSummaryStep.error,
        errorMessage: error is ApiException
            ? error.message
            : 'PDF summarization failed. Please try again.',
        errorCode: 'SUMMARY_ERROR',
      );
    }
  }

  void cancelProcessing() {
    if (_activeCancelToken != null && !_activeCancelToken!.isCancelled) {
      _activeCancelToken!.cancel('User cancelled PDF summary');
    }
    _activeCancelToken = null;
    if (state.step == PdfSummaryStep.processing) {
      state = state.copyWith(
        step: PdfSummaryStep.cancelled,
        clearError: true,
      );
    }
  }

  void backToInput() {
    state = state.copyWith(
      step: state.selectedDocument != null
          ? PdfSummaryStep.ready
          : PdfSummaryStep.idle,
      clearResult: true,
      clearError: true,
    );
  }
}

final pdfSummaryControllerProvider =
    NotifierProvider<PdfSummaryController, PdfSummaryState>(
      PdfSummaryController.new,
    );
