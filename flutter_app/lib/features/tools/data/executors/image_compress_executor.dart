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

/// On-device image compression executor mapped to `image-compress`.
///
/// Validates extension, file size (<= 25 MB), and binary magic header before
/// decoding, compresses in a background [Isolate], and writes to temporary
/// storage without modifying the user's original file.
class ImageCompressExecutor
    implements ToolExecutor<ImageCompressInput, ImageCompressOutput> {
  ImageCompressExecutor({TempDirectoryProvider? tempDirectoryProvider})
    : _tempDirectoryProvider = tempDirectoryProvider ?? getTemporaryDirectory;

  static const String toolSlug = 'image-compress';
  static const int maxFileSizeBytes = 25 * 1024 * 1024;
  static const Set<String> allowedExtensions = {'jpg', 'jpeg', 'png', 'webp'};

  final TempDirectoryProvider _tempDirectoryProvider;

  @override
  String get slug => toolSlug;

  @override
  ToolCapabilityKind get capabilityKind => ToolCapabilityKind.local;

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

    if (!_hasValidImageMagicHeader(sourceBytes)) {
      return const ToolExecutionFailure(
        code: ToolValidationCode.invalidFileType,
      );
    }

    final ext = _extractExtension(input.fileName);
    final isPng = ext == 'png';
    final quality = input.quality;
    final maxWidth = input.maxWidth;

    final _CompressedPayload? compressed;
    try {
      compressed = await Isolate.run(
        () => _compressInIsolate(
          sourceBytes: sourceBytes,
          quality: quality,
          maxWidth: maxWidth,
          encodeAsPng: isPng,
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
      final outExt = compressed.format == 'PNG' ? 'png' : 'jpg';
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

  static bool _hasValidImageMagicHeader(Uint8List bytes) {
    if (bytes.length < 12) return false;
    // JPEG: FF D8 FF
    if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) {
      return true;
    }
    // PNG: 89 50 4E 47 0D 0A 1A 0A
    if (bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return true;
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
      return true;
    }
    return false;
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
    required this.format,
  });

  final Uint8List bytes;
  final int width;
  final int height;
  final String format;
}

_CompressedPayload? _compressInIsolate({
  required Uint8List sourceBytes,
  required int quality,
  required int? maxWidth,
  required bool encodeAsPng,
}) {
  final decoded = img.decodeImage(sourceBytes);
  if (decoded == null) return null;

  var processed = decoded;
  if (maxWidth != null && maxWidth > 0 && decoded.width > maxWidth) {
    processed = img.copyResize(decoded, width: maxWidth);
  }

  final Uint8List encodedBytes;
  final String format;
  if (encodeAsPng) {
    encodedBytes = Uint8List.fromList(img.encodePng(processed, level: 6));
    format = 'PNG';
  } else {
    encodedBytes = Uint8List.fromList(
      img.encodeJpg(processed, quality: quality),
    );
    format = 'JPG';
  }

  return _CompressedPayload(
    bytes: encodedBytes,
    width: processed.width,
    height: processed.height,
    format: format,
  );
}
