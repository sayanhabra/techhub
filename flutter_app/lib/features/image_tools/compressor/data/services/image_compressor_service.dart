import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:techhub_app/features/image_tools/compressor/domain/models/image_compressor_config.dart';
import 'package:techhub_app/features/image_tools/data/services/image_file_service.dart';
import 'package:techhub_app/features/image_tools/data/services/image_processing_service.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_error_code.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_dimensions_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_metadata_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_config.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_validation_config.dart';
import 'package:techhub_app/features/image_tools/domain/repositories/image_tools_repository.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_dimension_utils.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_filename_utils.dart';

/// Offline image compression service built directly on Phase 11.1's shared
/// [ImageProcessingService], [ImageFileService], and `Isolate.run`.
///
/// Guarantees:
/// - Never overwrites or deletes original user images.
/// - Processes batch items sequentially through [ImageProcessingService].
/// - Bakes EXIF orientation before resizing/encoding.
/// - Preserves transparency for PNG/WebP and explicitly flattens onto white for JPEG.
/// - Never silently flattens animated GIFs or animated WebPs (`allowAnimated: false`).
/// - Uses genuine lossless deflate level 9 for PNG instead of fake quality scaling.
class ImageCompressorService {
  const ImageCompressorService({
    required ImageProcessingService processingService,
    required ImageFileService fileService,
  }) : _processingService = processingService,
       _fileService = fileService;

  static const String toolSlug = 'image-compress';
  static const String outputSubDirectory = 'compressed';

  final ImageProcessingService _processingService;
  final ImageFileService _fileService;

  /// Validates [config] parameters before running compression.
  ImageProcessingException? validateConfig(ImageCompressorConfig config) {
    if (config.quality < ImageCompressorConfig.minQuality ||
        config.quality > ImageCompressorConfig.maxQuality) {
      return ImageProcessingException.invalidQuality(
        'Quality ${config.quality} outside ${ImageCompressorConfig.minQuality}..${ImageCompressorConfig.maxQuality}',
      );
    }

    final maxW = config.maxWidth;
    if (maxW != null &&
        (maxW < 1 || maxW > ImageCompressorConfig.maxResizeDimensionPx)) {
      return ImageProcessingException.invalidDimensions(
        'Maximum width must be between 1 and ${ImageCompressorConfig.maxResizeDimensionPx} px.',
      );
    }

    final maxH = config.maxHeight;
    if (maxH != null &&
        (maxH < 1 || maxH > ImageCompressorConfig.maxResizeDimensionPx)) {
      return ImageProcessingException.invalidDimensions(
        'Maximum height must be between 1 and ${ImageCompressorConfig.maxResizeDimensionPx} px.',
      );
    }

    final explicitTarget = config.outputFormat.toImageFormat();
    if (explicitTarget != null && !explicitTarget.canEncode) {
      return ImageProcessingException.unsupportedFormat(
        '${explicitTarget.label} output encoding is not supported offline.',
      );
    }

    return null;
  }

  /// Starts a sequential single or batch compression operation via Phase 11.1's engine.
  ImageBatchOperationHandle startCompression({
    required List<ImageFileModel> files,
    required ImageCompressorConfig config,
    String? operationId,
    ImageValidationConfig? validationConfig,
  }) {
    final configs = files
        .map(
          (file) => config.toProcessingConfig(
            inputPath: file.filePath,
            sourceFormat: file.format,
          ),
        )
        .toList(growable: false);

    final effectiveValidation = (validationConfig ??
            const ImageValidationConfig())
        .copyWith(allowAnimated: false);

    return _processingService.startBatchOperation(
      files: files,
      configs: configs,
      operationId: operationId,
      validationConfig: effectiveValidation,
      processor: _compressSingleItem,
    );
  }

  Future<ImageProcessingResult> _compressSingleItem(
    ImageFileModel file,
    ImageProcessingConfig config,
    ImageCancellationToken token,
  ) async {
    final sw = Stopwatch()..start();

    try {
      final quality = config.quality;
      if (quality < ImageCompressorConfig.minQuality ||
          quality > ImageCompressorConfig.maxQuality) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.invalidQuality(),
          duration: sw.elapsed,
        );
      }

      if (!config.outputFormat.canEncode) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.unsupportedFormat(
            '${config.outputFormat.label} output encoding is not supported offline.',
          ),
          duration: sw.elapsed,
        );
      }

      final sourceFile = File(file.filePath);
      if (!await sourceFile.exists()) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.fileNotFound(file.filePath),
          duration: sw.elapsed,
        );
      }

      final originalSize = await sourceFile.length();
      if (originalSize <= 0) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.emptyFile(file.filePath),
          duration: sw.elapsed,
        );
      }

      if (token.isCancellationRequested) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.cancelled(),
          duration: sw.elapsed,
        );
      }

      final sourceBytes = await sourceFile.readAsBytes();
      final stripMetadata = (config.options['strip_metadata'] as bool?) ?? true;
      final outputFormatTag = config.outputFormat.canonicalExtension;
      final targetWidth = config.targetWidth;
      final targetHeight = config.targetHeight;
      final maintainAspectRatio = config.maintainAspectRatio;

      // Only isolate-safe primitives cross into Isolate.run.
      final payload = await Isolate.run(
        () => _compressWorker(
          sourceBytes: sourceBytes,
          outputFormatTag: outputFormatTag,
          quality: quality,
          maxWidth: targetWidth,
          maxHeight: targetHeight,
          maintainAspectRatio: maintainAspectRatio,
          stripMetadata: stripMetadata,
        ),
      );

      if (payload == null) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.corruptedImage(
            'Compression worker returned null for ${file.fileName}',
          ),
          duration: sw.elapsed,
        );
      }

      if (payload.isAnimated) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.unsupportedAnimatedImage(
            'Animated image detected during decode for ${file.fileName}',
          ),
          duration: sw.elapsed,
        );
      }

      if (token.isCancellationRequested) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.cancelled(),
          duration: sw.elapsed,
        );
      }

      final outDir = await _fileService.getOutputDirectory(
        subDirectory: outputSubDirectory,
      );
      final outPath = await _fileService.createUniqueOutputPath(
        sourceFileName: file.fileName,
        operationTag: 'compressed',
        outputFormat: config.outputFormat,
        customDirectory: config.outputDirectory ?? outDir.path,
      );

      final outFile = File(outPath);
      await outFile.writeAsBytes(payload.bytes, flush: true);

      // Post-write existence check so downstream save/share never receive stale paths.
      if (!await outFile.exists() || await outFile.length() <= 0) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.processingFailed(
            'Compressed output file could not be written.',
          ),
          duration: sw.elapsed,
        );
      }

      final outputBytesLen = await outFile.length();
      final outStat = await outFile.stat();
      final outFileName = ImageFilenameUtils.extractFileName(outPath);
      final origDims = ImageDimensionsModel.fromSize(
        width: payload.originalWidth,
        height: payload.originalHeight,
      );
      final outDims = ImageDimensionsModel.fromSize(
        width: payload.outputWidth,
        height: payload.outputHeight,
      );

      final outputModel = ImageFileModel(
        filePath: outPath,
        fileName: outFileName,
        fileSizeBytes: outputBytesLen,
        extension: config.outputFormat.canonicalExtension,
        format: config.outputFormat,
        metadata: ImageMetadataModel(
          width: payload.outputWidth,
          height: payload.outputHeight,
          fileSizeBytes: outputBytesLen,
          aspectRatio: ImageDimensionUtils.aspectRatio(
            payload.outputWidth,
            payload.outputHeight,
          ),
          mimeType: config.outputFormat.mimeType,
          supportsTransparency: config.outputFormat.supportsTransparency,
          hasTransparency: payload.outputHasAlpha,
          frameCount: 1,
          isAnimated: false,
          createdAt: outStat.changed,
          modifiedAt: outStat.modified,
        ),
      );

      sw.stop();
      return ImageProcessingResult.success(
        originalFile: file.copyWith(fileSizeBytes: originalSize),
        outputFile: outputModel,
        originalDimensions: origDims,
        outputDimensions: outDims,
        duration: sw.elapsed,
        note: payload.notes.isEmpty ? null : payload.notes.join(' '),
      );
    } catch (error, stackTrace) {
      sw.stop();
      return ImageProcessingResult.failure(
        originalFile: file,
        exception: ImageProcessingException.fromError(
          error,
          stackTrace: stackTrace,
        ),
        duration: sw.elapsed,
      );
    }
  }
}

class _CompressionWorkerOutput {
  const _CompressionWorkerOutput({
    required this.bytes,
    required this.originalWidth,
    required this.originalHeight,
    required this.outputWidth,
    required this.outputHeight,
    required this.outputHasAlpha,
    required this.notes,
    this.isAnimated = false,
  });

  final Uint8List bytes;
  final int originalWidth;
  final int originalHeight;
  final int outputWidth;
  final int outputHeight;
  final bool outputHasAlpha;
  final List<String> notes;
  final bool isAnimated;
}

/// Top-level isolate worker performing decoding, EXIF orientation normalization,
/// optional downscaling, transparency handling, metadata stripping, and encoding.
///
/// Captures no providers, repositories, plugins, or UI context.
_CompressionWorkerOutput? _compressWorker({
  required Uint8List sourceBytes,
  required String outputFormatTag,
  required int quality,
  required int? maxWidth,
  required int? maxHeight,
  required bool maintainAspectRatio,
  required bool stripMetadata,
}) {
  final raw = img.decodeImage(sourceBytes);
  if (raw == null) return null;

  // Never silently flatten animated images into a single frame.
  if (raw.numFrames > 1) {
    return _CompressionWorkerOutput(
      bytes: Uint8List(0),
      originalWidth: raw.width,
      originalHeight: raw.height,
      outputWidth: raw.width,
      outputHeight: raw.height,
      outputHasAlpha: raw.hasAlpha,
      notes: const [],
      isAnimated: true,
    );
  }

  final oriented = img.bakeOrientation(raw);
  final originalWidth = oriented.width;
  final originalHeight = oriented.height;
  final inputHasAlpha = oriented.hasAlpha;
  var working = oriented;
  final notes = <String>[];

  // Optional dimension reduction (only shrinks when image exceeds bounds).
  if (maxWidth != null || maxHeight != null) {
    final shouldResizeW = maxWidth != null && working.width > maxWidth;
    final shouldResizeH = maxHeight != null && working.height > maxHeight;
    if (shouldResizeW || shouldResizeH) {
      if (maintainAspectRatio) {
        final target = ImageDimensionUtils.calculateTargetDimensions(
          originalWidth: working.width,
          originalHeight: working.height,
          targetWidth: shouldResizeW ? maxWidth : null,
          targetHeight: shouldResizeH ? maxHeight : null,
          maintainAspectRatio: true,
        );
        if (target.isValid &&
            (target.width < working.width || target.height < working.height)) {
          working = img.copyResize(
            working,
            width: target.width,
            height: target.height,
            interpolation: img.Interpolation.average,
          );
        }
      } else {
        final nextW = shouldResizeW ? maxWidth : working.width;
        final nextH = shouldResizeH ? maxHeight : working.height;
        working = img.copyResize(
          working,
          width: nextW,
          height: nextH,
          interpolation: img.Interpolation.average,
        );
      }
    }
  }

  var outputHasAlpha = working.hasAlpha;

  if (outputFormatTag == 'jpg' && inputHasAlpha) {
    // JPEG does not support alpha; composite cleanly onto white and inform the user.
    final flattened = img.Image(width: working.width, height: working.height);
    img.fill(flattened, color: img.ColorRgb8(255, 255, 255));
    img.compositeImage(flattened, working);
    working = flattened;
    outputHasAlpha = false;
    notes.add(
      'Transparency was flattened onto a white background because JPEG does not support alpha.',
    );
  }

  if (stripMetadata) {
    working.exif = img.ExifData();
  }

  final Uint8List encoded;
  switch (outputFormatTag) {
    case 'png':
      // Genuine lossless zlib deflate optimization; lossy quality does not apply.
      encoded = Uint8List.fromList(img.encodePng(working, level: 9));
      notes.add('PNG uses lossless deflate optimization (level 9).');
    case 'webp':
      encoded = Uint8List.fromList(
        img.encodeWebP(
          working,
          lossless: false,
          quality: quality,
          method: 4,
          alphaQuality: quality,
        ),
      );
    case 'gif':
      encoded = Uint8List.fromList(img.encodeGif(working));
      notes.add(
        'Static GIF encoding does not support lossy quality adjustment. Convert to PNG or WebP for smaller files.',
      );
    case 'bmp':
      encoded = Uint8List.fromList(img.encodeBmp(working));
      notes.add(
        'BMP is uncompressed. Choose JPEG, PNG, or WebP to reduce file size.',
      );
    default:
      encoded = Uint8List.fromList(img.encodeJpg(working, quality: quality));
  }

  return _CompressionWorkerOutput(
    bytes: encoded,
    originalWidth: originalWidth,
    originalHeight: originalHeight,
    outputWidth: working.width,
    outputHeight: working.height,
    outputHasAlpha: outputHasAlpha,
    notes: notes,
  );
}
