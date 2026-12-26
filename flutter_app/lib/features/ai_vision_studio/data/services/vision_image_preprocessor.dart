import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:techhub_app/features/ai_vision_studio/domain/models/vision_image_input.dart';

/// Shared preprocessing service for AI Vision Studio.
///
/// Validates format, normalizes EXIF orientation, resizes to feature-specific
/// limits (preserving OCR legibility), strips metadata via re-encoding, and
/// leaves original user files untouched.
class VisionImagePreprocessor {
  VisionImagePreprocessor({
    Future<Directory> Function()? tempDirectoryProvider,
  }) : _tempDirProvider = tempDirectoryProvider ?? getTemporaryDirectory;

  static const int maxInputBytes = 10 * 1024 * 1024; // 10 MiB

  final Future<Directory> Function() _tempDirProvider;
  final Map<String, VisionImageInput> _cache = {};

  Future<VisionImageInput> preprocess({
    required String sourcePath,
    required String fileName,
    VisionPreprocessPreset preset = VisionPreprocessPreset.analysis,
    bool isCameraCapture = false,
  }) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw const FileSystemException('Selected image file was not found.');
    }
    final originalSize = await sourceFile.length();
    if (originalSize <= 0 || originalSize > maxInputBytes) {
      throw const FormatException('Image must be between 1 byte and 10 MB.');
    }

    final stat = await sourceFile.stat();
    final cacheKey =
        '$sourcePath|${stat.modified.microsecondsSinceEpoch}|$originalSize|${preset.name}';
    final cached = _cache[cacheKey];
    if (cached != null && await File(cached.processedPath).exists()) {
      return cached;
    }

    final rawBytes = await sourceFile.readAsBytes();
    final detectedMime = _detectMime(rawBytes);
    if (detectedMime == null) {
      throw const FormatException(
        'Unsupported or corrupted image format. Use JPEG, PNG, or WebP.',
      );
    }

    final maxDim = preset.maxDimension;
    final quality = preset.jpegQuality;
    final output = await Isolate.run(
      () => _processInIsolate(
        bytes: rawBytes,
        maxDimension: maxDim,
        quality: quality,
      ),
    );

    final tempRoot = await _tempDirProvider();
    final dir = Directory('${tempRoot.path}/vision_inputs');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final outPath =
        '${dir.path}/vision_${DateTime.now().microsecondsSinceEpoch}.jpg';
    final outFile = File(outPath);
    await outFile.writeAsBytes(output.bytes, flush: true);

    final result = VisionImageInput(
      processedPath: outPath,
      originalPath: sourcePath,
      fileName: fileName,
      mimeType: 'image/jpeg',
      width: output.width,
      height: output.height,
      originalSizeBytes: originalSize,
      processedSizeBytes: output.bytes.length,
      preset: preset,
      isCameraCapture: isCameraCapture,
    );
    _cache[cacheKey] = result;
    return result;
  }

  /// Delete a single temporary preprocessed copy (original file untouched).
  Future<void> disposeInput(VisionImageInput input) async {
    _cache.removeWhere((_, v) => v.processedPath == input.processedPath);
    final file = File(input.processedPath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  static String? _detectMime(Uint8List data) {
    if (data.length >= 3 &&
        data[0] == 0xFF &&
        data[1] == 0xD8 &&
        data[2] == 0xFF) {
      return 'image/jpeg';
    }
    if (data.length >= 8 &&
        data[0] == 0x89 &&
        data[1] == 0x50 &&
        data[2] == 0x4E &&
        data[3] == 0x47) {
      return 'image/png';
    }
    if (data.length >= 12 &&
        data[0] == 0x52 &&
        data[1] == 0x49 &&
        data[2] == 0x46 &&
        data[3] == 0x46 &&
        data[8] == 0x57 &&
        data[9] == 0x45 &&
        data[10] == 0x42 &&
        data[11] == 0x50) {
      return 'image/webp';
    }
    return null;
  }
}

class _ProcessedBytes {
  const _ProcessedBytes(this.bytes, this.width, this.height);
  final Uint8List bytes;
  final int width;
  final int height;
}

_ProcessedBytes _processInIsolate({
  required Uint8List bytes,
  required int maxDimension,
  required int quality,
}) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    throw const FormatException('Unable to decode image file.');
  }
  final oriented = img.bakeOrientation(decoded);
  final largest = oriented.width > oriented.height
      ? oriented.width
      : oriented.height;
  final resized = largest > maxDimension
      ? (oriented.width >= oriented.height
            ? img.copyResize(oriented, width: maxDimension)
            : img.copyResize(oriented, height: maxDimension))
      : oriented;

  // Re-encoding to JPEG strips EXIF/GPS metadata automatically.
  final encoded = Uint8List.fromList(img.encodeJpg(resized, quality: quality));
  return _ProcessedBytes(encoded, resized.width, resized.height);
}
