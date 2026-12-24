import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:techhub_app/features/image_tools/crop/domain/models/image_crop_config.dart';
import 'package:techhub_app/features/image_tools/data/services/image_file_service.dart';
import 'package:techhub_app/features/image_tools/data/services/image_validation_service.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_error_code.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_dimensions_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_metadata_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_validation_config.dart';
import 'package:techhub_app/features/image_tools/domain/repositories/image_tools_repository.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_dimension_utils.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_filename_utils.dart';

/// Offline Crop, Rotate & Flip processing engine built on Phase 11.1 services.
///
/// Exact transformation order:
/// 1. Normalize EXIF orientation (`bakeOrientation`)
/// 2. Apply clockwise 90° step rotation (`rotationTurns * 90`)
/// 3. Apply horizontal and/or vertical flip
/// 4. Crop normalized rectangle in transformed coordinate space
/// 5. Flatten transparency over white ONLY for JPEG; preserve alpha for PNG/WebP
/// 6. Encode once and save to `<appDocs>/techhub_image_outputs/cropped/`
class ImageCropService {
  const ImageCropService({
    required ImageValidationService validationService,
    required ImageFileService fileService,
  }) : _validationService = validationService,
       _fileService = fileService;

  static const String toolSlug = 'image-crop';
  static const String outputSubDirectory = 'cropped';

  final ImageValidationService _validationService;
  final ImageFileService _fileService;

  ImageProcessingException? validateConfig(ImageCropConfig config) {
    if (!config.cropRect.isValid) {
      return ImageProcessingException.invalidDimensions(
        'Crop bounds are invalid. Drag the crop frame to select a valid region.',
      );
    }
    if (!ImageCropConfig.supportedOutputFormats.contains(config.outputFormat)) {
      return ImageProcessingException.unsupportedFormat(
        '${config.outputFormat.label} output encoding is not supported here.',
      );
    }
    if (config.quality < ImageCropConfig.minQuality ||
        config.quality > ImageCropConfig.maxQuality) {
      return ImageProcessingException.invalidQuality();
    }
    return null;
  }

  /// Applies crop, rotation, and flip once in a background isolate.
  Future<ImageProcessingResult> applyTransformations({
    required ImageFileModel file,
    required ImageCropConfig config,
    required ImageCancellationToken token,
  }) async {
    final sw = Stopwatch()..start();

    try {
      final configErr = validateConfig(config);
      if (configErr != null) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: configErr,
          duration: sw.elapsed,
        );
      }

      final validation = await _validationService.validateFile(
        file.filePath,
        config: ImageValidationConfig(
          allowAnimated: false,
          requiredOutputFormat: config.outputFormat,
        ),
        verifyDecodable: false,
      );
      if (!validation.isValid) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: validation.toException(),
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

      final sourceFile = File(file.filePath);
      final originalSize = await sourceFile.length();
      final sourceBytes = await sourceFile.readAsBytes();
      final outExt = config.outputFormat.canonicalExtension;

      final payload = await Isolate.run(
        () => _cropWorker(
          sourceBytes: sourceBytes,
          rotationTurns: config.rotationTurns,
          flipHorizontal: config.flipHorizontal,
          flipVertical: config.flipVertical,
          left: config.cropRect.left,
          top: config.cropRect.top,
          right: config.cropRect.right,
          bottom: config.cropRect.bottom,
          outputFormatTag: outExt,
          quality: config.quality,
          stripMetadata: config.stripMetadata,
        ),
      );

      if (payload == null) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.corruptedImage(
            'Crop worker returned null for ${file.fileName}',
          ),
          duration: sw.elapsed,
        );
      }

      if (payload.isAnimated) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.unsupportedAnimatedImage(
            'Animated image detected during crop for ${file.fileName}',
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
        operationTag: 'cropped',
        outputFormat: config.outputFormat,
        customDirectory: outDir.path,
      );

      final outFile = File(outPath);
      await outFile.writeAsBytes(payload.bytes, flush: true);

      if (!await outFile.exists() || await outFile.length() <= 0) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.processingFailed(
            'Cropped output file could not be written.',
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
        extension: outExt,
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

class _CropWorkerOutput {
  const _CropWorkerOutput({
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

/// Top-level isolate worker executing crop, rotate, and flip in exact order.
_CropWorkerOutput? _cropWorker({
  required Uint8List sourceBytes,
  required int rotationTurns,
  required bool flipHorizontal,
  required bool flipVertical,
  required double left,
  required double top,
  required double right,
  required double bottom,
  required String outputFormatTag,
  required int quality,
  required bool stripMetadata,
}) {
  final raw = img.decodeImage(sourceBytes);
  if (raw == null) return null;

  if (raw.numFrames > 1) {
    return _CropWorkerOutput(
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

  // Step 1: Normalize EXIF orientation.
  var working = img.bakeOrientation(raw);
  final origW = working.width;
  final origH = working.height;
  final inputHasAlpha = working.hasAlpha;
  final notes = <String>[];

  // Step 2: Rotate clockwise by 90° steps.
  final normalizedTurns = ((rotationTurns % 4) + 4) % 4;
  if (normalizedTurns != 0) {
    working = img.copyRotate(working, angle: normalizedTurns * 90);
  }

  // Step 3: Flip horizontally / vertically in the rotated coordinate space.
  if (flipHorizontal) {
    working = img.flipHorizontal(working);
  }
  if (flipVertical) {
    working = img.flipVertical(working);
  }

  // Step 4: Crop using normalized coordinates clamped inside transformed bounds.
  final safeLeft = left.clamp(0.0, 0.99);
  final safeTop = top.clamp(0.0, 0.99);
  final safeRight = right.clamp(safeLeft + 0.01, 1.0);
  final safeBottom = bottom.clamp(safeTop + 0.01, 1.0);

  final cropX = (safeLeft * working.width).round().clamp(0, working.width - 1);
  final cropY = (safeTop * working.height).round().clamp(0, working.height - 1);
  final cropW = ((safeRight - safeLeft) * working.width)
      .round()
      .clamp(1, working.width - cropX);
  final cropH = ((safeBottom - safeTop) * working.height)
      .round()
      .clamp(1, working.height - cropY);

  if (cropX != 0 ||
      cropY != 0 ||
      cropW != working.width ||
      cropH != working.height) {
    working = img.copyCrop(
      working,
      x: cropX,
      y: cropY,
      width: cropW,
      height: cropH,
    );
  }

  // Step 5: Handle transparency explicitly for JPEG.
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

  // Step 6: Encode once.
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
    default:
      encoded = Uint8List.fromList(img.encodeJpg(working, quality: quality));
  }

  return _CropWorkerOutput(
    bytes: encoded,
    originalWidth: origW,
    originalHeight: origH,
    outputWidth: working.width,
    outputHeight: working.height,
    outputHasAlpha: outputHasAlpha,
    notes: notes,
  );
}
