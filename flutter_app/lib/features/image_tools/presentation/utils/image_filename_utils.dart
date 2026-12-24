import 'dart:io';

import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';

/// Safe output filename generation, extension normalization, and temp cleanup helpers.
abstract final class ImageFilenameUtils {
  /// Extracts the basename from a POSIX or Windows path.
  static String extractFileName(String path) {
    final trimmed = path.trim();
    if (trimmed.isEmpty) return '';
    final normalized = trimmed.replaceAll('\\', '/');
    final slash = normalized.lastIndexOf('/');
    return slash >= 0 ? normalized.substring(slash + 1) : normalized;
  }

  /// Extracts a lowercase normalized extension without a leading dot.
  static String extractExtension(String pathOrName) {
    final name = extractFileName(pathOrName);
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot == name.length - 1) return '';
    return name.substring(dot + 1).trim().toLowerCase();
  }

  /// Normalizes equivalent extensions (e.g. `jpeg` / `jpe` -> `jpg`, `dib` -> `bmp`).
  static String normalizeExtension(String rawExtension) {
    final ext = rawExtension.trim().toLowerCase().replaceFirst(
      RegExp(r'^\.+'),
      '',
    );
    return switch (ext) {
      'jpeg' || 'jpe' => 'jpg',
      'dib' => 'bmp',
      'heif' => 'heic',
      _ => ext,
    };
  }

  /// Strips path characters and invalid filename symbols safely.
  static String sanitizeBaseName(String fileName, {String fallback = 'image'}) {
    final name = extractFileName(fileName);
    final dot = name.lastIndexOf('.');
    final raw = dot > 0 ? name.substring(0, dot) : name;
    final clean = raw
        .replaceAll(RegExp(r'[^a-zA-Z0-9_-]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    if (clean.isEmpty) return fallback;
    // Cap length so generated filenames stay safe on Android filesystems.
    return clean.length > 64 ? clean.substring(0, 64) : clean;
  }

  /// Builds a safe, timestamped output filename without overwriting originals.
  static String buildUniqueOutputFileName({
    required String sourceFileName,
    required String operationTag,
    required ImageFormat outputFormat,
    DateTime? timestamp,
  }) {
    final base = sanitizeBaseName(sourceFileName);
    final safeOp = sanitizeBaseName(
      operationTag,
      fallback: 'processed',
    ).toLowerCase();
    final ext = outputFormat.canonicalExtension.isNotEmpty
        ? outputFormat.canonicalExtension
        : normalizeExtension(extractExtension(sourceFileName));
    final safeExt = ext.isEmpty ? 'jpg' : ext;
    final ts = (timestamp ?? DateTime.now()).microsecondsSinceEpoch;
    return '${base}_${safeOp}_$ts.$safeExt';
  }

  /// Best-effort deletion of a temporary file, ignoring missing files or OS errors.
  static Future<void> safeDeleteFile(String? filePath) async {
    if (filePath == null || filePath.trim().isEmpty) return;
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Never throw during best-effort temp cleanup.
    }
  }

  /// Best-effort cleanup of all entries inside a temporary directory.
  static Future<void> safeClearDirectory(Directory directory) async {
    try {
      if (!await directory.exists()) return;
      await for (final entity in directory.list(followLinks: false)) {
        try {
          await entity.delete(recursive: true);
        } catch (_) {}
      }
    } catch (_) {
      // Ignore cleanup failures gracefully.
    }
  }
}
