import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:techhub_app/features/image_tools/domain/enums/image_error_code.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_metadata_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_validation_config.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_dimension_utils.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_file_size_formatter.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_filename_utils.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_format_detector.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_orientation_utils.dart';

/// Real offline metadata extraction service using isolate-safe decoding.
abstract interface class ImageMetadataService {
  Future<ImageMetadataModel> extractMetadata(
    String filePath, {
    int maxBytes = ImageValidationConfig.defaultMaxFileSizeBytes,
    bool applyOrientationToDimensions = true,
  });

  Future<ImageFileModel> inspectImageFile(
    String filePath, {
    int maxBytes = ImageValidationConfig.defaultMaxFileSizeBytes,
    bool applyOrientationToDimensions = true,
  });
}

class DefaultImageMetadataService implements ImageMetadataService {
  const DefaultImageMetadataService();

  @override
  Future<ImageMetadataModel> extractMetadata(
    String filePath, {
    int maxBytes = ImageValidationConfig.defaultMaxFileSizeBytes,
    bool applyOrientationToDimensions = true,
  }) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw ImageProcessingException.fileNotFound('Missing file: $filePath');
    }

    final FileStat stat;
    try {
      stat = await file.stat();
    } catch (error, stackTrace) {
      throw ImageProcessingException.fromError(error, stackTrace: stackTrace);
    }

    if (stat.size <= 0) {
      throw ImageProcessingException.emptyFile('Empty file: $filePath');
    }

    if (stat.size > maxBytes) {
      throw ImageProcessingException.fileTooLarge(
        ImageFileSizeFormatter.formatBytes(maxBytes),
        technicalDetail: 'Actual size: ${stat.size} bytes',
      );
    }

    final Uint8List bytes;
    try {
      bytes = await file.readAsBytes();
    } catch (error, stackTrace) {
      throw ImageProcessingException.fromError(error, stackTrace: stackTrace);
    }

    final detectedFormat = ImageFormatDetector.detectFromBytes(bytes);
    if (detectedFormat == ImageFormat.unknown) {
      throw ImageProcessingException.invalidSignature(
        'Unrecognized image header for $filePath',
      );
    }
    if (!detectedFormat.canDecode) {
      throw ImageProcessingException.unsupportedFormat(
        '${detectedFormat.label} metadata decoding is not currently supported offline.',
        technicalDetail: 'Format: ${detectedFormat.name}',
      );
    }

    // Only isolate-safe primitives cross the isolate boundary.
    final extracted = await Isolate.run(
      () => _extractMetadataInIsolate(
        bytes: bytes,
        isJpeg: detectedFormat == ImageFormat.jpeg,
        isGif: detectedFormat == ImageFormat.gif,
        isWebp: detectedFormat == ImageFormat.webp,
        applyOrientationToDimensions: applyOrientationToDimensions,
      ),
    );

    if (extracted == null || extracted.width <= 0 || extracted.height <= 0) {
      throw ImageProcessingException.corruptedImage(
        'Decoder returned null for $filePath',
      );
    }

    return ImageMetadataModel(
      width: extracted.width,
      height: extracted.height,
      fileSizeBytes: stat.size,
      aspectRatio: ImageDimensionUtils.aspectRatio(
        extracted.width,
        extracted.height,
      ),
      mimeType: detectedFormat.mimeType,
      supportsTransparency: detectedFormat.supportsTransparency,
      hasTransparency: extracted.hasAlpha,
      exifOrientation: extracted.exifOrientation,
      frameCount: extracted.frameCount,
      isAnimated: extracted.isAnimated,
      createdAt: stat.changed,
      modifiedAt: stat.modified,
    );
  }

  @override
  Future<ImageFileModel> inspectImageFile(
    String filePath, {
    int maxBytes = ImageValidationConfig.defaultMaxFileSizeBytes,
    bool applyOrientationToDimensions = true,
  }) async {
    final metadata = await extractMetadata(
      filePath,
      maxBytes: maxBytes,
      applyOrientationToDimensions: applyOrientationToDimensions,
    );
    final fileName = ImageFilenameUtils.extractFileName(filePath);
    final ext = ImageFilenameUtils.normalizeExtension(
      ImageFilenameUtils.extractExtension(fileName),
    );
    return ImageFileModel(
      filePath: filePath,
      fileName: fileName,
      fileSizeBytes: metadata.fileSizeBytes,
      extension: ext,
      format: ImageFormat.fromMimeType(metadata.mimeType),
      metadata: metadata,
    );
  }
}

/// Top-level isolate worker extracting real image metadata from raw bytes.
///
/// Captures no providers, repositories, plugins, or UI context.
({
  int width,
  int height,
  bool hasAlpha,
  int? exifOrientation,
  int frameCount,
  bool isAnimated,
})?
_extractMetadataInIsolate({
  required Uint8List bytes,
  required bool isJpeg,
  required bool isGif,
  required bool isWebp,
  required bool applyOrientationToDimensions,
}) {
  final rawOrientation = isJpeg
      ? ImageOrientationUtils.readJpegExifOrientation(bytes)
      : null;

  final headerAnimatedWebp =
      isWebp && ImageFormatDetector.isAnimatedWebpHeader(bytes);
  final gifFrames = isGif ? ImageFormatDetector.countGifFrames(bytes) : 0;

  final decodedRaw = img.decodeImage(bytes);
  if (decodedRaw == null) return null;

  final exifOrientation =
      rawOrientation ?? decodedRaw.exif.imageIfd.orientation;
  final oriented = applyOrientationToDimensions
      ? img.bakeOrientation(decodedRaw)
      : decodedRaw;

  final decodedFrames = decodedRaw.numFrames;
  final frameCount = gifFrames > decodedFrames ? gifFrames : decodedFrames;
  final isAnimated = headerAnimatedWebp || frameCount > 1;

  return (
    width: oriented.width,
    height: oriented.height,
    hasAlpha: oriented.hasAlpha,
    exifOrientation: exifOrientation,
    frameCount: frameCount > 0 ? frameCount : 1,
    isAnimated: isAnimated,
  );
}

/// Reusable isolate-safe helper to normalize EXIF orientation before image ops.
Future<Uint8List?> normalizeImageOrientationInIsolate({
  required Uint8List sourceBytes,
  required ImageFormat outputFormat,
  int quality = 92,
}) {
  final formatTag = outputFormat.canonicalExtension;
  return Isolate.run(
    () => _normalizeOrientationWorker(
      sourceBytes: sourceBytes,
      formatTag: formatTag,
      quality: quality.clamp(1, 100),
    ),
  );
}

Uint8List? _normalizeOrientationWorker({
  required Uint8List sourceBytes,
  required String formatTag,
  required int quality,
}) {
  final decoded = img.decodeImage(sourceBytes);
  if (decoded == null) return null;
  final oriented = img.bakeOrientation(decoded);
  return switch (formatTag) {
    'png' => Uint8List.fromList(img.encodePng(oriented, level: 6)),
    'webp' => Uint8List.fromList(
      img.encodeWebP(
        oriented,
        lossless: quality >= 95,
        quality: quality,
        method: 4,
        alphaQuality: quality,
      ),
    ),
    'bmp' => Uint8List.fromList(img.encodeBmp(oriented)),
    'gif' => Uint8List.fromList(img.encodeGif(oriented)),
    _ => Uint8List.fromList(img.encodeJpg(oriented, quality: quality)),
  };
}
