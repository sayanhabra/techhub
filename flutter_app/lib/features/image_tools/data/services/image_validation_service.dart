import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:techhub_app/features/image_tools/domain/enums/image_error_code.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_validation_config.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_validation_result.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_dimension_utils.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_file_size_formatter.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_filename_utils.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_format_detector.dart';

/// Shared image validation service checking existence, magic signature,
/// format capability, file size, corruption, pixel limits, duplicates, and animation.
abstract interface class ImageValidationService {
  Future<ImageValidationResult> validateFile(
    String filePath, {
    ImageValidationConfig config = const ImageValidationConfig(),
    Set<String> existingPaths = const {},
    bool verifyDecodable = true,
  });

  ImageValidationResult validateDimensions({
    required String filePath,
    required int width,
    required int height,
    ImageValidationConfig config = const ImageValidationConfig(),
    ImageFormat detectedFormat = ImageFormat.unknown,
    int fileSizeBytes = 0,
  });

  ImageValidationResult validateOutputFormat(
    ImageFormat format, {
    String filePath = '',
  });
}

class DefaultImageValidationService implements ImageValidationService {
  const DefaultImageValidationService();

  static const int _maxAnimationScanBytes = 8 * 1024 * 1024;

  @override
  Future<ImageValidationResult> validateFile(
    String filePath, {
    ImageValidationConfig config = const ImageValidationConfig(),
    Set<String> existingPaths = const {},
    bool verifyDecodable = true,
  }) async {
    final trimmedPath = filePath.trim();
    if (trimmedPath.isEmpty) {
      return ImageValidationResult.invalid(
        filePath: filePath,
        errorCode: ImageErrorCode.fileNotFound,
        userMessage: 'No image file path was provided.',
      );
    }

    if (existingPaths.contains(trimmedPath)) {
      return ImageValidationResult.invalid(
        filePath: trimmedPath,
        errorCode: ImageErrorCode.duplicateSelection,
        userMessage: 'This image is already selected.',
      );
    }

    final file = File(trimmedPath);
    if (!await file.exists()) {
      return ImageValidationResult.invalid(
        filePath: trimmedPath,
        errorCode: ImageErrorCode.fileNotFound,
        userMessage: 'The selected image file could not be found.',
      );
    }

    final int length;
    try {
      length = await file.length();
    } catch (_) {
      return ImageValidationResult.invalid(
        filePath: trimmedPath,
        errorCode: ImageErrorCode.corruptedImage,
        userMessage: 'Unable to read image file information.',
      );
    }

    if (length <= 0) {
      return ImageValidationResult.invalid(
        filePath: trimmedPath,
        errorCode: ImageErrorCode.emptyFile,
        userMessage: 'The selected image file is empty.',
      );
    }

    if (length > config.maxFileSizeBytes) {
      final limitLabel = ImageFileSizeFormatter.formatBytes(
        config.maxFileSizeBytes,
      );
      return ImageValidationResult.invalid(
        filePath: trimmedPath,
        errorCode: ImageErrorCode.fileTooLarge,
        fileSizeBytes: length,
        userMessage:
            'This image exceeds the maximum allowed size of $limitLabel.',
      );
    }

    final headerBytes = await _readHeaderBytes(
      file,
      length,
      ImageFormatDetector.signatureReadLength,
    );
    if (headerBytes == null) {
      return ImageValidationResult.invalid(
        filePath: trimmedPath,
        errorCode: ImageErrorCode.corruptedImage,
        fileSizeBytes: length,
        userMessage: 'Unable to read the image file header.',
      );
    }

    final detectedFormat = ImageFormatDetector.detectFromBytes(headerBytes);
    final extFormat = ImageFormat.fromExtension(
      ImageFilenameUtils.extractExtension(trimmedPath),
    );
    final warnings = <String>[];

    if (detectedFormat == ImageFormat.unknown) {
      return ImageValidationResult.invalid(
        filePath: trimmedPath,
        errorCode: ImageErrorCode.invalidSignature,
        fileSizeBytes: length,
        userMessage:
            'The file content does not match a recognized image format.',
      );
    }

    if (extFormat.isKnown && extFormat != detectedFormat) {
      warnings.add(
        'File extension (.${ImageFilenameUtils.extractExtension(trimmedPath)}) '
        'differs from detected format (${detectedFormat.label}).',
      );
    }

    if (!detectedFormat.canDecode) {
      return ImageValidationResult.invalid(
        filePath: trimmedPath,
        detectedFormat: detectedFormat,
        fileSizeBytes: length,
        errorCode: ImageErrorCode.unsupportedDecode,
        userMessage:
            '${detectedFormat.label} decoding is not currently supported offline.',
      );
    }

    final allowedInputs = config.effectiveAllowedInputFormats;
    if (!allowedInputs.contains(detectedFormat)) {
      return ImageValidationResult.invalid(
        filePath: trimmedPath,
        detectedFormat: detectedFormat,
        fileSizeBytes: length,
        errorCode: ImageErrorCode.unsupportedFormat,
        userMessage:
            '${detectedFormat.label} is not supported for this tool.',
      );
    }

    if (config.requiredOutputFormat != null) {
      final outCheck = validateOutputFormat(
        config.requiredOutputFormat!,
        filePath: trimmedPath,
      );
      if (!outCheck.isValid) return outCheck;
    }

    var isAnimated = false;
    int? frameCount;

    if (detectedFormat == ImageFormat.webp) {
      isAnimated = ImageFormatDetector.isAnimatedWebpHeader(headerBytes);
      if (isAnimated && !config.allowAnimated) {
        return ImageValidationResult.invalid(
          filePath: trimmedPath,
          detectedFormat: detectedFormat,
          fileSizeBytes: length,
          isAnimated: true,
          errorCode: ImageErrorCode.unsupportedAnimatedImage,
          userMessage:
              'Animated WebP images are not supported by this static-image operation.',
        );
      }
    }

    if (detectedFormat == ImageFormat.gif && length <= _maxAnimationScanBytes) {
      final gifProbe = await _readHeaderBytes(file, length, length);
      if (gifProbe != null) {
        final count = ImageFormatDetector.countGifFrames(gifProbe);
        frameCount = count > 0 ? count : null;
        isAnimated = count > 1;
        if (isAnimated && !config.allowAnimated) {
          return ImageValidationResult.invalid(
            filePath: trimmedPath,
            detectedFormat: detectedFormat,
            fileSizeBytes: length,
            isAnimated: true,
            frameCount: frameCount,
            errorCode: ImageErrorCode.unsupportedAnimatedImage,
            userMessage:
                'Animated GIFs cannot be processed by this static-image operation because animation frames would be lost.',
          );
        }
      }
    }

    if (verifyDecodable) {
      final Uint8List fullBytes;
      try {
        fullBytes = await file.readAsBytes();
      } catch (_) {
        return ImageValidationResult.invalid(
          filePath: trimmedPath,
          detectedFormat: detectedFormat,
          fileSizeBytes: length,
          errorCode: ImageErrorCode.corruptedImage,
          userMessage: 'Unable to read image bytes from storage.',
        );
      }

      final probe = await Isolate.run(() => _decodeProbeInIsolate(fullBytes));
      if (probe == null || probe.width <= 0 || probe.height <= 0) {
        return ImageValidationResult.invalid(
          filePath: trimmedPath,
          detectedFormat: detectedFormat,
          fileSizeBytes: length,
          errorCode: ImageErrorCode.corruptedImage,
          userMessage:
              'This image file appears corrupted or could not be decoded.',
        );
      }

      frameCount ??= probe.numFrames;
      if (probe.numFrames > 1) {
        isAnimated = true;
        if (!config.allowAnimated) {
          return ImageValidationResult.invalid(
            filePath: trimmedPath,
            detectedFormat: detectedFormat,
            fileSizeBytes: length,
            isAnimated: true,
            frameCount: probe.numFrames,
            errorCode: ImageErrorCode.unsupportedAnimatedImage,
            userMessage:
                'Animated ${detectedFormat.label} images cannot be processed by this static-image operation because animation frames would be lost.',
          );
        }
      }

      final dimCheck = validateDimensions(
        filePath: trimmedPath,
        width: probe.width,
        height: probe.height,
        config: config,
        detectedFormat: detectedFormat,
        fileSizeBytes: length,
      );
      if (!dimCheck.isValid) return dimCheck;
    }

    return ImageValidationResult.valid(
      filePath: trimmedPath,
      detectedFormat: detectedFormat,
      fileSizeBytes: length,
      isAnimated: isAnimated,
      frameCount: frameCount,
      warnings: warnings,
    );
  }

  @override
  ImageValidationResult validateDimensions({
    required String filePath,
    required int width,
    required int height,
    ImageValidationConfig config = const ImageValidationConfig(),
    ImageFormat detectedFormat = ImageFormat.unknown,
    int fileSizeBytes = 0,
  }) {
    if (width < config.minDimensionPx || height < config.minDimensionPx) {
      return ImageValidationResult.invalid(
        filePath: filePath,
        detectedFormat: detectedFormat,
        fileSizeBytes: fileSizeBytes,
        errorCode: ImageErrorCode.invalidDimensions,
        userMessage: 'Image dimensions must be positive values.',
      );
    }

    if (!ImageDimensionUtils.areValidDimensions(
      width: width,
      height: height,
      minDimensionPx: config.minDimensionPx,
      maxWidthPx: config.maxWidthPx,
      maxHeightPx: config.maxHeightPx,
      maxTotalPixels: config.maxTotalPixels,
    )) {
      return ImageValidationResult.invalid(
        filePath: filePath,
        detectedFormat: detectedFormat,
        fileSizeBytes: fileSizeBytes,
        errorCode: ImageErrorCode.dimensionsTooLarge,
        userMessage:
            'Image dimensions ($width × $height px) exceed the safe processing limit '
            '(${config.maxWidthPx} × ${config.maxHeightPx} px, '
            '${(config.maxTotalPixels / 1000000).toStringAsFixed(0)} MP).',
      );
    }

    return ImageValidationResult.valid(
      filePath: filePath,
      detectedFormat: detectedFormat,
      fileSizeBytes: fileSizeBytes,
    );
  }

  @override
  ImageValidationResult validateOutputFormat(
    ImageFormat format, {
    String filePath = '',
  }) {
    if (!format.canEncode) {
      return ImageValidationResult.invalid(
        filePath: filePath,
        detectedFormat: format,
        errorCode: ImageErrorCode.unsupportedEncode,
        userMessage:
            '${format.label} output encoding is not currently supported offline.',
      );
    }
    return ImageValidationResult.valid(
      filePath: filePath,
      detectedFormat: format,
      fileSizeBytes: 0,
    );
  }

  Future<Uint8List?> _readHeaderBytes(
    File file,
    int fileLength,
    int maxBytes,
  ) async {
    RandomAccessFile? raf;
    try {
      final readLen = fileLength < maxBytes ? fileLength : maxBytes;
      raf = await file.open(mode: FileMode.read);
      final buffer = Uint8List(readLen);
      await raf.readInto(buffer);
      return buffer;
    } catch (_) {
      return null;
    } finally {
      await raf?.close();
    }
  }
}

/// Top-level isolate-safe decode probe verifying real pixel dimensions & frames.
({int width, int height, int numFrames})? _decodeProbeInIsolate(
  Uint8List bytes,
) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;
  return (
    width: decoded.width,
    height: decoded.height,
    numFrames: decoded.numFrames,
  );
}
