import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/pdf_tools/core/enums/pdf_operation_type.dart';
import 'package:techhub_app/features/pdf_tools/core/enums/pdf_processing_status.dart';
import 'package:techhub_app/features/pdf_tools/core/exceptions/pdf_processing_exception.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_document_model.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_operation_model.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_processing_progress.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_processing_result.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_file_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_metadata_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_processing_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_validation_service.dart';
import 'package:techhub_app/features/pdf_tools/data/repositories/pdf_repository_impl.dart';
import 'package:techhub_app/features/pdf_tools/domain/repositories/pdf_repository.dart';

/// Core PDF foundation service providers registered on the existing Riverpod graph.
final pdfValidationServiceProvider = Provider<PdfValidationService>((ref) {
  return const DefaultPdfValidationService();
});

final pdfFileServiceProvider = Provider<PdfFileService>((ref) {
  return DefaultPdfFileService();
});

final pdfMetadataServiceProvider = Provider<PdfMetadataService>((ref) {
  return DefaultPdfMetadataService(
    validationService: ref.watch(pdfValidationServiceProvider),
  );
});

final pdfProcessingServiceProvider = Provider<PdfProcessingService>((ref) {
  final service = DefaultPdfProcessingService(
    validationService: ref.watch(pdfValidationServiceProvider),
    metadataService: ref.watch(pdfMetadataServiceProvider),
    fileService: ref.watch(pdfFileServiceProvider),
  );
  ref.onDispose(() {
    service.dispose();
  });
  return service;
});

final pdfRepositoryProvider = Provider<PdfRepository>((ref) {
  return PdfRepositoryImpl(
    fileService: ref.watch(pdfFileServiceProvider),
    validationService: ref.watch(pdfValidationServiceProvider),
    metadataService: ref.watch(pdfMetadataServiceProvider),
    processingService: ref.watch(pdfProcessingServiceProvider),
  );
});

/// Shared state snapshot for PDF foundation controller consumers in Phase 10.2+.
@immutable
class PdfControllerState {
  const PdfControllerState({
    this.isBusy = false,
    this.activeOperationId,
    this.inspectedDocument,
    this.progress,
    this.lastResult,
    this.error,
  });

  final bool isBusy;
  final String? activeOperationId;
  final PdfDocumentModel? inspectedDocument;
  final PdfProcessingProgress? progress;
  final PdfProcessingResult? lastResult;
  final PdfProcessingException? error;

  PdfControllerState copyWith({
    bool? isBusy,
    String? activeOperationId,
    bool clearActiveOperationId = false,
    PdfDocumentModel? inspectedDocument,
    bool clearInspectedDocument = false,
    PdfProcessingProgress? progress,
    PdfProcessingResult? lastResult,
    bool clearLastResult = false,
    PdfProcessingException? error,
    bool clearError = false,
  }) {
    return PdfControllerState(
      isBusy: isBusy ?? this.isBusy,
      activeOperationId: clearActiveOperationId
          ? null
          : (activeOperationId ?? this.activeOperationId),
      inspectedDocument: clearInspectedDocument
          ? null
          : (inspectedDocument ?? this.inspectedDocument),
      progress: progress ?? this.progress,
      lastResult: clearLastResult ? null : (lastResult ?? this.lastResult),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Reusable Riverpod controller managing PDF document inspection, operation lifecycle,
/// progress stream subscriptions, and cooperative cancellation for Phase 10.2+ tools.
class PdfProcessingController extends Notifier<PdfControllerState> {
  StreamSubscription<PdfProcessingProgress>? _progressSub;

  @override
  PdfControllerState build() {
    ref.onDispose(() {
      _progressSub?.cancel();
      final activeId = state.activeOperationId;
      if (activeId != null) {
        ref.read(pdfRepositoryProvider).cancelOperation(activeId);
      }
    });
    return const PdfControllerState();
  }

  /// Validates and inspects a PDF file, populating [PdfControllerState.inspectedDocument].
  Future<PdfDocumentModel?> inspectPdf(
    String filePath, {
    String? password,
    bool includePageDetails = false,
  }) async {
    if (state.isBusy) return null;
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final doc = await ref
          .read(pdfRepositoryProvider)
          .inspectDocument(
            filePath,
            password: password,
            includePageDetails: includePageDetails,
          );
      if (!ref.mounted) return doc;
      state = state.copyWith(isBusy: false, inspectedDocument: doc);
      return doc;
    } catch (error, stackTrace) {
      final mapped = PdfProcessingException.fromError(
        error,
        stackTrace: stackTrace,
        hasSuppliedPassword: password != null && password.isNotEmpty,
      );
      if (ref.mounted) {
        state = state.copyWith(isBusy: false, error: mapped);
      }
      return null;
    }
  }

  /// Executes a tracked [PdfOperationModel] via [PdfRepository.startOperation].
  Future<PdfProcessingResult?> runOperation({
    required PdfOperationModel operation,
    required PdfOperationExecutor executor,
    bool validatePdfInputs = true,
  }) async {
    if (state.isBusy) return null;

    await _progressSub?.cancel();
    final repo = ref.read(pdfRepositoryProvider);
    final task = repo.startOperation(
      operation: operation,
      executor: executor,
      validatePdfInputs: validatePdfInputs,
    );

    state = state.copyWith(
      isBusy: true,
      activeOperationId: task.operationId,
      progress: PdfProcessingProgress(
        operationId: task.operationId,
        progress: 0,
        totalSteps: operation.inputPaths.length,
        completedSteps: 0,
        status: PdfProcessingStatus.validating,
      ),
      clearLastResult: true,
      clearError: true,
    );

    _progressSub = task.progressStream.listen((progress) {
      if (ref.mounted) {
        state = state.copyWith(progress: progress);
      }
    });

    final result = await task.result;
    await _progressSub?.cancel();
    _progressSub = null;

    if (!ref.mounted) return result;
    state = state.copyWith(
      isBusy: false,
      clearActiveOperationId: true,
      lastResult: result,
      inspectedDocument: result.document ?? state.inspectedDocument,
      error: result.isSuccess
          ? null
          : PdfProcessingException(
              code: result.errorCode ?? PdfErrorCode.processingFailed,
              userMessage:
                  result.errorMessage ?? 'Unable to complete PDF operation.',
            ),
    );
    return result;
  }

  void cancelActiveOperation() {
    final opId = state.activeOperationId;
    if (opId == null) return;
    ref.read(pdfRepositoryProvider).cancelOperation(opId);
  }

  Future<void> reset() async {
    await _progressSub?.cancel();
    _progressSub = null;
    cancelActiveOperation();
    state = const PdfControllerState();
  }
}

final pdfProcessingControllerProvider =
    NotifierProvider<PdfProcessingController, PdfControllerState>(
      PdfProcessingController.new,
    );

/// Convenience metadata provider exposing supported catalog tool slugs for Phase 10.2+.
abstract final class PdfSuiteCatalogMapping {
  static const Map<String, PdfOperationType> slugToOperation = {
    'image-to-pdf': PdfOperationType.imagesToPdf,
    'pdf-to-image': PdfOperationType.pdfToImages,
    'pdf-merge': PdfOperationType.mergePdf,
    'pdf-split': PdfOperationType.splitPdf,
    'pdf-compress': PdfOperationType.compressPdf,
  };
}
