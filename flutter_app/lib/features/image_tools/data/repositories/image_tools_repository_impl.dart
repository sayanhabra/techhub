import 'dart:io';

import 'package:techhub_app/features/image_tools/compressor/data/services/image_compressor_service.dart';
import 'package:techhub_app/features/image_tools/compressor/domain/models/image_compressor_config.dart';
import 'package:techhub_app/features/image_tools/converter/data/services/image_converter_service.dart';
import 'package:techhub_app/features/image_tools/converter/domain/models/image_converter_config.dart';
import 'package:techhub_app/features/image_tools/resizer/data/services/image_resizer_service.dart';
import 'package:techhub_app/features/image_tools/resizer/domain/models/image_resizer_config.dart';
import 'package:techhub_app/features/image_tools/data/services/image_file_service.dart';
import 'package:techhub_app/features/image_tools/data/services/image_metadata_service.dart';
import 'package:techhub_app/features/image_tools/data/services/image_processing_service.dart';
import 'package:techhub_app/features/image_tools/data/services/image_validation_service.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_metadata_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_config.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_validation_config.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_validation_result.dart';
import 'package:techhub_app/features/image_tools/domain/repositories/image_tools_repository.dart';

/// Concrete implementation of [ImageToolsRepository] coordinating shared
/// file, validation, metadata, and processing services.
class ImageToolsRepositoryImpl implements ImageToolsRepository {
  ImageToolsRepositoryImpl({
    required ImageFileService fileService,
    required ImageValidationService validationService,
    required ImageMetadataService metadataService,
    required ImageProcessingService processingService,
    ImageCompressorService? compressorService,
    ImageResizerService? resizerService,
    ImageConverterService? converterService,
  }) : _fileService = fileService,
       _validationService = validationService,
       _metadataService = metadataService,
       _processingService = processingService,
       _compressorService =
           compressorService ??
           ImageCompressorService(
             processingService: processingService,
             fileService: fileService,
           ),
       _resizerService =
           resizerService ??
           ImageResizerService(
             processingService: processingService,
             fileService: fileService,
           ),
       _converterService =
           converterService ??
           ImageConverterService(
             processingService: processingService,
             fileService: fileService,
           );

  final ImageFileService _fileService;
  final ImageValidationService _validationService;
  final ImageMetadataService _metadataService;
  final ImageProcessingService _processingService;
  final ImageCompressorService _compressorService;
  final ImageResizerService _resizerService;
  final ImageConverterService _converterService;

  @override
  Future<ImageFileModel?> pickSingleImage({List<String>? allowedExtensions}) {
    return _fileService.pickSingleImage(allowedExtensions: allowedExtensions);
  }

  @override
  Future<List<ImageFileModel>> pickMultipleImages({
    List<String>? allowedExtensions,
  }) {
    return _fileService.pickMultipleImages(
      allowedExtensions: allowedExtensions,
    );
  }

  @override
  Future<ImageValidationResult> validateFile(
    String filePath, {
    ImageValidationConfig config = const ImageValidationConfig(),
    Set<String> existingPaths = const {},
  }) {
    return _validationService.validateFile(
      filePath,
      config: config,
      existingPaths: existingPaths,
    );
  }

  @override
  Future<ImageMetadataModel> extractMetadata(String filePath) {
    return _metadataService.extractMetadata(filePath);
  }

  @override
  Future<ImageFileModel> inspectImage(
    String filePath, {
    ImageValidationConfig config = const ImageValidationConfig(),
  }) {
    return _metadataService.inspectImageFile(
      filePath,
      maxBytes: config.maxFileSizeBytes,
    );
  }

  @override
  Future<Directory> getTempDirectory() {
    return _fileService.getWorkingTempDirectory();
  }

  @override
  Future<Directory> getOutputDirectory({String? subDirectory}) {
    return _fileService.getOutputDirectory(subDirectory: subDirectory);
  }

  @override
  Future<String> createUniqueOutputPath({
    required String sourceFileName,
    required String operationTag,
    required ImageFormat outputFormat,
    String? customDirectory,
    bool temporary = false,
  }) {
    return _fileService.createUniqueOutputPath(
      sourceFileName: sourceFileName,
      operationTag: operationTag,
      outputFormat: outputFormat,
      customDirectory: customDirectory,
      temporary: temporary,
    );
  }

  @override
  Future<void> deleteTemporaryFile(String filePath) {
    return _fileService.deleteManagedFile(filePath);
  }

  @override
  Future<void> clearTemporaryCache() {
    return _fileService.clearWorkingTempCache();
  }

  @override
  ImageBatchOperationHandle startBatchOperation({
    required List<ImageFileModel> files,
    required List<ImageProcessingConfig> configs,
    required ImageItemProcessor processor,
    String? operationId,
    ImageValidationConfig? validationConfig,
  }) {
    return _processingService.startBatchOperation(
      files: files,
      configs: configs,
      processor: processor,
      operationId: operationId,
      validationConfig: validationConfig,
    );
  }

  @override
  ImageBatchOperationHandle compressImages({
    required List<ImageFileModel> files,
    required ImageCompressorConfig config,
    String? operationId,
    ImageValidationConfig? validationConfig,
  }) {
    return _compressorService.startCompression(
      files: files,
      config: config,
      operationId: operationId,
      validationConfig: validationConfig,
    );
  }

  @override
  ImageBatchOperationHandle resizeImages({
    required List<ImageFileModel> files,
    required ImageResizerConfig config,
    String? operationId,
    ImageValidationConfig? validationConfig,
  }) {
    return _resizerService.startResize(
      files: files,
      config: config,
      operationId: operationId,
      validationConfig: validationConfig,
    );
  }

  @override
  ImageBatchOperationHandle convertImages({
    required List<ImageFileModel> files,
    required ImageConverterConfig config,
    String? operationId,
    ImageValidationConfig? validationConfig,
  }) {
    return _converterService.startConversion(
      files: files,
      config: config,
      operationId: operationId,
      validationConfig: validationConfig,
    );
  }

  @override
  void cancelOperation(String operationId) {
    _processingService.cancelOperation(operationId);
  }
}
