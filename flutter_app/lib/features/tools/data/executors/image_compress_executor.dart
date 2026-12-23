import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';

typedef TempDirectoryProvider = Future<Directory> Function();

/// Lightweight metadata extracted from a user-selected image file before compression.
class InspectedImageInfo {
  const InspectedImageInfo({
    required this.filePath,
    required this.fileName,
    required this.originalBytes,
    required this.width,
    required this.height,
    required this.formatLabel,
    required this.hasAlpha,
  });

  final String filePath;
  final String fileName;
  final int originalBytes;
  final int width;
  final int height;
  final String formatLabel;
  final bool hasAlpha;
}

/// On-device image compression executor mapped to `image-compress`.
///
/// Validates extension, file size (<= 25 MB), dimensions, target size, and
/// binary magic header before decoding in a background [Isolate]. Supports
/// JPEG, PNG, and WebP output, transparency preservation, resizing by
/// percentage/custom dimensions, target-KB binary search (where lossy
/// encoders support it), EXIF metadata stripping, and safe temporary output.
class ImageCompressExecutor
    implements ToolExecutor<ImageCompressInput, ImageCompressOutput> {
  ImageCompressExecutor({TempDirectoryProvider? tempDirectoryProvider})
    : _tempDirectoryProvider = tempDirectoryProvider ?? getTemporaryDirectory;

  static const String toolSlug = 'image-compress';
  static const int maxFileSizeBytes = 25 * 1024 * 1024;
  static const int maxDimensionPx = 10000;
  static const Set<String> allowedExtensions = {'jpg', 'jpeg', 'png', 'webp'};

  final TempDirectoryProvider _tempDirectoryProvider;

  @override
  String get slug => toolSlug;

  @override
  ToolCapabilityKind get capabilityKind => ToolCapabilityKind.local;

  /// Resolves recommended quality (`10..95`) for a given preset & format.
  static int recommendedQualityForPreset({
    required ImageCompressionPreset preset,
    required ImageOutputFormat outputFormat,
    required String sourceExtension,
    int customQuality = 75,
  }) {
    final effectiveFormat = _resolveFormat(outputFormat, sourceExtension);
    return switch (preset) {
      ImageCompressionPreset.lowSize => switch (effectiveFormat) {
        'WEBP' => 55,
        'PNG' => 40,
        _ => 50,
      },
      ImageCompressionPreset.balanced => switch (effectiveFormat) {
        'WEBP' => 75,
        'PNG' => 70,
        _ => 75,
      },
      ImageCompressionPreset.highQuality => switch (effectiveFormat) {
        'WEBP' => 88,
        'PNG' => 90,
        _ => 88,
      },
      ImageCompressionPreset.custom => customQuality.clamp(10, 95),
    };
  }

  /// Inspects dimensions, detected format, and alpha channel in a background Isolate.
  Future<InspectedImageInfo?> inspectImageFile({
    required String filePath,
    required String fileName,
  }) async {
    if (filePath.trim().isEmpty || fileName.trim().isEmpty) return null;
    final ext = _extractExtension(fileName);
    if (!allowedExtensions.contains(ext)) return null;
    final file = File(filePath);
    if (!await file.exists()) return null;
    final length = await file.length();
    if (length <= 0 || length > maxFileSizeBytes) return null;

    try {
      final bytes = await file.readAsBytes();
      final detected = _detectImageFormatFromMagic(bytes);
      if (detected == null) return null;
      final info = await Isolate.run(() {
        final decoded = img.decodeImage(bytes);
        if (decoded == null) return null;
        return (
          width: decoded.width,
          height: decoded.height,
          hasAlpha: decoded.hasAlpha,
        );
      });
      if (info == null) return null;
      return InspectedImageInfo(
        filePath: filePath,
        fileName: fileName,
        originalBytes: length,
        width: info.width,
        height: info.height,
        formatLabel: detected,
        hasAlpha: info.hasAlpha,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  ToolValidationCode? validate(ImageCompressInput input) {
    if (input.filePath.trim().isEmpty || input.fileName.trim().isEmpty) {
      return ToolValidationCode.missingFile;
    }

    final ext = _extractExtension(input.fileName);
    if (!allowedExtensions.contains(ext)) {
      return ToolValidationCode.invalidFileType;
    }

    if (input.quality < 10 || input.quality > 95) {
      return ToolValidationCode.invalidQuality;
    }

    if (input.scalePercent < 10 || input.scalePercent > 100) {
      return ToolValidationCode.invalidDimensions;
    }

    if (input.resizeMode == ImageResizeMode.customDimensions) {
      final w = input.targetWidth;
      final h = input.targetHeight;
      if ((w == null && h == null) ||
          (w != null && (w < 1 || w > maxDimensionPx)) ||
          (h != null && (h < 1 || h > maxDimensionPx))) {
        return ToolValidationCode.invalidDimensions;
      }
    }

    if (input.resizeMode == ImageResizeMode.maxWidth &&
        (input.maxWidth == null ||
            input.maxWidth! < 1 ||
            input.maxWidth! > maxDimensionPx)) {
      return ToolValidationCode.invalidDimensions;
    }

    final targetKb = input.targetSizeKb;
    if (targetKb != null && (targetKb < 10 || targetKb > 25600)) {
      return ToolValidationCode.invalidTargetSize;
    }

    return null;
  }

  @override
  Future<ToolExecutionResult<ImageCompressOutput>> execute(
    ImageCompressInput input,
  ) async {
    final sw = Stopwatch()..start();
    final validationError = validate(input);
    if (validationError != null) {
      return ToolExecutionFailure(code: validationError);
    }

    final sourceFile = File(input.filePath);
    if (!await sourceFile.exists()) {
      return const ToolExecutionFailure(code: ToolValidationCode.missingFile);
    }

    final originalBytesLen = await sourceFile.length();
    if (originalBytesLen <= 0) {
      return const ToolExecutionFailure(
        code: ToolValidationCode.unreadableImage,
      );
    }
    if (originalBytesLen > maxFileSizeBytes) {
      return const ToolExecutionFailure(code: ToolValidationCode.fileTooLarge);
    }

    final Uint8List sourceBytes;
    try {
      sourceBytes = await sourceFile.readAsBytes();
    } catch (_) {
      return const ToolExecutionFailure(
        code: ToolValidationCode.unreadableImage,
      );
    }

    final detectedSourceFormat = _detectImageFormatFromMagic(sourceBytes);
    if (detectedSourceFormat == null) {
      return const ToolExecutionFailure(
        code: ToolValidationCode.invalidFileType,
      );
    }

    final ext = _extractExtension(input.fileName);
    final effectiveFormat = _resolveFormat(input.outputFormat, ext);
    final effectiveQuality = input.preset == ImageCompressionPreset.custom
        ? input.quality
        : recommendedQualityForPreset(
            preset: input.preset,
            outputFormat: input.outputFormat,
            sourceExtension: ext,
            customQuality: input.quality,
          );

    final effectiveResizeMode =
        input.resizeMode ??
        ((input.maxWidth != null && input.maxWidth! > 0)
            ? ImageResizeMode.maxWidth
            : ImageResizeMode.original);

    final _CompressedPayload? compressed;
    try {
      compressed = await Isolate.run(
        () => _compressInIsolate(
          sourceBytes: sourceBytes,
          quality: effectiveQuality,
          resizeMode: effectiveResizeMode,
          maxWidth: input.maxWidth,
          scalePercent: input.scalePercent,
          targetWidth: input.targetWidth,
          targetHeight: input.targetHeight,
          maintainAspectRatio: input.maintainAspectRatio,
          targetFormat: effectiveFormat,
          targetSizeKb: input.targetSizeKb,
          stripMetadata: input.stripMetadata,
        ),
      );
    } catch (_) {
      return const ToolExecutionFailure(
        code: ToolValidationCode.unreadableImage,
      );
    }

    if (compressed == null) {
      return const ToolExecutionFailure(
        code: ToolValidationCode.unreadableImage,
      );
    }

    try {
      final tempDir = await _tempDirectoryProvider();
      final outDir = Directory(
        '${tempDir.path}${Platform.pathSeparator}techhub_compressed',
      );
      if (!await outDir.exists()) {
        await outDir.create(recursive: true);
      }

      final baseName = _sanitizeBaseName(input.fileName);
      final outExt = switch (compressed.format) {
        'PNG' => 'png',
        'WEBP' => 'webp',
        _ => 'jpg',
      };
      final outFileName =
          '${baseName}_compressed_${DateTime.now().microsecondsSinceEpoch}.$outExt';
      final outFile = File(
        '${outDir.path}${Platform.pathSeparator}$outFileName',
      );
      await outFile.writeAsBytes(compressed.bytes, flush: true);

      sw.stop();
      return ToolExecutionSuccess(
        output: ImageCompressOutput(
          outputFilePath: outFile.path,
          outputFileName: outFileName,
          originalBytes: originalBytesLen,
          compressedBytes: compressed.bytes.length,
          width: compressed.width,
          height: compressed.height,
          formatLabel: compressed.format,
          originalWidth: compressed.originalWidth,
          originalHeight: compressed.originalHeight,
          originalFormatLabel: detectedSourceFormat,
          hasAlpha: compressed.hasAlpha,
          alphaPreserved: compressed.alphaPreserved,
          metadataStripped: input.stripMetadata,
          targetSizeKb: input.targetSizeKb,
          targetSizeReached: compressed.targetSizeReached,
          note: compressed.note,
        ),
        summary:
            '${_formatKb(originalBytesLen)} → ${_formatKb(compressed.bytes.length)}',
        executedAt: DateTime.now().toUtc(),
        durationMs: sw.elapsedMilliseconds,
      );
    } catch (error) {
      return ToolExecutionFailure(
        code: ToolValidationCode.executionFailed,
        detail: error.toString(),
      );
    }
  }

  /// Safely deletes a temporary compressed artifact without touching originals.
  Future<void> deleteTempOutput(String outputPath) async {
    try {
      final file = File(outputPath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Best-effort temp cleanup.
    }
  }

  static String _resolveFormat(ImageOutputFormat format, String sourceExt) {
    return switch (format) {
      ImageOutputFormat.jpg => 'JPG',
      ImageOutputFormat.png => 'PNG',
      ImageOutputFormat.webp => 'WEBP',
      ImageOutputFormat.keepOriginal => switch (sourceExt) {
        'png' => 'PNG',
        'webp' => 'WEBP',
        _ => 'JPG',
      },
    };
  }

  static String _extractExtension(String fileName) {
    final dot = fileName.lastIndexOf('.');
    if (dot < 0 || dot == fileName.length - 1) return '';
    return fileName.substring(dot + 1).trim().toLowerCase();
  }

  static String _sanitizeBaseName(String fileName) {
    final dot = fileName.lastIndexOf('.');
    final raw = dot > 0 ? fileName.substring(0, dot) : fileName;
    final sanitized = raw.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    return sanitized.isEmpty ? 'image' : sanitized;
  }

  static String? _detectImageFormatFromMagic(Uint8List bytes) {
    if (bytes.length < 12) return null;
    // JPEG: FF D8 FF
    if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) {
      return 'JPG';
    }
    // PNG: 89 50 4E 47
    if (bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'PNG';
    }
    // WebP: "RIFF" .... "WEBP"
    if (bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'WEBP';
    }
    return null;
  }

  static String _formatKb(int bytes) {
    final kb = bytes / 1024;
    if (kb >= 1024) {
      return '${(kb / 1024).toStringAsFixed(1)} MB';
    }
    return '${kb.toStringAsFixed(1)} KB';
  }
}

class _CompressedPayload {
  const _CompressedPayload({
    required this.bytes,
    required this.width,
    required this.height,
    required this.originalWidth,
    required this.originalHeight,
    required this.format,
    required this.hasAlpha,
    required this.alphaPreserved,
    required this.targetSizeReached,
    this.note,
  });

  final Uint8List bytes;
  final int width;
  final int height;
  final int originalWidth;
  final int originalHeight;
  final String format;
  final bool hasAlpha;
  final bool alphaPreserved;
  final bool targetSizeReached;
  final String? note;
}

_CompressedPayload? _compressInIsolate({
  required Uint8List sourceBytes,
  required int quality,
  required ImageResizeMode resizeMode,
  required int? maxWidth,
  required int scalePercent,
  required int? targetWidth,
  required int? targetHeight,
  required bool maintainAspectRatio,
  required String targetFormat,
  required int? targetSizeKb,
  required bool stripMetadata,
}) {
  final decodedRaw = img.decodeImage(sourceBytes);
  if (decodedRaw == null) return null;
  final decoded = img.bakeOrientation(decodedRaw);

  final originalWidth = decoded.width;
  final originalHeight = decoded.height;
  final hasAlpha = decoded.hasAlpha;

  var processed = decoded;
  switch (resizeMode) {
    case ImageResizeMode.original:
      break;
    case ImageResizeMode.maxWidth:
      if (maxWidth != null && maxWidth > 0 && decoded.width > maxWidth) {
        processed = img.copyResize(decoded, width: maxWidth);
      }
    case ImageResizeMode.percentage:
      if (scalePercent < 100) {
        final nextW = (decoded.width * scalePercent / 100).round().clamp(
          1,
          decoded.width,
        );
        final nextH = (decoded.height * scalePercent / 100).round().clamp(
          1,
          decoded.height,
        );
        processed = img.copyResize(decoded, width: nextW, height: nextH);
      }
    case ImageResizeMode.customDimensions:
      final reqW = targetWidth;
      final reqH = targetHeight;
      if (maintainAspectRatio) {
        if (reqW != null && reqH != null) {
          final ratioW = reqW / decoded.width;
          final ratioH = reqH / decoded.height;
          final scale = ratioW < ratioH ? ratioW : ratioH;
          final fitW = (decoded.width * scale).round().clamp(1, reqW);
          final fitH = (decoded.height * scale).round().clamp(1, reqH);
          processed = img.copyResize(decoded, width: fitW, height: fitH);
        } else if (reqW != null) {
          processed = img.copyResize(decoded, width: reqW);
        } else if (reqH != null) {
          processed = img.copyResize(decoded, height: reqH);
        }
      } else {
        processed = img.copyResize(
          decoded,
          width: reqW ?? decoded.width,
          height: reqH ?? decoded.height,
        );
      }
  }

  final notes = <String>[];
  var alphaPreserved = true;

  if (targetFormat == 'JPG' && hasAlpha) {
    // JPEG does not support alpha transparency; flatten transparently over white cleanly.
    final flattened = img.Image(
      width: processed.width,
      height: processed.height,
    );
    img.fill(flattened, color: img.ColorRgb8(255, 255, 255));
    img.compositeImage(flattened, processed);
    processed = flattened;
    alphaPreserved = false;
    notes.add(
      'Transparency was flattened onto a white background because JPG does not support alpha.',
    );
  }

  if (stripMetadata) {
    processed.exif = img.ExifData();
  }

  Uint8List encodeAtQuality(int q) {
    switch (targetFormat) {
      case 'PNG':
        // Map quality 10..95 inversely onto PNG deflate level 9..2.
        final level = ((100 - q) / 10).round().clamp(2, 9);
        return Uint8List.fromList(img.encodePng(processed, level: level));
      case 'WEBP':
        return Uint8List.fromList(
          img.encodeWebP(
            processed,
            lossless: q >= 95,
            quality: q,
            method: 4,
            alphaQuality: q,
          ),
        );
      default:
        return Uint8List.fromList(img.encodeJpg(processed, quality: q));
    }
  }

  var encodedBytes = encodeAtQuality(quality);
  var targetReached = true;

  if (targetSizeKb != null) {
    final targetBytes = targetSizeKb * 1024;
    if (targetFormat == 'PNG') {
      final smallestPng = encodeAtQuality(10);
      if (smallestPng.length <= encodedBytes.length) {
        encodedBytes = smallestPng;
      }
      if (encodedBytes.length > targetBytes) {
        targetReached = false;
        notes.add(
          'PNG uses lossless compression; exact $targetSizeKb KB limit could not be met. Convert to JPG or WebP for smaller files.',
        );
      }
    } else if (encodedBytes.length > targetBytes) {
      // Binary search quality in [10..quality] to satisfy targetBytes cleanly.
      var low = 10;
      var high = quality - 1;
      Uint8List? bestFit;

      while (low <= high) {
        final mid = (low + high) ~/ 2;
        final candidate = encodeAtQuality(mid);
        if (candidate.length <= targetBytes) {
          bestFit = candidate;
          low = mid + 1;
        } else {
          high = mid - 1;
        }
      }

      if (bestFit != null) {
        encodedBytes = bestFit;
      } else {
        final minCandidate = encodeAtQuality(10);
        if (minCandidate.length < encodedBytes.length) {
          encodedBytes = minCandidate;
        }
        targetReached = encodedBytes.length <= targetBytes;
        if (!targetReached) {
          notes.add(
            'Returned smallest practical size at minimum quality; exact $targetSizeKb KB target requires smaller dimensions.',
          );
        }
      }
    }
  }

  return _CompressedPayload(
    bytes: encodedBytes,
    width: processed.width,
    height: processed.height,
    originalWidth: originalWidth,
    originalHeight: originalHeight,
    format: targetFormat,
    hasAlpha: hasAlpha,
    alphaPreserved: alphaPreserved,
    targetSizeReached: targetReached,
    note: notes.isEmpty ? null : notes.join(' '),
  );
}
