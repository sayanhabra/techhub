import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:techhub_app/features/image_tools/data/services/image_file_service.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_error_code.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_dimensions_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_metadata_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/editor/domain/models/image_edit_config.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_dimension_utils.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_filename_utils.dart';

/// Offline non-destructive image editor engine running all pixel work in `Isolate.run`.
///
/// Exact pipeline order:
/// 1. Normalize EXIF orientation (`bakeOrientation`)
/// 2. Rotate clockwise (`rotationTurns * 90°`)
/// 3. Flip horizontally / vertically
/// 4. Crop normalized rectangle
/// 5. Single-pass tone/color adjustments (exposure → brightness → contrast → warmth → saturation → grayscale → sepia)
/// 6. Spatial effects (blur → sharpen unsharp mask → vignette)
/// 7. Flatten alpha onto white only for JPEG; preserve alpha for PNG/WebP
/// 8. Encode once
class ImageEditorService {
  const ImageEditorService({required ImageFileService fileService})
    : _fileService = fileService;

  static const String toolSlug = 'image-editor';
  static const String outputSubDirectory = 'edited';

  final ImageFileService _fileService;

  Future<Uint8List> preparePreviewBase(
    String filePath, {
    int maxEdgePx = 720,
  }) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw ImageProcessingException.fileNotFound('Missing file: $filePath');
    }
    final bytes = await file.readAsBytes();
    final preview = await Isolate.run(
      () => _preparePreviewWorker(bytes, maxEdgePx),
    );
    if (preview == null) {
      throw ImageProcessingException.corruptedImage(
        'Could not decode preview for $filePath',
      );
    }
    return preview;
  }

  Future<Uint8List?> renderPreview({
    required Uint8List previewBaseBytes,
    required ImageEditConfig config,
  }) {
    final adj = config.adjustments;
    return Isolate.run(
      () => _applyPipelineWorker(
        sourceBytes: previewBaseBytes,
        rotationTurns: config.rotationTurns,
        flipHorizontal: config.flipHorizontal,
        flipVertical: config.flipVertical,
        left: config.cropRect.left,
        top: config.cropRect.top,
        right: config.cropRect.right,
        bottom: config.cropRect.bottom,
        brightness: adj.brightness,
        contrast: adj.contrast,
        saturation: adj.saturation,
        exposure: adj.exposure,
        warmth: adj.warmth,
        blur: adj.blur,
        sharpen: adj.sharpen,
        vignette: adj.vignette,
        grayscale: adj.grayscale,
        sepia: adj.sepia,
        outputFormatTag: 'png_or_jpg_preview',
        quality: 85,
        stripMetadata: true,
        isPreview: true,
      )?.bytes,
    );
  }

  Future<ImageProcessingResult> exportEditedImage({
    required ImageFileModel originalFile,
    required ImageEditConfig config,
  }) async {
    final sw = Stopwatch()..start();

    try {
      if (!config.adjustments.isValid) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: originalFile,
          exception: ImageProcessingException.processingFailed(
            'Adjustment values are outside safe bounds.',
          ),
          duration: sw.elapsed,
        );
      }

      if (!config.cropRect.isValid) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: originalFile,
          exception: ImageProcessingException.invalidDimensions(
            'Crop rectangle is invalid.',
          ),
          duration: sw.elapsed,
        );
      }

      if (!ImageEditConfig.supportedOutputFormats.contains(
        config.outputFormat,
      )) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: originalFile,
          exception: ImageProcessingException.unsupportedFormat(
            '${config.outputFormat.label} export is not supported.',
          ),
          duration: sw.elapsed,
        );
      }

      final sourceFile = File(originalFile.filePath);
      if (!await sourceFile.exists()) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: originalFile,
          exception: ImageProcessingException.fileNotFound(
            originalFile.filePath,
          ),
          duration: sw.elapsed,
        );
      }

      final originalSize = await sourceFile.length();
      final sourceBytes = await sourceFile.readAsBytes();
      final adj = config.adjustments;
      final outExt = config.outputFormat.canonicalExtension;

      final payload = await Isolate.run(
        () => _applyPipelineWorker(
          sourceBytes: sourceBytes,
          rotationTurns: config.rotationTurns,
          flipHorizontal: config.flipHorizontal,
          flipVertical: config.flipVertical,
          left: config.cropRect.left,
          top: config.cropRect.top,
          right: config.cropRect.right,
          bottom: config.cropRect.bottom,
          brightness: adj.brightness,
          contrast: adj.contrast,
          saturation: adj.saturation,
          exposure: adj.exposure,
          warmth: adj.warmth,
          blur: adj.blur,
          sharpen: adj.sharpen,
          vignette: adj.vignette,
          grayscale: adj.grayscale,
          sepia: adj.sepia,
          outputFormatTag: outExt,
          quality: config.quality,
          stripMetadata: config.stripMetadata,
          isPreview: false,
        ),
      );

      if (payload == null) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: originalFile,
          exception: ImageProcessingException.corruptedImage(
            'Failed to process ${originalFile.fileName}.',
          ),
          duration: sw.elapsed,
        );
      }

      if (payload.isAnimated) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: originalFile,
          exception: ImageProcessingException.unsupportedAnimatedImage(),
          duration: sw.elapsed,
        );
      }

      final outDir = await _fileService.getOutputDirectory(
        subDirectory: outputSubDirectory,
      );
      final outPath = await _fileService.createUniqueOutputPath(
        sourceFileName: originalFile.fileName,
        operationTag: 'edited',
        outputFormat: config.outputFormat,
        customDirectory: outDir.path,
      );

      final outFile = File(outPath);
      await outFile.writeAsBytes(payload.bytes, flush: true);

      if (!await outFile.exists() || await outFile.length() <= 0) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: originalFile,
          exception: ImageProcessingException.processingFailed(
            'Edited output file could not be written.',
          ),
          duration: sw.elapsed,
        );
      }

      final outputSize = await outFile.length();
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
        fileSizeBytes: outputSize,
        extension: outExt,
        format: config.outputFormat,
        metadata: ImageMetadataModel(
          width: payload.outputWidth,
          height: payload.outputHeight,
          fileSizeBytes: outputSize,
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
        originalFile: originalFile.copyWith(fileSizeBytes: originalSize),
        outputFile: outputModel,
        originalDimensions: origDims,
        outputDimensions: outDims,
        duration: sw.elapsed,
        note: payload.notes.isEmpty ? null : payload.notes.join(' '),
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

Uint8List? _preparePreviewWorker(Uint8List sourceBytes, int maxEdgePx) {
  final raw = img.decodeImage(sourceBytes);
  if (raw == null) return null;
  var oriented = img.bakeOrientation(raw);
  final maxEdge = oriented.width > oriented.height
      ? oriented.width
      : oriented.height;
  if (maxEdge > maxEdgePx) {
    if (oriented.width >= oriented.height) {
      oriented = img.copyResize(
        oriented,
        width: maxEdgePx,
        interpolation: img.Interpolation.average,
      );
    } else {
      oriented = img.copyResize(
        oriented,
        height: maxEdgePx,
        interpolation: img.Interpolation.average,
      );
    }
  }
  return oriented.hasAlpha
      ? Uint8List.fromList(img.encodePng(oriented, level: 2))
      : Uint8List.fromList(img.encodeJpg(oriented, quality: 88));
}

class _EditorWorkerOutput {
  const _EditorWorkerOutput({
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

_EditorWorkerOutput? _applyPipelineWorker({
  required Uint8List sourceBytes,
  required int rotationTurns,
  required bool flipHorizontal,
  required bool flipVertical,
  required double left,
  required double top,
  required double right,
  required double bottom,
  required double brightness,
  required double contrast,
  required double saturation,
  required double exposure,
  required double warmth,
  required int blur,
  required double sharpen,
  required double vignette,
  required bool grayscale,
  required bool sepia,
  required String outputFormatTag,
  required int quality,
  required bool stripMetadata,
  required bool isPreview,
}) {
  final raw = img.decodeImage(sourceBytes);
  if (raw == null) return null;

  if (!isPreview && raw.numFrames > 1) {
    return _EditorWorkerOutput(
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

  // 1. Normalize EXIF orientation (preview base is already oriented, idempotent).
  var working = isPreview ? raw : img.bakeOrientation(raw);
  final origW = working.width;
  final origH = working.height;
  final inputHasAlpha = working.hasAlpha;
  final notes = <String>[];

  // 2. Rotate clockwise.
  final turns = ((rotationTurns % 4) + 4) % 4;
  if (turns != 0) {
    working = img.copyRotate(working, angle: turns * 90);
  }

  // 3. Flip horizontal / vertical.
  if (flipHorizontal) {
    working = img.flipHorizontal(working);
  }
  if (flipVertical) {
    working = img.flipVertical(working);
  }

  // 4. Crop normalized rectangle.
  final safeL = left.clamp(0.0, 0.99);
  final safeT = top.clamp(0.0, 0.99);
  final safeR = right.clamp(safeL + 0.01, 1.0);
  final safeB = bottom.clamp(safeT + 0.01, 1.0);
  final cropX = (safeL * working.width).round().clamp(0, working.width - 1);
  final cropY = (safeT * working.height).round().clamp(0, working.height - 1);
  final cropW = ((safeR - safeL) * working.width).round().clamp(
    1,
    working.width - cropX,
  );
  final cropH = ((safeB - safeT) * working.height).round().clamp(
    1,
    working.height - cropY,
  );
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

  // 5. Single-pass per-pixel tone & color adjustments.
  final hasToneOps =
      exposure != 0.0 ||
      brightness != 0.0 ||
      contrast != 0.0 ||
      warmth != 0.0 ||
      saturation != 0.0 ||
      grayscale ||
      sepia;

  if (hasToneOps) {
    final exposureGain = math.pow(2.0, exposure).toDouble();
    final brightOffset = brightness * 128.0;
    final contrastFactor = (1.0 + contrast).clamp(0.1, 2.0);
    final satFactor = 1.0 + saturation;
    final warmShift = warmth * 38.0;

    for (var y = 0; y < working.height; y++) {
      for (var x = 0; x < working.width; x++) {
        final p = working.getPixel(x, y);
        var r = p.r.toDouble();
        var g = p.g.toDouble();
        var b = p.b.toDouble();

        // Exposure
        if (exposure != 0.0) {
          r *= exposureGain;
          g *= exposureGain;
          b *= exposureGain;
        }
        // Brightness
        if (brightness != 0.0) {
          r += brightOffset;
          g += brightOffset;
          b += brightOffset;
        }
        // Contrast
        if (contrast != 0.0) {
          r = (r - 128.0) * contrastFactor + 128.0;
          g = (g - 128.0) * contrastFactor + 128.0;
          b = (b - 128.0) * contrastFactor + 128.0;
        }
        // Warmth
        if (warmth != 0.0) {
          r += warmShift;
          b -= warmShift;
        }
        // Saturation
        if (saturation != 0.0) {
          final lum = 0.299 * r + 0.587 * g + 0.114 * b;
          r = lum + (r - lum) * satFactor;
          g = lum + (g - lum) * satFactor;
          b = lum + (b - lum) * satFactor;
        }
        // Grayscale
        if (grayscale) {
          final lum = 0.299 * r + 0.587 * g + 0.114 * b;
          r = lum;
          g = lum;
          b = lum;
        }
        // Sepia
        if (sepia) {
          final sr = 0.393 * r + 0.769 * g + 0.189 * b;
          final sg = 0.349 * r + 0.686 * g + 0.168 * b;
          final sb = 0.272 * r + 0.534 * g + 0.131 * b;
          r = sr;
          g = sg;
          b = sb;
        }

        if (working.hasAlpha) {
          working.setPixelRgba(
            x,
            y,
            r.round().clamp(0, 255),
            g.round().clamp(0, 255),
            b.round().clamp(0, 255),
            p.a.round().clamp(0, 255),
          );
        } else {
          working.setPixelRgb(
            x,
            y,
            r.round().clamp(0, 255),
            g.round().clamp(0, 255),
            b.round().clamp(0, 255),
          );
        }
      }
    }
  }

  // 6a. Blur.
  if (blur > 0) {
    working = img.gaussianBlur(working, radius: blur);
  }

  // 6b. Sharpen (unsharp mask blend).
  if (sharpen > 0.0) {
    final blurred = img.gaussianBlur(working.clone(), radius: 1);
    final amount = sharpen * 1.4;
    for (var y = 0; y < working.height; y++) {
      for (var x = 0; x < working.width; x++) {
        final orig = working.getPixel(x, y);
        final soft = blurred.getPixel(x, y);
        final nr = (orig.r + (orig.r - soft.r) * amount).round().clamp(0, 255);
        final ng = (orig.g + (orig.g - soft.g) * amount).round().clamp(0, 255);
        final nb = (orig.b + (orig.b - soft.b) * amount).round().clamp(0, 255);
        if (working.hasAlpha) {
          working.setPixelRgba(x, y, nr, ng, nb, orig.a.round().clamp(0, 255));
        } else {
          working.setPixelRgb(x, y, nr, ng, nb);
        }
      }
    }
  }

  // 6c. Vignette (radial corner falloff).
  if (vignette > 0.0) {
    final cx = working.width / 2.0;
    final cy = working.height / 2.0;
    final maxDist = math.sqrt(cx * cx + cy * cy);
    for (var y = 0; y < working.height; y++) {
      final dy = y - cy;
      for (var x = 0; x < working.width; x++) {
        final dx = x - cx;
        final normDist = math.sqrt(dx * dx + dy * dy) / maxDist;
        final t = ((normDist - 0.35) / 0.65).clamp(0.0, 1.0);
        final factor = (1.0 - vignette * (t * t)).clamp(0.0, 1.0);
        final p = working.getPixel(x, y);
        final nr = (p.r * factor).round().clamp(0, 255);
        final ng = (p.g * factor).round().clamp(0, 255);
        final nb = (p.b * factor).round().clamp(0, 255);
        if (working.hasAlpha) {
          working.setPixelRgba(x, y, nr, ng, nb, p.a.round().clamp(0, 255));
        } else {
          working.setPixelRgb(x, y, nr, ng, nb);
        }
      }
    }
  }

  // 7. Encode preview or final output.
  if (isPreview) {
    final previewBytes = working.hasAlpha
        ? Uint8List.fromList(img.encodePng(working, level: 1))
        : Uint8List.fromList(img.encodeJpg(working, quality: 82));
    return _EditorWorkerOutput(
      bytes: previewBytes,
      originalWidth: origW,
      originalHeight: origH,
      outputWidth: working.width,
      outputHeight: working.height,
      outputHasAlpha: working.hasAlpha,
      notes: const [],
    );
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
    default:
      encoded = Uint8List.fromList(img.encodeJpg(working, quality: quality));
  }

  return _EditorWorkerOutput(
    bytes: encoded,
    originalWidth: origW,
    originalHeight: origH,
    outputWidth: working.width,
    outputHeight: working.height,
    outputHasAlpha: outputHasAlpha,
    notes: notes,
  );
}
