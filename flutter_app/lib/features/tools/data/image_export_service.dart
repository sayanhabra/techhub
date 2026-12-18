import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

enum ImageSaveErrorType {
  missingFile,
  permissionDenied,
  notEnoughSpace,
  unsupportedFormat,
  saveFailed,
}

@immutable
sealed class ImageSaveResult {
  const ImageSaveResult();
}

@immutable
final class ImageSaveSuccess extends ImageSaveResult {
  const ImageSaveSuccess({required this.savedFileName});

  final String savedFileName;
}

@immutable
final class ImageSaveFailure extends ImageSaveResult {
  const ImageSaveFailure({required this.type, this.detail});

  final ImageSaveErrorType type;
  final String? detail;
}

@immutable
sealed class ImageShareResult {
  const ImageShareResult();
}

@immutable
final class ImageShareSuccess extends ImageShareResult {
  const ImageShareSuccess();
}

@immutable
final class ImageShareCancelled extends ImageShareResult {
  const ImageShareCancelled();
}

@immutable
final class ImageShareFailure extends ImageShareResult {
  const ImageShareFailure({this.detail});

  final String? detail;
}

typedef GalleryHasPermissionFn = Future<bool> Function();
typedef GalleryRequestPermissionFn = Future<bool> Function();
typedef GalleryPutImageFn = Future<void> Function(String path);
typedef ShareFilesFn =
    Future<ShareResult> Function(List<XFile> files, {String? text});

/// Abstraction for permanently saving and sharing compressed temporary images.
abstract interface class ImageExportService {
  Future<ImageSaveResult> saveCompressedImage({
    required String filePath,
    required String suggestedFileName,
  });

  Future<ImageShareResult> shareCompressedImage({
    required String filePath,
    String? text,
  });
}

/// Android MediaStore-compatible gallery saver & share service backed by
/// `package:gal` and `package:share_plus`.
class DefaultImageExportService implements ImageExportService {
  DefaultImageExportService({
    GalleryHasPermissionFn? hasPermission,
    GalleryRequestPermissionFn? requestPermission,
    GalleryPutImageFn? putImage,
    ShareFilesFn? shareFiles,
  }) : _hasPermission = hasPermission ?? _defaultHasPermission,
       _requestPermission = requestPermission ?? _defaultRequestPermission,
       _putImage = putImage ?? _defaultPutImage,
       _shareFiles = shareFiles ?? _defaultShareFiles;

  static Future<bool> _defaultHasPermission() =>
      Gal.hasPermission(toAlbum: false);

  static Future<bool> _defaultRequestPermission() =>
      Gal.requestPermission(toAlbum: false);

  static Future<void> _defaultPutImage(String path) =>
      Gal.putImage(path, album: null);

  static Future<ShareResult> _defaultShareFiles(
    List<XFile> files, {
    String? text,
  }) {
    return SharePlus.instance.share(ShareParams(files: files, text: text));
  }

  final GalleryHasPermissionFn _hasPermission;
  final GalleryRequestPermissionFn _requestPermission;
  final GalleryPutImageFn _putImage;
  final ShareFilesFn _shareFiles;

  @override
  Future<ImageSaveResult> saveCompressedImage({
    required String filePath,
    required String suggestedFileName,
  }) async {
    final sourceFile = File(filePath);
    if (!await sourceFile.exists()) {
      return const ImageSaveFailure(type: ImageSaveErrorType.missingFile);
    }
    final length = await sourceFile.length();
    if (length <= 0) {
      return const ImageSaveFailure(type: ImageSaveErrorType.missingFile);
    }

    final ext = _extractExtension(
      filePath.isNotEmpty ? filePath : suggestedFileName,
    );
    if (ext == null) {
      return const ImageSaveFailure(type: ImageSaveErrorType.unsupportedFormat);
    }

    File? exportStageFile;
    try {
      var permitted = await _hasPermission();
      if (!permitted) {
        permitted = await _requestPermission();
      }
      if (!permitted) {
        return const ImageSaveFailure(
          type: ImageSaveErrorType.permissionDenied,
        );
      }

      // Copy into a uniquely named sibling file preserving the exact encoded
      // extension so repeated saves create unique MediaStore entries safely.
      final uniqueFileName = buildUniqueFileName(
        suggestedFileName: suggestedFileName,
        extension: ext,
      );
      exportStageFile = File(
        '${sourceFile.parent.path}${Platform.pathSeparator}$uniqueFileName',
      );
      await sourceFile.copy(exportStageFile.path);

      await _putImage(exportStageFile.path);
      return ImageSaveSuccess(savedFileName: uniqueFileName);
    } on GalException catch (error) {
      final mapped = switch (error.type) {
        GalExceptionType.permissionDenied =>
          ImageSaveErrorType.permissionDenied,
        GalExceptionType.notEnoughSpace => ImageSaveErrorType.notEnoughSpace,
        GalExceptionType.notSupportedFormat =>
          ImageSaveErrorType.unsupportedFormat,
        GalExceptionType.unexpected => ImageSaveErrorType.saveFailed,
      };
      return ImageSaveFailure(type: mapped, detail: error.toString());
    } catch (error) {
      return ImageSaveFailure(
        type: ImageSaveErrorType.saveFailed,
        detail: error.toString(),
      );
    } finally {
      if (exportStageFile != null) {
        try {
          if (await exportStageFile.exists()) {
            await exportStageFile.delete();
          }
        } catch (_) {
          // Best-effort cleanup of temporary export copy.
        }
      }
    }
  }

  @override
  Future<ImageShareResult> shareCompressedImage({
    required String filePath,
    String? text,
  }) async {
    final sourceFile = File(filePath);
    if (!await sourceFile.exists() || await sourceFile.length() <= 0) {
      return const ImageShareFailure(detail: 'Compressed file not found.');
    }

    try {
      final result = await _shareFiles([XFile(filePath)], text: text);
      return switch (result.status) {
        ShareResultStatus.success => const ImageShareSuccess(),
        ShareResultStatus.dismissed => const ImageShareCancelled(),
        ShareResultStatus.unavailable => const ImageShareFailure(
          detail: 'Share unavailable on this device.',
        ),
      };
    } catch (error) {
      return ImageShareFailure(detail: error.toString());
    }
  }

  /// Builds a sanitized, timestamped filename preserving [extension].
  static String buildUniqueFileName({
    required String suggestedFileName,
    required String extension,
    DateTime? timestamp,
  }) {
    final dot = suggestedFileName.lastIndexOf('.');
    final rawBase = dot > 0
        ? suggestedFileName.substring(0, dot)
        : suggestedFileName;
    final cleanBase = rawBase.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final safeBase = cleanBase.isEmpty ? 'techhub_image' : cleanBase;
    final ts = (timestamp ?? DateTime.now()).microsecondsSinceEpoch;
    final cleanExt = extension.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    return '${safeBase}_$ts.$cleanExt';
  }

  static String? _extractExtension(String pathOrName) {
    final dot = pathOrName.lastIndexOf('.');
    if (dot < 0 || dot == pathOrName.length - 1) return null;
    final ext = pathOrName.substring(dot + 1).trim().toLowerCase();
    return ext.isEmpty ? null : ext;
  }
}
