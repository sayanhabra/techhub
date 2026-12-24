import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:techhub_app/features/image_tools/data/services/image_file_service.dart';
import 'package:techhub_app/features/image_tools/data/services/image_processing_service.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_error_code.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_dimensions_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_metadata_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_config.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_validation_config.dart';
import 'package:techhub_app/features/image_tools/domain/repositories/image_tools_repository.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_dimension_utils.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_filename_utils.dart';
import 'package:techhub_app/features/image_tools/resizer/domain/models/image_resize_mode.dart';
import 'package:techhub_app/features/image_tools/resizer/domain/models/image_resizer_config.dart';

/// Offline image resizing service built on Phase 11.1's [ImageProcessingService],
/// [ImageFileService], and `Isolate.run`.
///
/// Interpolation strategy:
/// - Downscaling: `Interpolation.average` (anti-aliased area averaging)
/// - Upscaling / mixed: `Interpolation.cubic` (smoother detail preservation)
/// - Identical dimensions: skips resize pass to prevent unnecessary quality loss
///
/// Always bakes EXIF orientation BEFORE calculating final dimensions.
class ImageResizerService {
  const ImageResizerService({
    required ImageProcessingService processingService,
    required ImageFileService fileService,
  }) : _processingService = processingService,
       _fileService = fileService;

  static const String toolSlug = 'image-resizer';
  static const String outputSubDirectory = 'resized';

  final ImageProcessingService _processingService;
  final ImageFileService _fileService;

  /// Validates resize settings and guards against memory-heavy output requests.
  ImageProcessingException? validateRequest({
    required ImageResizerConfig config,
    required List<ImageFileModel> files,
  }) {
    if (files.isEmpty) {
      return ImageProcessingException.fileNotFound(
        'Select at least one image before resizing.',
      );
    }

    if (config.quality < ImageResizerConfig.minQuality ||
        config.quality > ImageResizerConfig.maxQuality) {
      return ImageProcessingException.invalidQuality(
        'Quality ${config.quality} is outside 10..100.',
      );
    }

    final explicitOut = config.outputFormat.toImageFormat();
    if (explicitOut != null && !explicitOut.canEncode) {
      return ImageProcessingException.unsupportedFormat(
        '${explicitOut.label} output encoding is not supported offline.',
      );
    }

    switch (config.mode) {
      case ImageResizeToolMode.percentage:
        if (config.percentage.isNaN ||
            config.percentage.isInfinite ||
            config.percentage < ImageResizerConfig.minPercentage ||
            config.percentage > ImageResizerConfig.maxPercentage) {
          return ImageProcessingException.invalidDimensions(
            'Percentage must be between ${ImageResizerConfig.minPercentage.round()}% and ${ImageResizerConfig.maxPercentage.round()}%.',
          );
        }
        // Check projected pixel count for each image with known metadata.
        for (final file in files) {
          final meta = file.metadata;
          if (meta == null) continue;
          final projW = (meta.width * config.percentage / 100).round();
          final projH = (meta.height * config.percentage / 100).round();
          final limitErr = _checkPixelLimits(projW, projH, file.fileName);
          if (limitErr != null) return limitErr;
        }
      case ImageResizeToolMode.customDimensions:
      case ImageResizeToolMode.preset:
        final w = config.effectiveWidth;
        final h = config.effectiveHeight;
        if (w == null || h == null) {
          return ImageProcessingException.invalidDimensions(
            'Enter both width and height in pixels.',
          );
        }
        if (w < ImageResizerConfig.minDimensionPx ||
            h < ImageResizerConfig.minDimensionPx) {
          return ImageProcessingException.invalidDimensions(
            'Width and height must both be greater than 0 pixels.',
          );
        }
        final limitErr = _checkPixelLimits(w, h, null);
        if (limitErr != null) return limitErr;
    }

    return null;
  }

  ImageProcessingException? _checkPixelLimits(
    int width,
    int height,
    String? fileName,
  ) {
    final prefix = fileName == null ? '' : '$fileName: ';
    if (width < 1 || height < 1) {
      return ImageProcessingException.invalidDimensions(
        '${prefix}Resulting dimensions ($width × $height px) must be at least 1 × 1 px.',
      );
    }
    if (width > ImageResizerConfig.maxDimensionPx ||
        height > ImageResizerConfig.maxDimensionPx) {
      return ImageProcessingException.dimensionsTooLarge(
        '${ImageResizerConfig.maxDimensionPx} px per side',
        technicalDetail: '$prefix$width×$height exceeds max edge',
      );
    }
    final total = width * height;
    if (total > ImageResizerConfig.maxOutputTotalPixels) {
      final mp = (ImageResizerConfig.maxOutputTotalPixels / 1000000).round();
      return ImageProcessingException.dimensionsTooLarge(
        '$mp MP ($width × $height px would require excessive memory)',
        technicalDetail:
            '$prefix$total pixels > ${ImageResizerConfig.maxOutputTotalPixels}',
      );
    }
    return null;
  }

  /// Starts sequential single or batch resizing via Phase 11.1's shared engine.
  ImageBatchOperationHandle startResize({
    required List<ImageFileModel> files,
    required ImageResizerConfig config,
    String? operationId,
    ImageValidationConfig? validationConfig,
  }) {
    final configs = files
        .map(
          (f) => config.toProcessingConfig(
            inputPath: f.filePath,
            sourceFormat: f.format,
          ),
        )
        .toList(growable: false);

    final effectiveValidation =
        (validationConfig ?? const ImageValidationConfig()).copyWith(
          allowAnimated: false,
        );

    return _processingService.startBatchOperation(
      files: files,
      configs: configs,
      operationId: operationId,
      validationConfig: effectiveValidation,
      processor: _resizeSingleItem,
    );
  }

  Future<ImageProcessingResult> _resizeSingleItem(
    ImageFileModel file,
    ImageProcessingConfig config,
    ImageCancellationToken token,
  ) async {
    final sw = Stopwatch()..start();

    try {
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
      final modeName =
          (config.options['resize_mode'] as String?) ?? 'customDimensions';
      final percentage =
          (config.options['percentage'] as num?)?.toDouble() ?? 100.0;
      final stripMetadata =
          (config.options['strip_metadata'] as bool?) ?? false;
      final outputFormatTag = config.outputFormat.canonicalExtension;

      final payload = await Isolate.run(
        () => _resizeWorker(
          sourceBytes: sourceBytes,
          modeName: modeName,
          targetWidth: config.targetWidth,
          targetHeight: config.targetHeight,
          percentage: percentage,
          maintainAspectRatio: config.maintainAspectRatio,
          outputFormatTag: outputFormatTag,
          quality: config.quality,
          stripMetadata: stripMetadata,
        ),
      );

      if (payload == null) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.corruptedImage(
            'Resize worker returned null for ${file.fileName}',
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

      if (payload.exceedsLimits) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.dimensionsTooLarge(
            '${ImageResizerConfig.maxDimensionPx} px per side / '
            '${(ImageResizerConfig.maxOutputTotalPixels / 1000000).round()} MP',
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
        operationTag: 'resized',
        outputFormat: config.outputFormat,
        customDirectory: config.outputDirectory ?? outDir.path,
      );

      final outFile = File(outPath);
      await outFile.writeAsBytes(payload.bytes, flush: true);

      if (!await outFile.exists() || await outFile.length() <= 0) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.processingFailed(
            'Resized output file could not be written.',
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

class _ResizeWorkerOutput {
  const _ResizeWorkerOutput({
    required this.bytes,
    required this.originalWidth,
    required this.originalHeight,
    required this.outputWidth,
    required this.outputHeight,
    required this.outputHasAlpha,
    required this.notes,
    this.isAnimated = false,
    this.exceedsLimits = false,
  });

  final Uint8List bytes;
  final int originalWidth;
  final int originalHeight;
  final int outputWidth;
  final int outputHeight;
  final bool outputHasAlpha;
  final List<String> notes;
  final bool isAnimated;
  final bool exceedsLimits;
}

/// Top-level isolate worker normalizing orientation, choosing interpolation
/// based on scale direction, resizing once, handling alpha, and encoding.
_ResizeWorkerOutput? _resizeWorker({
  required Uint8List sourceBytes,
  required String modeName,
  required int? targetWidth,
  required int? targetHeight,
  required double percentage,
  required bool maintainAspectRatio,
  required String outputFormatTag,
  required int quality,
  required bool stripMetadata,
}) {
  final raw = img.decodeImage(sourceBytes);
  if (raw == null) return null;

  if (raw.numFrames > 1) {
    return _ResizeWorkerOutput(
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

  // Always normalize EXIF orientation BEFORE calculating target dimensions.
  final oriented = img.bakeOrientation(raw);
  final origW = oriented.width;
  final origH = oriented.height;
  final inputHasAlpha = oriented.hasAlpha;
  final notes = <String>[];

  final int nextW;
  final int nextH;

  if (modeName == ImageResizeToolMode.percentage.name) {
    nextW = (origW * percentage / 100).round();
    nextH = (origH * percentage / 100).round();
  } else if (maintainAspectRatio) {
    final target = ImageDimensionUtils.calculateTargetDimensions(
      originalWidth: origW,
      originalHeight: origH,
      targetWidth: targetWidth,
      targetHeight: targetHeight,
      maintainAspectRatio: true,
      maxDimensionPx: ImageResizerConfig.maxDimensionPx,
    );
    nextW = target.width;
    nextH = target.height;
  } else {
    nextW = targetWidth ?? origW;
    nextH = targetHeight ?? origH;
  }

  if (nextW < 1 ||
      nextH < 1 ||
      nextW > ImageResizerConfig.maxDimensionPx ||
      nextH > ImageResizerConfig.maxDimensionPx ||
      (nextW * nextH) > ImageResizerConfig.maxOutputTotalPixels) {
    return _ResizeWorkerOutput(
      bytes: Uint8List(0),
      originalWidth: origW,
      originalHeight: origH,
      outputWidth: nextW,
      outputHeight: nextH,
      outputHasAlpha: inputHasAlpha,
      notes: const [],
      exceedsLimits: true,
    );
  }

  var working = oriented;
  if (nextW != origW || nextH != origH) {
    final isPureDownscale = nextW <= origW && nextH <= origH;
    final interpolation = isPureDownscale
        ? img.Interpolation.average
        : img.Interpolation.cubic;
    working = img.copyResize(
      oriented,
      width: nextW,
      height: nextH,
      interpolation: interpolation,
    );
    if (!isPureDownscale) {
      notes.add('Upscaled using bicubic interpolation.');
    }
  } else {
    notes.add('Output matched original dimensions; no resampling applied.');
  }

  var outputHasAlpha = working.hasAlpha;
  if (outputFormatTag == 'jpg' && inputHasAlpha) {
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
      encoded = Uint8List.fromList(img.encodePng(working, level: 6));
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
    case 'bmp':
      encoded = Uint8List.fromList(img.encodeBmp(working));
    default:
      encoded = Uint8List.fromList(img.encodeJpg(working, quality: quality));
  }

  return _ResizeWorkerOutput(
    bytes: encoded,
    originalWidth: origW,
    originalHeight: origH,
    outputWidth: working.width,
    outputHeight: working.height,
    outputHasAlpha: outputHasAlpha,
    notes: notes,
  );
}
