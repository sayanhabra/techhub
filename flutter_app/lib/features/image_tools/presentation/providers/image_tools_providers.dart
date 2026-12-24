import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/features/image_tools/compressor/data/services/image_compressor_service.dart';
import 'package:techhub_app/features/image_tools/converter/data/services/image_converter_service.dart';
import 'package:techhub_app/features/image_tools/crop/data/services/image_crop_service.dart';
import 'package:techhub_app/features/image_tools/resizer/data/services/image_resizer_service.dart';
import 'package:techhub_app/features/image_tools/data/datasources/image_local_datasource.dart';
import 'package:techhub_app/features/image_tools/data/repositories/image_tools_repository_impl.dart';
import 'package:techhub_app/features/image_tools/data/services/image_export_adapter_service.dart';
import 'package:techhub_app/features/image_tools/data/services/image_file_service.dart';
import 'package:techhub_app/features/image_tools/data/services/image_history_adapter.dart';
import 'package:techhub_app/features/image_tools/data/services/image_metadata_service.dart';
import 'package:techhub_app/features/image_tools/data/services/image_processing_service.dart';
import 'package:techhub_app/features/image_tools/data/services/image_validation_service.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_error_code.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_processing_status.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_metadata_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_config.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_progress.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_tools_catalog_manifest.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_validation_config.dart';
import 'package:techhub_app/features/image_tools/domain/repositories/image_tools_repository.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tools_providers.dart';

// ---------------------------------------------------------------------------
// Core service & repository DI providers
// ---------------------------------------------------------------------------

final imageLocalDatasourceProvider = Provider<ImageLocalDatasource>((ref) {
  return DefaultImageLocalDatasource();
});

final imageValidationServiceProvider = Provider<ImageValidationService>((ref) {
  return const DefaultImageValidationService();
});

final imageFileServiceProvider = Provider<ImageFileService>((ref) {
  return DefaultImageFileService(
    datasource: ref.watch(imageLocalDatasourceProvider),
  );
});

final imageMetadataServiceProvider = Provider<ImageMetadataService>((ref) {
  return const DefaultImageMetadataService();
});

final imageProcessingServiceProvider = Provider<ImageProcessingService>((ref) {
  final service = DefaultImageProcessingService(
    validationService: ref.watch(imageValidationServiceProvider),
    fileService: ref.watch(imageFileServiceProvider),
  );
  ref.onDispose(() {
    service.dispose();
  });
  return service;
});

final imageCompressorServiceProvider = Provider<ImageCompressorService>((ref) {
  return ImageCompressorService(
    processingService: ref.watch(imageProcessingServiceProvider),
    fileService: ref.watch(imageFileServiceProvider),
  );
});

final imageResizerServiceProvider = Provider<ImageResizerService>((ref) {
  return ImageResizerService(
    processingService: ref.watch(imageProcessingServiceProvider),
    fileService: ref.watch(imageFileServiceProvider),
  );
});

final imageConverterServiceProvider = Provider<ImageConverterService>((ref) {
  return ImageConverterService(
    processingService: ref.watch(imageProcessingServiceProvider),
    fileService: ref.watch(imageFileServiceProvider),
  );
});

final imageCropServiceProvider = Provider<ImageCropService>((ref) {
  return ImageCropService(
    validationService: ref.watch(imageValidationServiceProvider),
    fileService: ref.watch(imageFileServiceProvider),
  );
});

final imageToolsRepositoryProvider = Provider<ImageToolsRepository>((ref) {
  return ImageToolsRepositoryImpl(
    fileService: ref.watch(imageFileServiceProvider),
    validationService: ref.watch(imageValidationServiceProvider),
    metadataService: ref.watch(imageMetadataServiceProvider),
    processingService: ref.watch(imageProcessingServiceProvider),
    compressorService: ref.watch(imageCompressorServiceProvider),
    resizerService: ref.watch(imageResizerServiceProvider),
    converterService: ref.watch(imageConverterServiceProvider),
  );
});

/// Reuses the existing [imageExportServiceProvider] (`gal` + `share_plus`).
final imageExportAdapterServiceProvider = Provider<ImageExportAdapterService>((
  ref,
) {
  return ImageExportAdapterService(
    existingExportService: ref.watch(imageExportServiceProvider),
  );
});

/// Reuses the existing [historyControllerProvider] for metadata-only tool history.
final imageHistoryAdapterProvider = Provider<ImageHistoryAdapter>((ref) {
  return ImageHistoryAdapter(ref.read(historyControllerProvider.notifier));
});

// ---------------------------------------------------------------------------
// Image selection state & controller
// ---------------------------------------------------------------------------

@immutable
class ImageSelectionState {
  const ImageSelectionState({
    this.selectedImages = const [],
    this.isSelecting = false,
    this.isValidating = false,
    this.errorMessage,
    this.skippedMessages = const [],
  });

  final List<ImageFileModel> selectedImages;
  final bool isSelecting;
  final bool isValidating;
  final String? errorMessage;
  final List<String> skippedMessages;

  bool get isEmpty => selectedImages.isEmpty;
  bool get isBusy => isSelecting || isValidating;
  int get count => selectedImages.length;

  ImageSelectionState copyWith({
    List<ImageFileModel>? selectedImages,
    bool? isSelecting,
    bool? isValidating,
    String? errorMessage,
    bool clearError = false,
    List<String>? skippedMessages,
  }) {
    return ImageSelectionState(
      selectedImages: selectedImages ?? this.selectedImages,
      isSelecting: isSelecting ?? this.isSelecting,
      isValidating: isValidating ?? this.isValidating,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      skippedMessages: skippedMessages ?? this.skippedMessages,
    );
  }
}

/// Manages single/multiple image picking, validation, deduplication, and removal.
class ImageSelectionController extends Notifier<ImageSelectionState> {
  @override
  ImageSelectionState build() => const ImageSelectionState();

  Future<ImageFileModel?> pickSingle({
    ImageValidationConfig validationConfig = const ImageValidationConfig(),
    List<String>? allowedExtensions,
    bool inspectMetadata = true,
  }) async {
    if (state.isBusy) return null;
    state = state.copyWith(
      isSelecting: true,
      clearError: true,
      skippedMessages: const [],
    );

    try {
      final repo = ref.read(imageToolsRepositoryProvider);
      final picked = await repo.pickSingleImage(
        allowedExtensions: allowedExtensions,
      );
      if (!ref.mounted) return null;
      if (picked == null) {
        state = state.copyWith(isSelecting: false);
        return null;
      }

      state = state.copyWith(isSelecting: false, isValidating: true);
      final validation = await repo.validateFile(
        picked.filePath,
        config: validationConfig,
      );
      if (!ref.mounted) return null;

      if (!validation.isValid) {
        state = state.copyWith(
          isValidating: false,
          errorMessage: validation.userMessage ?? 'Invalid image selected.',
        );
        return null;
      }

      var resultModel = picked.copyWith(format: validation.detectedFormat);
      if (inspectMetadata) {
        final metadata = await repo.extractMetadata(picked.filePath);
        if (!ref.mounted) return null;
        resultModel = resultModel.copyWith(metadata: metadata);
        ref
            .read(imageMetadataControllerProvider.notifier)
            .cacheMetadata(picked.filePath, metadata);
      }

      state = state.copyWith(
        isValidating: false,
        selectedImages: List<ImageFileModel>.unmodifiable([resultModel]),
        skippedMessages: validation.warnings,
      );
      return resultModel;
    } catch (error, stackTrace) {
      final mapped = ImageProcessingException.fromError(
        error,
        stackTrace: stackTrace,
      );
      if (ref.mounted) {
        state = state.copyWith(
          isSelecting: false,
          isValidating: false,
          errorMessage: mapped.userMessage,
        );
      }
      return null;
    }
  }

  Future<List<ImageFileModel>> pickMultiple({
    ImageValidationConfig validationConfig = const ImageValidationConfig(),
    List<String>? allowedExtensions,
    bool append = true,
    bool inspectMetadata = true,
  }) async {
    if (state.isBusy) return const [];
    state = state.copyWith(
      isSelecting: true,
      clearError: true,
      skippedMessages: const [],
    );

    try {
      final repo = ref.read(imageToolsRepositoryProvider);
      final pickedList = await repo.pickMultipleImages(
        allowedExtensions: allowedExtensions,
      );
      if (!ref.mounted) return const [];
      if (pickedList.isEmpty) {
        state = state.copyWith(isSelecting: false);
        return const [];
      }

      state = state.copyWith(isSelecting: false, isValidating: true);
      final existing = append
          ? List<ImageFileModel>.from(state.selectedImages)
          : <ImageFileModel>[];
      final seenPaths = existing.map((e) => e.filePath).toSet();
      final skipped = <String>[];
      final accepted = <ImageFileModel>[];

      for (final picked in pickedList) {
        final validation = await repo.validateFile(
          picked.filePath,
          config: validationConfig,
          existingPaths: seenPaths,
        );
        if (!ref.mounted) return const [];

        if (!validation.isValid) {
          skipped.add(
            '${picked.fileName}: ${validation.userMessage ?? 'Skipped'}',
          );
          continue;
        }

        var model = picked.copyWith(format: validation.detectedFormat);
        if (inspectMetadata) {
          try {
            final metadata = await repo.extractMetadata(picked.filePath);
            model = model.copyWith(metadata: metadata);
            ref
                .read(imageMetadataControllerProvider.notifier)
                .cacheMetadata(picked.filePath, metadata);
          } catch (error) {
            final mapped = ImageProcessingException.fromError(error);
            skipped.add('${picked.fileName}: ${mapped.userMessage}');
            continue;
          }
        }

        seenPaths.add(picked.filePath);
        accepted.add(model);
        skipped.addAll(validation.warnings);
      }

      final combined = List<ImageFileModel>.unmodifiable([
        ...existing,
        ...accepted,
      ]);
      state = state.copyWith(
        isValidating: false,
        selectedImages: combined,
        skippedMessages: List<String>.unmodifiable(skipped),
        errorMessage: accepted.isEmpty && skipped.isNotEmpty
            ? skipped.first
            : null,
      );
      return accepted;
    } catch (error, stackTrace) {
      final mapped = ImageProcessingException.fromError(
        error,
        stackTrace: stackTrace,
      );
      if (ref.mounted) {
        state = state.copyWith(
          isSelecting: false,
          isValidating: false,
          errorMessage: mapped.userMessage,
        );
      }
      return const [];
    }
  }

  void removeAt(int index) {
    if (index < 0 || index >= state.selectedImages.length) return;
    final next = List<ImageFileModel>.from(state.selectedImages)
      ..removeAt(index);
    state = state.copyWith(
      selectedImages: List<ImageFileModel>.unmodifiable(next),
      clearError: true,
    );
  }

  void clearSelection() {
    state = const ImageSelectionState();
  }
}

final imageSelectionControllerProvider =
    NotifierProvider<ImageSelectionController, ImageSelectionState>(
      ImageSelectionController.new,
    );

final selectedImagesProvider = Provider<List<ImageFileModel>>((ref) {
  return ref.watch(imageSelectionControllerProvider).selectedImages;
});

// ---------------------------------------------------------------------------
// Image metadata state & controller
// ---------------------------------------------------------------------------

class ImageMetadataController
    extends Notifier<Map<String, ImageMetadataModel>> {
  @override
  Map<String, ImageMetadataModel> build() => const {};

  void cacheMetadata(String filePath, ImageMetadataModel metadata) {
    state = Map<String, ImageMetadataModel>.unmodifiable({
      ...state,
      filePath: metadata,
    });
  }

  Future<ImageMetadataModel?> loadMetadata(String filePath) async {
    final cached = state[filePath];
    if (cached != null) return cached;
    final extracted = await ref
        .read(imageToolsRepositoryProvider)
        .extractMetadata(filePath);
    if (!ref.mounted) return extracted;
    cacheMetadata(filePath, extracted);
    return extracted;
  }

  void clear() {
    state = const {};
  }
}

final imageMetadataControllerProvider =
    NotifierProvider<ImageMetadataController, Map<String, ImageMetadataModel>>(
      ImageMetadataController.new,
    );

final imageFileMetadataProvider =
    FutureProvider.family<ImageMetadataModel, String>((ref, filePath) async {
      final cached = ref.read(imageMetadataControllerProvider)[filePath];
      if (cached != null) return cached;
      return ref.read(imageToolsRepositoryProvider).extractMetadata(filePath);
    });

// ---------------------------------------------------------------------------
// Processing lifecycle, progress, results & cancellation controller
// ---------------------------------------------------------------------------

@immutable
class ImageProcessingState {
  const ImageProcessingState({
    this.status = ImageProcessingStatus.idle,
    this.activeOperationId,
    this.progress,
    this.batchResult,
    this.errorMessage,
  });

  final ImageProcessingStatus status;
  final String? activeOperationId;
  final ImageProcessingProgress? progress;
  final ImageBatchProcessingResult? batchResult;
  final String? errorMessage;

  bool get isBusy => status.isBusy;
  bool get canCancel => status.canCancel;
  List<ImageProcessingResult> get results => batchResult?.results ?? const [];

  ImageProcessingState copyWith({
    ImageProcessingStatus? status,
    String? activeOperationId,
    bool clearActiveOperationId = false,
    ImageProcessingProgress? progress,
    bool clearProgress = false,
    ImageBatchProcessingResult? batchResult,
    bool clearBatchResult = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ImageProcessingState(
      status: status ?? this.status,
      activeOperationId: clearActiveOperationId
          ? null
          : (activeOperationId ?? this.activeOperationId),
      progress: clearProgress ? null : (progress ?? this.progress),
      batchResult: clearBatchResult ? null : (batchResult ?? this.batchResult),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Manages active image processing lifecycle, progress updates, results, and cancellation.
class ImageProcessingController extends Notifier<ImageProcessingState> {
  StreamSubscription<ImageProcessingProgress>? _progressSub;
  late final ImageToolsRepository _repository;
  String? _activeOperationId;

  @override
  ImageProcessingState build() {
    _repository = ref.read(imageToolsRepositoryProvider);
    ref.onDispose(() {
      _progressSub?.cancel();
      if (_activeOperationId != null) {
        _repository.cancelOperation(_activeOperationId!);
      }
    });
    return const ImageProcessingState();
  }

  Future<ImageBatchProcessingResult?> runBatch({
    required List<ImageFileModel> files,
    required List<ImageProcessingConfig> configs,
    required ImageItemProcessor processor,
    ImageValidationConfig? validationConfig,
  }) async {
    if (state.isBusy) return null;
    await _progressSub?.cancel();

    final repo = ref.read(imageToolsRepositoryProvider);
    final handle = repo.startBatchOperation(
      files: files,
      configs: configs,
      processor: processor,
      validationConfig: validationConfig,
    );
    _activeOperationId = handle.operationId;

    state = ImageProcessingState(
      status: ImageProcessingStatus.processing,
      activeOperationId: handle.operationId,
      progress: ImageProcessingProgress(
        operationId: handle.operationId,
        currentFileIndex: 0,
        totalFiles: files.length,
        status: ImageProcessingStatus.processing,
        percentage: 0,
      ),
    );

    _progressSub = handle.progressStream.listen((snapshot) {
      if (!ref.mounted) return;
      state = state.copyWith(status: snapshot.status, progress: snapshot);
    });

    final batchResult = await handle.result;
    await _progressSub?.cancel();
    _progressSub = null;

    if (!ref.mounted) return batchResult;

    final finalStatus = batchResult.isFullSuccess
        ? ImageProcessingStatus.completed
        : batchResult.isPartialSuccess
        ? ImageProcessingStatus.partiallyCompleted
        : ImageProcessingStatus.failed;

    state = state.copyWith(
      status: finalStatus,
      clearActiveOperationId: true,
      batchResult: batchResult,
      errorMessage: batchResult.isTotalFailure
          ? (batchResult.wasCancelled
                ? 'Operation cancelled.'
                : (batchResult.failedResults.firstOrNull?.errorMessage ??
                      'Unable to process images.'))
          : null,
    );

    return batchResult;
  }

  void cancelActiveOperation() {
    final opId = state.activeOperationId;
    if (opId == null) return;
    ref.read(imageToolsRepositoryProvider).cancelOperation(opId);
  }

  Future<void> reset() async {
    await _progressSub?.cancel();
    _progressSub = null;
    cancelActiveOperation();
    state = const ImageProcessingState();
  }
}

final imageProcessingControllerProvider =
    NotifierProvider<ImageProcessingController, ImageProcessingState>(
      ImageProcessingController.new,
    );

final imageProcessingStatusProvider = Provider<ImageProcessingStatus>((ref) {
  return ref.watch(imageProcessingControllerProvider).status;
});

final imageProcessingProgressProvider = Provider<ImageProcessingProgress?>((
  ref,
) {
  return ref.watch(imageProcessingControllerProvider).progress;
});

final imageProcessingResultsProvider = Provider<List<ImageProcessingResult>>((
  ref,
) {
  return ref.watch(imageProcessingControllerProvider).results;
});

// ---------------------------------------------------------------------------
// Gallery export & sharing controller (reuses existing ImageExportService)
// ---------------------------------------------------------------------------

@immutable
class ImageToolsExportState {
  const ImageToolsExportState({
    this.isSaving = false,
    this.isSharing = false,
    this.lastMessage,
    this.lastError,
  });

  final bool isSaving;
  final bool isSharing;
  final String? lastMessage;
  final String? lastError;

  bool get isBusy => isSaving || isSharing;

  ImageToolsExportState copyWith({
    bool? isSaving,
    bool? isSharing,
    String? lastMessage,
    bool clearMessage = false,
    String? lastError,
    bool clearError = false,
  }) {
    return ImageToolsExportState(
      isSaving: isSaving ?? this.isSaving,
      isSharing: isSharing ?? this.isSharing,
      lastMessage: clearMessage ? null : (lastMessage ?? this.lastMessage),
      lastError: clearError ? null : (lastError ?? this.lastError),
    );
  }
}

class ImageToolsExportController extends Notifier<ImageToolsExportState> {
  @override
  ImageToolsExportState build() => const ImageToolsExportState();

  Future<ImageGalleryExportOutcome?> saveToGallery({
    required String filePath,
    required String suggestedFileName,
  }) async {
    if (state.isSaving) return null;
    state = state.copyWith(
      isSaving: true,
      clearMessage: true,
      clearError: true,
    );
    final outcome = await ref
        .read(imageExportAdapterServiceProvider)
        .saveToGallery(
          filePath: filePath,
          suggestedFileName: suggestedFileName,
        );
    if (!ref.mounted) return outcome;
    state = state.copyWith(
      isSaving: false,
      lastMessage: outcome.isSuccess ? outcome.message : null,
      lastError: outcome.isSuccess ? null : outcome.message,
    );
    return outcome;
  }

  Future<ImageBatchGalleryExportOutcome?> saveMultipleToGallery(
    List<({String filePath, String suggestedFileName})> items,
  ) async {
    if (state.isSaving) return null;
    state = state.copyWith(
      isSaving: true,
      clearMessage: true,
      clearError: true,
    );
    final outcome = await ref
        .read(imageExportAdapterServiceProvider)
        .saveMultipleToGallery(items);
    if (!ref.mounted) return outcome;
    state = state.copyWith(
      isSaving: false,
      lastMessage: outcome.failedCount == 0 ? outcome.message : null,
      lastError: outcome.failedCount > 0 ? outcome.message : null,
    );
    return outcome;
  }

  Future<ImageMultiShareOutcome?> shareImages({
    required List<String> filePaths,
    String? text,
  }) async {
    if (state.isSharing) return null;
    state = state.copyWith(
      isSharing: true,
      clearMessage: true,
      clearError: true,
    );
    final outcome = await ref
        .read(imageExportAdapterServiceProvider)
        .shareMultipleImages(filePaths: filePaths, text: text);
    if (!ref.mounted) return outcome;
    state = state.copyWith(
      isSharing: false,
      lastMessage: outcome.isSuccess || outcome.isCancelled
          ? outcome.message
          : null,
      lastError: !outcome.isSuccess && !outcome.isCancelled
          ? outcome.message
          : null,
    );
    return outcome;
  }

  void clearFeedback() {
    state = const ImageToolsExportState();
  }
}

/// Canonical metadata manifest for all 7 Phase 11 Image Tools.
final imageToolsCatalogProvider = Provider<List<ImageToolCatalogEntry>>((ref) {
  return ImageToolsCatalogManifest.all;
});

final imageToolsExportControllerProvider =
    NotifierProvider<ImageToolsExportController, ImageToolsExportState>(
      ImageToolsExportController.new,
    );
