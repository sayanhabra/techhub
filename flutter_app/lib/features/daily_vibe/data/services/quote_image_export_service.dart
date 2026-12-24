import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_design_entity.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';

/// Exports rendered quote status image bytes via TechHub+'s existing
/// MediaStore-compatible [ImageExportService] (`gal` + `share_plus`), always
/// deleting temporary export files unconditionally.
class QuoteImageExportService {
  const QuoteImageExportService(this._imageExportService);

  final ImageExportService _imageExportService;

  Future<Uint8List> encodeOutput({
    required Uint8List pngBytes,
    required QuoteExportFormat format,
  }) async {
    if (format == QuoteExportFormat.png) return pngBytes;
    return Isolate.run(() => _convertPngToJpeg(pngBytes, 94));
  }

  Future<ImageSaveResult> saveToGallery({
    required Uint8List bytes,
    required QuoteExportFormat format,
  }) async {
    File? tempFile;
    try {
      tempFile = await _writeTempFile(bytes, format.extension);
      return await _imageExportService.saveCompressedImage(
        filePath: tempFile.path,
        suggestedFileName: 'dailyvibe_status.${format.extension}',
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

  Future<ImageShareResult> shareImage({
    required Uint8List bytes,
    required QuoteExportFormat format,
    String? text,
  }) async {
    File? tempFile;
    try {
      tempFile = await _writeTempFile(bytes, format.extension);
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

  Future<File> _writeTempFile(Uint8List bytes, String ext) async {
    final root = await getTemporaryDirectory();
    final dir = Directory(
      '${root.path}${Platform.pathSeparator}daily_vibe_export_temp',
    );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final file = File(
      '${dir.path}${Platform.pathSeparator}dv_${DateTime.now().microsecondsSinceEpoch}.$ext',
    );
    return file.writeAsBytes(bytes, flush: true);
  }

  Future<void> _safeDelete(File? file) async {
    if (file == null) return;
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Best-effort cleanup.
    }
  }
}

Uint8List _convertPngToJpeg(Uint8List pngBytes, int quality) {
  final decoded = img.decodePng(pngBytes);
  if (decoded == null) {
    throw StateError('Unable to decode captured canvas PNG bytes.');
  }
  final rgb = img.Image(width: decoded.width, height: decoded.height);
  img.fill(rgb, color: img.ColorRgb8(15, 23, 42));
  img.compositeImage(rgb, decoded);
  return Uint8List.fromList(img.encodeJpg(rgb, quality: quality));
}
