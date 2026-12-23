import 'dart:async';

import 'package:techhub_app/features/pdf_tools/core/enums/pdf_processing_status.dart';
import 'package:techhub_app/features/pdf_tools/core/exceptions/pdf_processing_exception.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_document_model.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_operation_model.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_processing_progress.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_processing_result.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_file_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_metadata_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_validation_service.dart';

/// Cooperative cancellation token checked between processing steps.
class PdfCancellationToken {
  bool _isCancelled = false;

  bool get isCancelled => _isCancelled;

  void cancel() {
    _isCancelled = true;
  }

  void throwIfCancelled() {
    if (_isCancelled) {
      throw PdfProcessingException.cancelled();
    }
  }
}

/// Handle representing an active PDF operation with live progress, result, and cancellation.
class PdfOperationTask {
  const PdfOperationTask({
    required this.operationId,
    required this.progressStream,
    required this.result,
    required this.cancel,
  });

  final String operationId;
  final Stream<PdfProcessingProgress> progressStream;
  final Future<PdfProcessingResult> result;
  final void Function() cancel;
}

typedef PdfOperationExecutor =
    Future<PdfProcessingResult> Function(
      PdfCancellationToken token,
      void Function(PdfProcessingProgress progress) reportProgress,
    );

/// Unified PDF processing contract used by all Phase 10.2+ PDF tools.
abstract interface class PdfProcessingService {
  Future<PdfValidationReport> validatePdf(String filePath);

  Future<PdfDocumentModel> getDocumentInfo(
    String filePath, {
    String? password,
    bool includePageDetails = false,
  });

  Future<int> getPageCount(String filePath, {String? password});

  /// Starts a tracked PDF operation managing validation, timing, progress events,
  /// cooperative cancellation, temp cleanup on error, and safe error mapping.
  PdfOperationTask startOperation({
    required PdfOperationModel operation,
    required PdfOperationExecutor executor,
    bool validatePdfInputs = true,
  });

  void cancelOperation(String operationId);

  Future<void> dispose();
}

class DefaultPdfProcessingService implements PdfProcessingService {
  DefaultPdfProcessingService({
    required this._validationService,
    required this._metadataService,
    required this._fileService,
  });

  final PdfValidationService _validationService;
  final PdfMetadataService _metadataService;
  final PdfFileService _fileService;

  final Map<String, PdfCancellationToken> _activeTokens = {};
  final List<StreamController<PdfProcessingProgress>> _activeControllers = [];

  @override
  Future<PdfValidationReport> validatePdf(String filePath) {
    return _validationService.validateFile(filePath);
  }

  @override
  Future<PdfDocumentModel> getDocumentInfo(
    String filePath, {
    String? password,
    bool includePageDetails = false,
  }) {
    return _metadataService.inspectDocument(
      filePath,
      password: password,
      includePageDetails: includePageDetails,
    );
  }

  @override
  Future<int> getPageCount(String filePath, {String? password}) {
    return _metadataService.getPageCount(filePath, password: password);
  }

  @override
  PdfOperationTask startOperation({
    required PdfOperationModel operation,
    required PdfOperationExecutor executor,
    bool validatePdfInputs = true,
  }) {
    final opId = operation.operationId.trim().isEmpty
        ? 'pdf_op_${DateTime.now().microsecondsSinceEpoch}'
        : operation.operationId;
    final token = PdfCancellationToken();
    _activeTokens[opId] = token;

    final progressController =
        StreamController<PdfProcessingProgress>.broadcast();
    _activeControllers.add(progressController);

    void emit(PdfProcessingProgress progress) {
      if (!progressController.isClosed) {
        progressController.add(progress);
      }
    }

    Future<PdfProcessingResult> run() async {
      final sw = Stopwatch()..start();
      try {
        if (validatePdfInputs) {
          emit(
            PdfProcessingProgress(
              operationId: opId,
              progress: 0.05,
              totalSteps: operation.inputPaths.length,
              completedSteps: 0,
              status: PdfProcessingStatus.validating,
              statusMessage: 'Validating input PDF files...',
            ),
          );
          for (var i = 0; i < operation.inputPaths.length; i++) {
            token.throwIfCancelled();
            await _validationService.validateFile(operation.inputPaths[i]);
          }
        }

        token.throwIfCancelled();
        emit(
          PdfProcessingProgress(
            operationId: opId,
            progress: 0.1,
            totalSteps: operation.inputPaths.length,
            completedSteps: 0,
            status: PdfProcessingStatus.processing,
            statusMessage: 'Processing PDF...',
          ),
        );

        final rawResult = await executor(token, emit);
        token.throwIfCancelled();
        sw.stop();

        final finalResult = rawResult.copyWith(
          durationMs: sw.elapsedMilliseconds,
        );
        emit(
          PdfProcessingProgress(
            operationId: opId,
            progress: finalResult.isSuccess ? 1.0 : 0.0,
            totalSteps: 1,
            completedSteps: finalResult.isSuccess ? 1 : 0,
            status: finalResult.isSuccess
                ? PdfProcessingStatus.completed
                : PdfProcessingStatus.failed,
            statusMessage: finalResult.isSuccess
                ? 'Completed'
                : finalResult.errorMessage,
          ),
        );
        return finalResult;
      } catch (error, stackTrace) {
        sw.stop();
        final pdfException = PdfProcessingException.fromError(
          error,
          stackTrace: stackTrace,
        );
        final isCancelled = pdfException.code == PdfErrorCode.cancelled;
        emit(
          PdfProcessingProgress(
            operationId: opId,
            progress: 0,
            totalSteps: 1,
            completedSteps: 0,
            status: isCancelled
                ? PdfProcessingStatus.cancelled
                : PdfProcessingStatus.failed,
            statusMessage: pdfException.userMessage,
          ),
        );
        return PdfProcessingResult.failure(
          pdfException,
          durationMs: sw.elapsedMilliseconds,
        );
      } finally {
        _activeTokens.remove(opId);
        _activeControllers.remove(progressController);
        await progressController.close();
      }
    }

    // Trigger asynchronous execution immediately so result future resolves independently.
    final resultFuture = run();

    return PdfOperationTask(
      operationId: opId,
      progressStream: progressController.stream,
      result: resultFuture,
      cancel: () => cancelOperation(opId),
    );
  }

  @override
  void cancelOperation(String operationId) {
    _activeTokens[operationId]?.cancel();
  }

  @override
  Future<void> dispose() async {
    for (final token in _activeTokens.values) {
      token.cancel();
    }
    _activeTokens.clear();
    for (final controller in List<StreamController<PdfProcessingProgress>>.from(
      _activeControllers,
    )) {
      if (!controller.isClosed) {
        await controller.close();
      }
    }
    _activeControllers.clear();
    await _fileService.clearWorkingTempCache();
  }
}
