import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:techhub_app/features/image_tools/background_remover/domain/models/background_removal_config.dart';
import 'package:techhub_app/features/image_tools/background_remover/domain/services/background_removal_engine.dart';
import 'package:techhub_app/features/image_tools/data/services/image_file_service.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_error_code.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_dimensions_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_metadata_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_dimension_utils.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_filename_utils.dart';

/// Real isolate-safe mask application & background compositing pipeline.
///
/// Executes steps 5–10 of the Phase 11.6 pipeline:
/// 5. Convert grayscale segmentation mask to alpha channel
/// 6. Map mask back to original oriented image dimensions
/// 7. Optional alpha-mask edge smoothing (separable 3×3 blur)
/// 8. Composite selected background (transparent / white / color / image)
/// 9. Encode final output (PNG/WebP for alpha; JPEG requires opaque background)
/// 10. Save uniquely to `<appDocs>/techhub_image_outputs/background_removed/`
class BackgroundCompositorService {
  const BackgroundCompositorService({required ImageFileService fileService})
    : _fileService = fileService;

  static const String outputSubDirectory = 'background_removed';

  final ImageFileService _fileService;

  Future<ImageProcessingResult> compositeAndSave({
    required ImageFileModel originalFile,
    required Uint8List orientedSourceBytes,
    required SegmentationMaskResult mask,
    required BackgroundRemovalConfig config,
  }) async {
    final sw = Stopwatch()..start();

    try {
      if (config.hasTransparencyFormatConflict) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: originalFile,
          exception: ImageProcessingException.unsupportedFormat(
            'JPEG does not support transparency. Choose PNG/WebP or pick a background color.',
          ),
          duration: sw.elapsed,
        );
      }

      if (!mask.isValid) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: originalFile,
          exception: ImageProcessingException.processingFailed(
            'Segmentation mask dimensions were invalid.',
          ),
          duration: sw.elapsed,
        );
      }

      Uint8List? bgImageBytes;
      if (config.mode == BackgroundReplacementMode.backgroundImage &&
          config.backgroundImagePath != null) {
        final bgFile = File(config.backgroundImagePath!);
        if (!await bgFile.exists()) {
          sw.stop();
          return ImageProcessingResult.failure(
            originalFile: originalFile,
            exception: ImageProcessingException.fileNotFound(
              'Selected background image could not be found.',
            ),
            duration: sw.elapsed,
          );
        }
        bgImageBytes = await bgFile.readAsBytes();
      }

      final outExt = config.outputFormat.canonicalExtension;
      final bgColor = config.customColor;
      final r = (bgColor.r * 255).round().clamp(0, 255);
      final g = (bgColor.g * 255).round().clamp(0, 255);
      final b = (bgColor.b * 255).round().clamp(0, 255);

      final workerResult = await Isolate.run(
        () => _compositeWorker(
          sourceBytes: orientedSourceBytes,
          maskBytes: mask.alphaBytes,
          maskWidth: mask.width,
          maskHeight: mask.height,
          modeName: config.mode.name,
          bgRed: r,
          bgGreen: g,
          bgBlue: b,
          bgImageBytes: bgImageBytes,
          edgeSmoothingRadius: config.edgeSmoothingRadius,
          outputFormatTag: outExt,
          quality: config.quality,
        ),
      );

      if (workerResult == null) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: originalFile,
          exception: ImageProcessingException.corruptedImage(
            'Background compositor failed to decode source image.',
          ),
          duration: sw.elapsed,
        );
      }

      final outDir = await _fileService.getOutputDirectory(
        subDirectory: outputSubDirectory,
      );
      final outPath = await _fileService.createUniqueOutputPath(
        sourceFileName: originalFile.fileName,
        operationTag: 'nobg',
        outputFormat: config.outputFormat,
        customDirectory: outDir.path,
      );

      final outFile = File(outPath);
      await outFile.writeAsBytes(workerResult.bytes, flush: true);

      if (!await outFile.exists() || await outFile.length() <= 0) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: originalFile,
          exception: ImageProcessingException.processingFailed(
            'Output file could not be written.',
          ),
          duration: sw.elapsed,
        );
      }

      final outSize = await outFile.length();
      final outStat = await outFile.stat();
      final outName = ImageFilenameUtils.extractFileName(outPath);
      final dims = ImageDimensionsModel.fromSize(
        width: workerResult.width,
        height: workerResult.height,
      );

      final outputModel = ImageFileModel(
        filePath: outPath,
        fileName: outName,
        fileSizeBytes: outSize,
        extension: outExt,
        format: config.outputFormat,
        metadata: ImageMetadataModel(
          width: workerResult.width,
          height: workerResult.height,
          fileSizeBytes: outSize,
          aspectRatio: ImageDimensionUtils.aspectRatio(
            workerResult.width,
            workerResult.height,
          ),
          mimeType: config.outputFormat.mimeType,
          supportsTransparency: config.outputFormat.supportsTransparency,
          hasTransparency: config.mode == BackgroundReplacementMode.transparent,
          frameCount: 1,
          isAnimated: false,
          createdAt: outStat.changed,
          modifiedAt: outStat.modified,
        ),
      );

      sw.stop();
      return ImageProcessingResult.success(
        originalFile: originalFile,
        outputFile: outputModel,
        originalDimensions: dims,
        outputDimensions: dims,
        duration: sw.elapsed,
      );
    } catch (error, stackTrace) {
      sw.stop();
      return ImageProcessingResult.failure(
        originalFile: originalFile,
        exception: ImageProcessingException.fromError(
          error,
          stackTrace: stackTrace,
        ),
        duration: sw.elapsed,
      );
    }
  }
}

({Uint8List bytes, int width, int height})? _compositeWorker({
  required Uint8List sourceBytes,
  required Uint8List maskBytes,
  required int maskWidth,
  required int maskHeight,
  required String modeName,
  required int bgRed,
  required int bgGreen,
  required int bgBlue,
  required Uint8List? bgImageBytes,
  required int edgeSmoothingRadius,
  required String outputFormatTag,
  required int quality,
}) {
  final raw = img.decodeImage(sourceBytes);
  if (raw == null) return null;

  final src = img.bakeOrientation(raw);
  final w = src.width;
  final h = src.height;

  // Build grayscale mask image using a tight copy so buffer offset is always 0.
  final tightMask = Uint8List.fromList(maskBytes);
  final maskImg = img.Image.fromBytes(
    width: maskWidth,
    height: maskHeight,
    bytes: tightMask.buffer,
    numChannels: 1,
  );
  var resizedMask = (maskWidth == w && maskHeight == h)
      ? maskImg
      : img.copyResize(
          maskImg,
          width: w,
          height: h,
          interpolation: img.Interpolation.linear,
        );

  if (edgeSmoothingRadius > 0) {
    resizedMask = img.gaussianBlur(resizedMask, radius: edgeSmoothingRadius);
  }

  // Apply mask as foreground alpha channel on RGBA canvas.
  final fg = img.Image(width: w, height: h, numChannels: 4);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final p = src.getPixel(x, y);
      final m = resizedMask.getPixel(x, y).r.round().clamp(0, 255);
      final srcA = src.hasAlpha ? (p.a.round() / 255.0) : 1.0;
      final outA = (m * srcA).round().clamp(0, 255);
      fg.setPixelRgba(x, y, p.r, p.g, p.b, outA);
    }
  }

  img.Image finalImage;
  if (modeName == BackgroundReplacementMode.transparent.name) {
    finalImage = fg;
  } else {
    final canvas = img.Image(width: w, height: h, numChannels: 4);
    if (modeName == BackgroundReplacementMode.white.name) {
      img.fill(canvas, color: img.ColorRgba8(255, 255, 255, 255));
    } else if (modeName == BackgroundReplacementMode.customColor.name) {
      img.fill(canvas, color: img.ColorRgba8(bgRed, bgGreen, bgBlue, 255));
    } else if (modeName == BackgroundReplacementMode.backgroundImage.name &&
        bgImageBytes != null) {
      final decodedBg = img.decodeImage(bgImageBytes);
      if (decodedBg != null) {
        final scaledBg = img.copyResize(
          img.bakeOrientation(decodedBg),
          width: w,
          height: h,
          interpolation: img.Interpolation.average,
        );
        img.compositeImage(canvas, scaledBg);
      } else {
        img.fill(canvas, color: img.ColorRgba8(255, 255, 255, 255));
      }
    } else {
      img.fill(canvas, color: img.ColorRgba8(255, 255, 255, 255));
    }
    img.compositeImage(canvas, fg);
    finalImage = canvas;
  }

  final Uint8List encoded;
  switch (outputFormatTag) {
    case 'webp':
      encoded = Uint8List.fromList(
        img.encodeWebP(
          finalImage,
          lossless: modeName == BackgroundReplacementMode.transparent.name,
          quality: quality,
          method: 4,
          alphaQuality: quality,
        ),
      );
    case 'jpg':
      encoded = Uint8List.fromList(img.encodeJpg(finalImage, quality: quality));
    default:
      encoded = Uint8List.fromList(img.encodePng(finalImage, level: 6));
  }

  return (bytes: encoded, width: w, height: h);
}
