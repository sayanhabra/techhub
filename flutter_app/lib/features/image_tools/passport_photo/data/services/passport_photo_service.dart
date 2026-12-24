import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:techhub_app/features/image_tools/data/services/image_file_service.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_error_code.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_dimensions_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_metadata_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/passport_photo/domain/models/passport_photo_config.dart';
import 'package:techhub_app/features/image_tools/passport_photo/domain/models/passport_sheet_config.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_dimension_utils.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_filename_utils.dart';

/// Offline passport photo generator & printable sheet composer running inside `Isolate.run`.
///
/// Guarantees:
/// - Calculates exact pixel dimensions from physical units and DPI.
/// - Never fabricates embedded DPI metadata or claims official government compliance.
/// - Prevents overlapping or out-of-bounds photos on printable sheets.
/// - Stores outputs safely inside `<appDocs>/techhub_image_outputs/passport_photo/`.
class PassportPhotoService {
  const PassportPhotoService({required ImageFileService fileService})
    : _fileService = fileService;

  static const String toolSlug = 'passport-photo';
  static const String outputSubDirectory = 'passport_photo';

  final ImageFileService _fileService;

  ImageProcessingException? validateConfig(PassportPhotoConfig config) {
    if (config.dpi < PassportPhotoConfig.minDpi ||
        config.dpi > PassportPhotoConfig.maxDpi) {
      return ImageProcessingException.invalidDimensions(
        'DPI must be between ${PassportPhotoConfig.minDpi} and ${PassportPhotoConfig.maxDpi}.',
      );
    }
    if (config.effectivePhysicalWidth <= 0 ||
        config.effectivePhysicalHeight <= 0) {
      return ImageProcessingException.invalidDimensions(
        'Photo width and height must be positive values.',
      );
    }
    final px = config.outputPixelDimensions;
    if (px.widthPx < 1 ||
        px.heightPx < 1 ||
        px.widthPx > PassportPhotoConfig.maxPhotoDimensionPx ||
        px.heightPx > PassportPhotoConfig.maxPhotoDimensionPx ||
        px.widthPx * px.heightPx > PassportPhotoConfig.maxPhotoTotalPixels) {
      return ImageProcessingException.dimensionsTooLarge(
        '${px.widthPx} × ${px.heightPx} px exceeds safe mobile output limits.',
      );
    }
    if (!config.cropRect.isValid) {
      return ImageProcessingException.invalidDimensions(
        'Portrait crop bounds are invalid.',
      );
    }
    if (config.backgroundOption == PassportBackgroundOption.transparent &&
        config.outputFormat == ImageFormat.jpeg) {
      return ImageProcessingException.unsupportedFormat(
        'JPEG cannot store transparency. Choose PNG or select a solid background.',
      );
    }
    return null;
  }

  /// Generates a single cropped & resized passport photo at exact calculated pixels.
  Future<ImageProcessingResult> generateSinglePhoto({
    required ImageFileModel sourceFile,
    required PassportPhotoConfig config,
  }) async {
    final sw = Stopwatch()..start();
    try {
      final err = validateConfig(config);
      if (err != null) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: sourceFile,
          exception: err,
          duration: sw.elapsed,
        );
      }

      final file = File(sourceFile.filePath);
      if (!await file.exists()) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: sourceFile,
          exception: ImageProcessingException.fileNotFound(sourceFile.filePath),
          duration: sw.elapsed,
        );
      }

      final originalSize = await file.length();
      final sourceBytes = await file.readAsBytes();
      final px = config.outputPixelDimensions;
      final outExt = config.outputFormat.canonicalExtension;

      final encoded = await Isolate.run(
        () => _singlePassportWorker(
          sourceBytes: sourceBytes,
          left: config.cropRect.left,
          top: config.cropRect.top,
          right: config.cropRect.right,
          bottom: config.cropRect.bottom,
          targetWidth: px.widthPx,
          targetHeight: px.heightPx,
          outputFormatTag: outExt,
          quality: config.quality,
        ),
      );

      if (encoded == null) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: sourceFile,
          exception: ImageProcessingException.corruptedImage(
            'Could not decode portrait image.',
          ),
          duration: sw.elapsed,
        );
      }

      final outDir = await _fileService.getOutputDirectory(
        subDirectory: outputSubDirectory,
      );
      final outPath = await _fileService.createUniqueOutputPath(
        sourceFileName: sourceFile.fileName,
        operationTag: 'passport_${px.widthPx}x${px.heightPx}',
        outputFormat: config.outputFormat,
        customDirectory: outDir.path,
      );

      final outFile = File(outPath);
      await outFile.writeAsBytes(encoded, flush: true);

      final outSize = await outFile.length();
      final outStat = await outFile.stat();
      final outName = ImageFilenameUtils.extractFileName(outPath);
      final dims = ImageDimensionsModel.fromSize(
        width: px.widthPx,
        height: px.heightPx,
      );

      sw.stop();
      return ImageProcessingResult.success(
        originalFile: sourceFile.copyWith(fileSizeBytes: originalSize),
        outputFile: ImageFileModel(
          filePath: outPath,
          fileName: outName,
          fileSizeBytes: outSize,
          extension: outExt,
          format: config.outputFormat,
          metadata: ImageMetadataModel(
            width: px.widthPx,
            height: px.heightPx,
            fileSizeBytes: outSize,
            aspectRatio: ImageDimensionUtils.aspectRatio(
              px.widthPx,
              px.heightPx,
            ),
            mimeType: config.outputFormat.mimeType,
            supportsTransparency: config.outputFormat.supportsTransparency,
            hasTransparency:
                config.backgroundOption == PassportBackgroundOption.transparent,
            frameCount: 1,
            isAnimated: false,
            createdAt: outStat.changed,
            modifiedAt: outStat.modified,
          ),
        ),
        outputDimensions: dims,
        duration: sw.elapsed,
        note:
            'Calculated for ${config.dpi} DPI (${px.widthPx} × ${px.heightPx} px). Verify embedded DPI metadata in print software if required.',
      );
    } catch (error, stackTrace) {
      sw.stop();
      return ImageProcessingResult.failure(
        originalFile: sourceFile,
        exception: ImageProcessingException.fromError(
          error,
          stackTrace: stackTrace,
        ),
        duration: sw.elapsed,
      );
    }
  }

  /// Generates a printable multi-copy sheet from [singlePhotoFile].
  Future<ImageProcessingResult> generatePrintableSheet({
    required ImageFileModel singlePhotoFile,
    required PassportPhotoConfig config,
  }) async {
    final sw = Stopwatch()..start();
    try {
      final px = config.outputPixelDimensions;
      final layout = config.sheetConfig.computeLayout(
        photoWidthPx: px.widthPx,
        photoHeightPx: px.heightPx,
        dpi: config.dpi,
      );

      if (!layout.isValid) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: singlePhotoFile,
          exception: ImageProcessingException.invalidDimensions(
            'Photo size or margins are too large to fit on the selected sheet.',
          ),
          duration: sw.elapsed,
        );
      }

      if (layout.sheetWidthPx * layout.sheetHeightPx >
          PassportSheetConfig.maxSheetTotalPixels) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: singlePhotoFile,
          exception: ImageProcessingException.dimensionsTooLarge(
            'Sheet resolution (${layout.sheetWidthPx} × ${layout.sheetHeightPx} px) exceeds memory limits. Lower DPI or choose a smaller sheet.',
          ),
          duration: sw.elapsed,
        );
      }

      final file = File(singlePhotoFile.filePath);
      if (!await file.exists()) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: singlePhotoFile,
          exception: ImageProcessingException.fileNotFound(
            singlePhotoFile.filePath,
          ),
          duration: sw.elapsed,
        );
      }

      final photoBytes = await file.readAsBytes();
      final outExt = config.outputFormat.canonicalExtension;
      final drawGuides = config.sheetConfig.drawCutGuides;

      final encoded = await Isolate.run(
        () => _sheetWorker(
          photoBytes: photoBytes,
          sheetW: layout.sheetWidthPx,
          sheetH: layout.sheetHeightPx,
          photoW: layout.photoWidthPx,
          photoH: layout.photoHeightPx,
          marginPx: layout.marginPx,
          spacingPx: layout.spacingPx,
          cols: layout.columns,
          placedCount: layout.placedCount,
          drawCutGuides: drawGuides,
          outputFormatTag: outExt,
          quality: config.quality,
        ),
      );

      if (encoded == null) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: singlePhotoFile,
          exception: ImageProcessingException.processingFailed(
            'Could not compose printable sheet.',
          ),
          duration: sw.elapsed,
        );
      }

      final outDir = await _fileService.getOutputDirectory(
        subDirectory: outputSubDirectory,
      );
      final outPath = await _fileService.createUniqueOutputPath(
        sourceFileName: singlePhotoFile.fileName,
        operationTag: 'sheet_${layout.placedCount}up',
        outputFormat: config.outputFormat,
        customDirectory: outDir.path,
      );

      final outFile = File(outPath);
      await outFile.writeAsBytes(encoded, flush: true);

      final outSize = await outFile.length();
      final outStat = await outFile.stat();
      final outName = ImageFilenameUtils.extractFileName(outPath);
      final dims = ImageDimensionsModel.fromSize(
        width: layout.sheetWidthPx,
        height: layout.sheetHeightPx,
      );

      sw.stop();
      return ImageProcessingResult.success(
        originalFile: singlePhotoFile,
        outputFile: ImageFileModel(
          filePath: outPath,
          fileName: outName,
          fileSizeBytes: outSize,
          extension: outExt,
          format: config.outputFormat,
          metadata: ImageMetadataModel(
            width: layout.sheetWidthPx,
            height: layout.sheetHeightPx,
            fileSizeBytes: outSize,
            aspectRatio: ImageDimensionUtils.aspectRatio(
              layout.sheetWidthPx,
              layout.sheetHeightPx,
            ),
            mimeType: config.outputFormat.mimeType,
            supportsTransparency: config.outputFormat.supportsTransparency,
            hasTransparency: false,
            frameCount: 1,
            isAnimated: false,
            createdAt: outStat.changed,
            modifiedAt: outStat.modified,
          ),
        ),
        outputDimensions: dims,
        duration: sw.elapsed,
        note:
            '${layout.placedCount} copies placed on ${config.sheetConfig.preset.label} (${config.dpi} DPI calculation).',
      );
    } catch (error, stackTrace) {
      sw.stop();
      return ImageProcessingResult.failure(
        originalFile: singlePhotoFile,
        exception: ImageProcessingException.fromError(
          error,
          stackTrace: stackTrace,
        ),
        duration: sw.elapsed,
      );
    }
  }
}

Uint8List? _singlePassportWorker({
  required Uint8List sourceBytes,
  required double left,
  required double top,
  required double right,
  required double bottom,
  required int targetWidth,
  required int targetHeight,
  required String outputFormatTag,
  required int quality,
}) {
  final raw = img.decodeImage(sourceBytes);
  if (raw == null) return null;
  final oriented = img.bakeOrientation(raw);

  final safeL = left.clamp(0.0, 0.99);
  final safeT = top.clamp(0.0, 0.99);
  final safeR = right.clamp(safeL + 0.01, 1.0);
  final safeB = bottom.clamp(safeT + 0.01, 1.0);

  final cropX = (safeL * oriented.width).round().clamp(0, oriented.width - 1);
  final cropY = (safeT * oriented.height).round().clamp(0, oriented.height - 1);
  final cropW = ((safeR - safeL) * oriented.width)
      .round()
      .clamp(1, oriented.width - cropX);
  final cropH = ((safeB - safeT) * oriented.height)
      .round()
      .clamp(1, oriented.height - cropY);

  final cropped = img.copyCrop(
    oriented,
    x: cropX,
    y: cropY,
    width: cropW,
    height: cropH,
  );
  final interp = (targetWidth <= cropW && targetHeight <= cropH)
      ? img.Interpolation.average
      : img.Interpolation.cubic;
  var resized = img.copyResize(
    cropped,
    width: targetWidth,
    height: targetHeight,
    interpolation: interp,
  );

  if (outputFormatTag == 'jpg' && resized.hasAlpha) {
    final flat = img.Image(width: targetWidth, height: targetHeight);
    img.fill(flat, color: img.ColorRgb8(255, 255, 255));
    img.compositeImage(flat, resized);
    resized = flat;
  }

  return outputFormatTag == 'png'
      ? Uint8List.fromList(img.encodePng(resized, level: 6))
      : Uint8List.fromList(img.encodeJpg(resized, quality: quality));
}

Uint8List? _sheetWorker({
  required Uint8List photoBytes,
  required int sheetW,
  required int sheetH,
  required int photoW,
  required int photoH,
  required int marginPx,
  required int spacingPx,
  required int cols,
  required int placedCount,
  required bool drawCutGuides,
  required String outputFormatTag,
  required int quality,
}) {
  final photo = img.decodeImage(photoBytes);
  if (photo == null) return null;

  final sheet = img.Image(width: sheetW, height: sheetH);
  img.fill(sheet, color: img.ColorRgb8(255, 255, 255));

  final sizedPhoto = (photo.width == photoW && photo.height == photoH)
      ? photo
      : img.copyResize(
          photo,
          width: photoW,
          height: photoH,
          interpolation: img.Interpolation.average,
        );

  final guideColor = img.ColorRgb8(180, 188, 200);

  for (var i = 0; i < placedCount; i++) {
    final r = i ~/ cols;
    final c = i % cols;
    final dstX = marginPx + c * (photoW + spacingPx);
    final dstY = marginPx + r * (photoH + spacingPx);

    if (dstX + photoW > sheetW || dstY + photoH > sheetH) continue;

    img.compositeImage(sheet, sizedPhoto, dstX: dstX, dstY: dstY);

    if (drawCutGuides) {
      img.drawRect(
        sheet,
        x1: dstX,
        y1: dstY,
        x2: dstX + photoW - 1,
        y2: dstY + photoH - 1,
        color: guideColor,
        thickness: 1,
      );
    }
  }

  return outputFormatTag == 'png'
      ? Uint8List.fromList(img.encodePng(sheet, level: 6))
      : Uint8List.fromList(img.encodeJpg(sheet, quality: quality));
}
