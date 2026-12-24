import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';

/// Reuses TechHub+'s existing [ImageExportService] (`gal` + `share_plus`) to
/// save and share generated QR/barcode PNG and JPEG images with safe temp cleanup.
class QrExportService {
  QrExportService({
    required ImageExportService imageExportService,
    Future<Directory> Function()? tempDirectoryProvider,
  }) : _imageExportService = imageExportService,
       _tempDirectoryProvider = tempDirectoryProvider ?? getTemporaryDirectory;

  final ImageExportService _imageExportService;
  final Future<Directory> Function() _tempDirectoryProvider;

  Future<ImageSaveResult> savePngToGallery({
    required Uint8List pngBytes,
    required String suggestedFileName,
  }) {
    return saveImageToGallery(
      bytes: pngBytes,
      suggestedFileName: suggestedFileName,
      extension: 'png',
    );
  }

  Future<ImageSaveResult> saveImageToGallery({
    required Uint8List bytes,
    required String suggestedFileName,
    required String extension,
  }) async {
    File? tempFile;
    try {
      final normExt = _normalizeExtension(extension);
      tempFile = await _writeTempFile(bytes, suggestedFileName, normExt);
      return await _imageExportService.saveCompressedImage(
        filePath: tempFile.path,
        suggestedFileName: _ensureExtension(suggestedFileName, normExt),
      );
    } catch (error) {
      return ImageSaveFailure(
        type: ImageSaveErrorType.saveFailed,
        detail: error.toString(),
      );
    } finally {
      await _safeDelete(tempFile);
    }
  }

  Future<ImageShareResult> sharePng({
    required Uint8List pngBytes,
    required String suggestedFileName,
    String? text,
  }) {
    return shareImage(
      bytes: pngBytes,
      suggestedFileName: suggestedFileName,
      extension: 'png',
      text: text,
    );
  }

  Future<ImageShareResult> shareImage({
    required Uint8List bytes,
    required String suggestedFileName,
    required String extension,
    String? text,
  }) async {
    File? tempFile;
    try {
      final normExt = _normalizeExtension(extension);
      tempFile = await _writeTempFile(bytes, suggestedFileName, normExt);
      return await _imageExportService.shareCompressedImage(
        filePath: tempFile.path,
        text: text,
      );
    } catch (error) {
      return ImageShareFailure(detail: error.toString());
    } finally {
      await _safeDelete(tempFile);
    }
  }

  Future<File> _writeTempFile(
    Uint8List bytes,
    String fileName,
    String extension,
  ) async {
    final root = await _tempDirectoryProvider();
    final safeDir = Directory(
      '${root.path}${Platform.pathSeparator}techhub_qr_temp',
    );
    if (!await safeDir.exists()) {
      await safeDir.create(recursive: true);
    }
    final sanitized = fileName
        .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final base = sanitized.isEmpty ? 'techhub_qr' : sanitized;
    final file = File(
      '${safeDir.path}${Platform.pathSeparator}${base}_${DateTime.now().microsecondsSinceEpoch}.$extension',
    );
    return file.writeAsBytes(bytes, flush: true);
  }

  String _normalizeExtension(String raw) {
    final lower = raw.trim().toLowerCase().replaceAll('.', '');
    if (lower == 'jpg' || lower == 'jpeg') return 'jpg';
    return 'png';
  }

  String _ensureExtension(String name, String extension) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'techhub_qr.$extension';
    final dotIdx = trimmed.lastIndexOf('.');
    final base = dotIdx > 0 ? trimmed.substring(0, dotIdx) : trimmed;
    return '$base.$extension';
  }

  Future<void> _safeDelete(File? file) async {
    if (file == null) return;
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Best-effort cleanup of temp export copy.
    }
  }
}
