import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/key_points_entities.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/pdf_summary_entities.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/controllers/pdf_summary_controller.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/providers/document_lab_providers.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/features/pdf_tools/core/exceptions/pdf_processing_exception.dart';

const String kKeyPointsToolId = 'ai-doc-key-points';

/// Riverpod controller orchestrating Phase 14.4 Important Point Extractor.
class KeyPointsController extends Notifier<KeyPointsState> {
  CancelToken? _activeCancelToken;

  @override
  KeyPointsState build() {
    ref.onDispose(() {
      _activeCancelToken?.cancel('Controller disposed');
      _activeCancelToken = null;
    });
    return const KeyPointsState();
  }

  void setInputType(ExtractionInputType inputType) {
    if (state.inputType == inputType) return;
    state = state.copyWith(inputType: inputType, clearError: true);
  }

  void setPastedText(String text) {
    state = state.copyWith(pastedText: text, clearError: true);
  }

  void setCustomInstruction(String text) {
    state = state.copyWith(customInstruction: text, clearError: true);
  }

  void setOutputLanguageCode(String code) {
    if (code == 'en' || code == 'bn' || code == 'hi') {
      state = state.copyWith(outputLanguageCode: code);
    }
  }

  void selectExistingSession({
    required String sessionId,
    required String fileName,
  }) {
    state = state.copyWith(
      inputType: ExtractionInputType.documentSession,
      selectedSessionId: sessionId,
      selectedSessionName: fileName,
      clearError: true,
    );
  }

  void toggleMode(ExtractionMode mode) {
    final next = Set<ExtractionMode>.from(state.selectedModes);
    if (next.contains(mode)) {
      if (next.length > 1) {
        next.remove(mode);
      }
    } else {
      next.add(mode);
    }
    state = state.copyWith(selectedModes: next, clearError: true);
  }

  /// Selects and validates a PDF locally. NEVER uploads automatically.
  Future<void> pickPdf() async {
    if (state.step == KeyPointsStep.processing ||
        state.step == KeyPointsStep.picking) {
      return;
    }

    state = state.copyWith(step: KeyPointsStep.picking, clearError: true);

    try {
      final fileService = ref.read(documentLabPdfFileServiceProvider);
      final picked = await fileService.pickPdfFiles(allowMultiple: false);
      if (!ref.mounted) return;

      if (picked.isEmpty) {
        state = state.copyWith(step: KeyPointsStep.idle, clearError: true);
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
            step: KeyPointsStep.error,
            errorMessage: pdfError.userMessage,
            errorCode: pdfError.code.name,
            clearDocument: true,
          );
          return;
        }
      }

      if (!ref.mounted) return;
      state = state.copyWith(
        step: KeyPointsStep.idle,
        inputType: ExtractionInputType.pdf,
        selectedDocument: SelectedPdfDocument(
          filePath: file.path,
          fileName: file.name,
          fileSizeBytes: sizeBytes,
          pageCount: pageCount,
          isEncrypted: isEncrypted,
        ),
        clearError: true,
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(
        step: KeyPointsStep.error,
        errorMessage: 'Unable to open the selected PDF. Please try again.',
        errorCode: 'PICK_FAILED',
      );
    }
  }

  void removeSelectedPdf() {
    state = state.copyWith(clearDocument: true, clearError: true);
  }

  /// Explicitly triggers backend extraction for the configured input & modes.
  Future<void> extractPoints() async {
    if (!state.canGenerate) return;

    final isAuthenticated = ref.read(authControllerProvider).isAuthenticated;
    if (!isAuthenticated) {
      state = state.copyWith(
        step: KeyPointsStep.error,
        errorMessage: 'Sign in required to run Important Point Extractor.',
        errorCode: 'AUTH_REQUIRED',
      );
      return;
    }

    if (state.inputType == ExtractionInputType.pdf &&
        (state.selectedDocument?.fileSizeBytes ?? 0) >
            kPdfSummaryMaxUploadBytes) {
      state = state.copyWith(
        step: KeyPointsStep.error,
        errorMessage: 'PDF exceeds the 10 MB upload limit.',
        errorCode: 'FILE_TOO_LARGE',
      );
      return;
    }

    _cancelActiveRequest();
    final cancelToken = CancelToken();
    _activeCancelToken = cancelToken;

    state = state.copyWith(
      step: KeyPointsStep.processing,
      clearError: true,
    );

    try {
      final result = await ref
          .read(documentLabRemoteDatasourceProvider)
          .extractPoints(
            inputType: state.inputType,
            modes: state.selectedModes.toList(growable: false),
            outputLanguageCode: state.outputLanguageCode,
            document: state.selectedDocument,
            pastedText: state.pastedText,
            sessionId: state.selectedSessionId,
            customInstruction: state.customInstruction,
            cancelToken: cancelToken,
          );
      if (!ref.mounted) return;
      _activeCancelToken = null;

      state = state.copyWith(
        step: KeyPointsStep.result,
        result: result,
        clearError: true,
      );

      // Record non-sensitive activity in existing shared Drift history.
      await ref
          .read(historyControllerProvider.notifier)
          .recordSuccess(
            slug: kKeyPointsToolId,
            toolName: 'Important Point Extractor',
            summary:
                '${result.source.sourceName} — ${result.totalItems} item(s) across ${result.categories.length} category(ies)',
          );
    } on DioException catch (dioError) {
      _activeCancelToken = null;
      if (!ref.mounted) return;
      if (CancelToken.isCancel(dioError)) {
        state = state.copyWith(step: KeyPointsStep.idle, clearError: true);
        return;
      }
      final apiError = _extractApiException(dioError);
      state = state.copyWith(
        step: KeyPointsStep.error,
        errorMessage: apiError.message,
        errorCode: apiError.code,
      );
    } catch (_) {
      _activeCancelToken = null;
      if (!ref.mounted) return;
      state = state.copyWith(
        step: KeyPointsStep.error,
        errorMessage: 'Extraction failed unexpectedly. Please try again.',
        errorCode: 'EXTRACTION_FAILED',
      );
    }
  }

  void backToEditor() {
    state = state.copyWith(step: KeyPointsStep.idle, clearError: true);
  }

  void cancelActiveRequest() {
    _cancelActiveRequest();
  }

  void _cancelActiveRequest() {
    final token = _activeCancelToken;
    _activeCancelToken = null;
    if (token != null && !token.isCancelled) {
      token.cancel('Cancelled by user');
    }
  }

  ({String message, String code}) _extractApiException(DioException error) {
    final inner = error.error;
    if (inner is ApiException) {
      return (message: inner.message, code: inner.errorCode);
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return (
        message: 'The request timed out. Please check your connection.',
        code: 'TIMEOUT',
      );
    }
    if (error.type == DioExceptionType.connectionError) {
      return (
        message: 'You appear to be offline or the server is unreachable.',
        code: 'OFFLINE',
      );
    }
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final errObj = data['error'];
      if (errObj is Map<String, dynamic>) {
        final msg = errObj['message'] as String?;
        final code = errObj['code'] as String?;
        if (msg != null && msg.isNotEmpty) {
          return (message: msg, code: code ?? 'API_ERROR');
        }
      }
    }
    return (
      message: statusCode != null
          ? 'Server error ($statusCode). Please try again.'
          : 'Unable to reach AI Document Lab.',
      code: statusCode != null ? 'HTTP_$statusCode' : 'NETWORK_ERROR',
    );
  }
}

final keyPointsControllerProvider =
    NotifierProvider<KeyPointsController, KeyPointsState>(
      KeyPointsController.new,
    );
