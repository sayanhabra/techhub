import 'dart:io';

import 'package:techhub_app/features/image_tools/compressor/domain/models/image_compressor_config.dart';
import 'package:techhub_app/features/image_tools/converter/domain/models/image_converter_config.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/resizer/domain/models/image_resizer_config.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_metadata_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_config.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_progress.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_validation_config.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_validation_result.dart';

/// Cooperative cancellation token passed to image processing tasks.
class ImageCancellationToken {
  bool _isCancellationRequested = false;

  bool get isCancellationRequested => _isCancellationRequested;

  void requestCancellation() {
    _isCancellationRequested = true;
  }
}

/// Callback executed for a single item in a sequential batch operation.
typedef ImageItemProcessor =
    Future<ImageProcessingResult> Function(
      ImageFileModel file,
      ImageProcessingConfig config,
      ImageCancellationToken token,
    );

/// Handle returned when starting a tracked image batch operation.
class ImageBatchOperationHandle {
  const ImageBatchOperationHandle({
    required this.operationId,
    required this.progressStream,
    required this.result,
    required this.requestCancellation,
  });

  final String operationId;
  final Stream<ImageProcessingProgress> progressStream;
  final Future<ImageBatchProcessingResult> result;
  final void Function() requestCancellation;
}

/// Domain repository abstraction shared across all Phase 11 image tools.
abstract interface class ImageToolsRepository {
  Future<ImageFileModel?> pickSingleImage({List<String>? allowedExtensions});

  Future<List<ImageFileModel>> pickMultipleImages({
    List<String>? allowedExtensions,
  });

  Future<ImageValidationResult> validateFile(
    String filePath, {
    ImageValidationConfig config = const ImageValidationConfig(),
    Set<String> existingPaths = const {},
  });

  Future<ImageMetadataModel> extractMetadata(String filePath);

  Future<ImageFileModel> inspectImage(
    String filePath, {
    ImageValidationConfig config = const ImageValidationConfig(),
  });

  Future<Directory> getTempDirectory();

  Future<Directory> getOutputDirectory({String? subDirectory});

  Future<String> createUniqueOutputPath({
    required String sourceFileName,
    required String operationTag,
    required ImageFormat outputFormat,
    String? customDirectory,
    bool temporary = false,
  });

  Future<void> deleteTemporaryFile(String filePath);

  Future<void> clearTemporaryCache();

  ImageBatchOperationHandle startBatchOperation({
    required List<ImageFileModel> files,
    required List<ImageProcessingConfig> configs,
    required ImageItemProcessor processor,
    String? operationId,
    ImageValidationConfig? validationConfig,
  });

  ImageBatchOperationHandle compressImages({
    required List<ImageFileModel> files,
    required ImageCompressorConfig config,
    String? operationId,
    ImageValidationConfig? validationConfig,
  });

  ImageBatchOperationHandle resizeImages({
    required List<ImageFileModel> files,
    required ImageResizerConfig config,
    String? operationId,
    ImageValidationConfig? validationConfig,
  });

  ImageBatchOperationHandle convertImages({
    required List<ImageFileModel> files,
    required ImageConverterConfig config,
    String? operationId,
    ImageValidationConfig? validationConfig,
  });

  void cancelOperation(String operationId);
}
