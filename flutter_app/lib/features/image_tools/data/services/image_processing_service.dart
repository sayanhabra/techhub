import 'dart:async';

import 'package:techhub_app/features/image_tools/data/services/image_file_service.dart';
import 'package:techhub_app/features/image_tools/data/services/image_validation_service.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_error_code.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_processing_status.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_config.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_progress.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_validation_config.dart';
import 'package:techhub_app/features/image_tools/domain/repositories/image_tools_repository.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_file_size_formatter.dart';

/// Shared sequential processing lifecycle engine for all Phase 11 image tools.
///
/// Guarantees:
/// - Sequential execution by default so large images are not held in memory together.
/// - Unique operation IDs per run.
/// - Honest cooperative cancellation: marks state as `cancelling` while an
///   in-flight item finishes, then safely discards that cancelled item's output.
/// - Partial success reporting for batch operations.
abstract interface class ImageProcessingService {
  ImageBatchOperationHandle startBatchOperation({
    required List<ImageFileModel> files,
    required List<ImageProcessingConfig> configs,
    required ImageItemProcessor processor,
    String? operationId,
    ImageValidationConfig? validationConfig,
  });

  void cancelOperation(String operationId);

  Future<void> dispose();
}

class _ActiveImageOperation {
  _ActiveImageOperation({
    required this.token,
    required this.controller,
    required this.totalFiles,
    required this.operationId,
  });

  final ImageCancellationToken token;
  final StreamController<ImageProcessingProgress> controller;
  final int totalFiles;
  final String operationId;
  int currentIndex = 0;
  String? currentFileName;
}

class DefaultImageProcessingService implements ImageProcessingService {
  DefaultImageProcessingService({
    required ImageValidationService validationService,
    required ImageFileService fileService,
  }) : _validationService = validationService,
       _fileService = fileService;

  final ImageValidationService _validationService;
  final ImageFileService _fileService;

  final Map<String, _ActiveImageOperation> _activeOperations = {};
  int _sequenceCounter = 0;

  String _generateOperationId() {
    _sequenceCounter++;
    return 'img_op_${_sequenceCounter}_${DateTime.now().microsecondsSinceEpoch}';
  }

  @override
  ImageBatchOperationHandle startBatchOperation({
    required List<ImageFileModel> files,
    required List<ImageProcessingConfig> configs,
    required ImageItemProcessor processor,
    String? operationId,
    ImageValidationConfig? validationConfig,
  }) {
    final opId = (operationId != null && operationId.trim().isNotEmpty)
        ? operationId.trim()
        : _generateOperationId();
    final token = ImageCancellationToken();
    final controller = StreamController<ImageProcessingProgress>.broadcast();
    final active = _ActiveImageOperation(
      token: token,
      controller: controller,
      totalFiles: files.length,
      operationId: opId,
    );
    _activeOperations[opId] = active;

    void emit(ImageProcessingProgress progress) {
      if (!controller.isClosed) {
        controller.add(progress);
      }
    }

    Future<ImageBatchProcessingResult> run() async {
      final totalWatch = Stopwatch()..start();
      final results = <ImageProcessingResult>[];
      var wasCancelled = false;

      try {
        if (files.isEmpty) {
          emit(
            ImageProcessingProgress(
              operationId: opId,
              currentFileIndex: 0,
              totalFiles: 0,
              status: ImageProcessingStatus.failed,
              percentage: 0,
              message: 'No images were provided for processing.',
            ),
          );
          totalWatch.stop();
          return ImageBatchProcessingResult(
            operationId: opId,
            results: const [],
            totalDuration: totalWatch.elapsed,
            totalRequested: 0,
          );
        }

        if (configs.length != files.length) {
          emit(
            ImageProcessingProgress(
              operationId: opId,
              currentFileIndex: 0,
              totalFiles: files.length,
              status: ImageProcessingStatus.failed,
              percentage: 0,
              message: 'Processing configuration count does not match files.',
            ),
          );
          totalWatch.stop();
          return ImageBatchProcessingResult(
            operationId: opId,
            results: const [],
            totalDuration: totalWatch.elapsed,
            totalRequested: files.length,
          );
        }

        for (var i = 0; i < files.length; i++) {
          if (token.isCancellationRequested) {
            wasCancelled = true;
            break;
          }

          final file = files[i];
          final config = configs[i];
          final itemWatch = Stopwatch()..start();
          active.currentIndex = i + 1;
          active.currentFileName = file.fileName;

          final basePercent =
              ImageFileSizeFormatter.calculateProgressPercentage(
                completed: i,
                total: files.length,
              );

          // Step 1: Validate individual item before processing.
          if (validationConfig != null) {
            emit(
              ImageProcessingProgress(
                operationId: opId,
                currentFileIndex: i + 1,
                currentFileName: file.fileName,
                totalFiles: files.length,
                status: ImageProcessingStatus.validating,
                percentage: basePercent,
                message: 'Validating ${file.fileName}...',
              ),
            );

            final validation = await _validationService.validateFile(
              file.filePath,
              config: validationConfig.copyWith(
                requiredOutputFormat: config.outputFormat,
              ),
              verifyDecodable: true,
            );

            if (token.isCancellationRequested) {
              wasCancelled = true;
              break;
            }

            if (!validation.isValid) {
              itemWatch.stop();
              results.add(
                ImageProcessingResult.failure(
                  originalFile: file,
                  exception: validation.toException(),
                  duration: itemWatch.elapsed,
                ),
              );
              continue;
            }
          }

          // Step 2: Process single item sequentially.
          emit(
            ImageProcessingProgress(
              operationId: opId,
              currentFileIndex: i + 1,
              currentFileName: file.fileName,
              totalFiles: files.length,
              status: token.isCancellationRequested
                  ? ImageProcessingStatus.cancelling
                  : ImageProcessingStatus.processing,
              percentage: basePercent,
              isCancelling: token.isCancellationRequested,
              message: 'Processing ${file.fileName}...',
            ),
          );

          ImageProcessingResult itemResult;
          try {
            itemResult = await processor(file, config, token);
          } catch (error, stackTrace) {
            itemWatch.stop();
            final mapped = ImageProcessingException.fromError(
              error,
              stackTrace: stackTrace,
            );
            itemResult = ImageProcessingResult.failure(
              originalFile: file,
              exception: mapped,
              duration: itemWatch.elapsed,
            );
          }

          // Step 3: If cancellation arrived during execution, discard this
          // item's output safely and never report a cancelled item as success.
          if (token.isCancellationRequested) {
            wasCancelled = true;
            final candidateOut = itemResult.outputFile?.filePath;
            if (candidateOut != null && candidateOut.isNotEmpty) {
              await _fileService.deleteManagedFile(candidateOut);
            }
            break;
          }

          results.add(itemResult);

          final nextPercent =
              ImageFileSizeFormatter.calculateProgressPercentage(
                completed: i + 1,
                total: files.length,
              );
          emit(
            ImageProcessingProgress(
              operationId: opId,
              currentFileIndex: i + 1,
              currentFileName: file.fileName,
              totalFiles: files.length,
              status: ImageProcessingStatus.processing,
              percentage: nextPercent,
              message: 'Completed ${i + 1} of ${files.length}',
            ),
          );
        }

        totalWatch.stop();
        final batchResult = ImageBatchProcessingResult(
          operationId: opId,
          results: List<ImageProcessingResult>.unmodifiable(results),
          totalDuration: totalWatch.elapsed,
          wasCancelled: wasCancelled,
          totalRequested: files.length,
        );

        final finalStatus = batchResult.isFullSuccess
            ? ImageProcessingStatus.completed
            : batchResult.isPartialSuccess
            ? ImageProcessingStatus.partiallyCompleted
            : ImageProcessingStatus.failed;

        final finalMessage = wasCancelled
            ? (batchResult.successCount > 0
                  ? 'Cancelled. ${batchResult.successCount} of ${files.length} completed.'
                  : 'Operation cancelled.')
            : batchResult.isFullSuccess
            ? 'Completed ${batchResult.successCount} of ${files.length}.'
            : batchResult.isPartialSuccess
            ? 'Completed ${batchResult.successCount} of ${files.length} (${batchResult.failureCount} failed).'
            : 'Processing failed.';

        emit(
          ImageProcessingProgress(
            operationId: opId,
            currentFileIndex: results.length,
            totalFiles: files.length,
            status: finalStatus,
            percentage: wasCancelled
                ? ImageFileSizeFormatter.calculateProgressPercentage(
                    completed: results.length,
                    total: files.length,
                  )
                : 100,
            isCancelling: false,
            isCancelled: wasCancelled,
            message: finalMessage,
          ),
        );

        return batchResult;
      } finally {
        _activeOperations.remove(opId);
        await controller.close();
      }
    }

    return ImageBatchOperationHandle(
      operationId: opId,
      progressStream: controller.stream,
      result: run(),
      requestCancellation: () => cancelOperation(opId),
    );
  }

  @override
  void cancelOperation(String operationId) {
    final active = _activeOperations[operationId];
    if (active == null) return;
    active.token.requestCancellation();
    if (!active.controller.isClosed) {
      active.controller.add(
        ImageProcessingProgress(
          operationId: active.operationId,
          currentFileIndex: active.currentIndex,
          currentFileName: active.currentFileName,
          totalFiles: active.totalFiles,
          status: ImageProcessingStatus.cancelling,
          percentage: ImageFileSizeFormatter.calculateProgressPercentage(
            completed: (active.currentIndex - 1).clamp(0, active.totalFiles),
            total: active.totalFiles,
          ),
          isCancelling: true,
          isCancelled: false,
          message: 'Cancelling after the current image finishes...',
        ),
      );
    }
  }

  @override
  Future<void> dispose() async {
    for (final op in List<_ActiveImageOperation>.from(
      _activeOperations.values,
    )) {
      op.token.requestCancellation();
      if (!op.controller.isClosed) {
        await op.controller.close();
      }
    }
    _activeOperations.clear();
  }
}
