import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';

/// Outcome of exporting one image file to the device gallery.
@immutable
class ImageGalleryExportOutcome {
  const ImageGalleryExportOutcome({
    required this.isSuccess,
    required this.message,
    this.savedFileName,
    this.errorType,
  });

  final bool isSuccess;
  final String message;
  final String? savedFileName;
  final ImageSaveErrorType? errorType;
}

/// Summary of saving multiple image files to the device gallery.
@immutable
class ImageBatchGalleryExportOutcome {
  const ImageBatchGalleryExportOutcome({
    required this.savedCount,
    required this.failedCount,
    required this.message,
    this.outcomes = const [],
  });

  final int savedCount;
  final int failedCount;
  final String message;
  final List<ImageGalleryExportOutcome> outcomes;

  bool get isFullSuccess => savedCount > 0 && failedCount == 0;
  bool get isPartialSuccess => savedCount > 0 && failedCount > 0;
}

/// Outcome of sharing one or multiple image files.
@immutable
class ImageMultiShareOutcome {
  const ImageMultiShareOutcome({
    required this.isSuccess,
    required this.isCancelled,
    required this.message,
    this.missingCount = 0,
  });

  final bool isSuccess;
  final bool isCancelled;
  final String message;
  final int missingCount;
}

typedef ShareMultiFilesFn =
    Future<ShareResult> Function(List<XFile> files, {String? text});

/// Adapter reusing TechHub+'s existing [ImageExportService] (`gal` + `share_plus`)
/// for gallery saving and single-file sharing, plus validated multi-file sharing.
class ImageExportAdapterService {
  ImageExportAdapterService({
    required ImageExportService existingExportService,
    ShareMultiFilesFn? shareMultiFiles,
  }) : _existingExportService = existingExportService,
       _shareMultiFiles = shareMultiFiles ?? _defaultShareMultiFiles;

  final ImageExportService _existingExportService;
  final ShareMultiFilesFn _shareMultiFiles;

  static Future<ShareResult> _defaultShareMultiFiles(
    List<XFile> files, {
    String? text,
  }) {
    return SharePlus.instance.share(ShareParams(files: files, text: text));
  }

  Future<ImageGalleryExportOutcome> saveToGallery({
    required String filePath,
    required String suggestedFileName,
  }) async {
    final file = File(filePath);
    if (!await file.exists() || await file.length() <= 0) {
      return const ImageGalleryExportOutcome(
        isSuccess: false,
        errorType: ImageSaveErrorType.missingFile,
        message: 'Output image file could not be found.',
      );
    }

    final result = await _existingExportService.saveCompressedImage(
      filePath: filePath,
      suggestedFileName: suggestedFileName,
    );

    return switch (result) {
      ImageSaveSuccess(:final savedFileName) => ImageGalleryExportOutcome(
        isSuccess: true,
        savedFileName: savedFileName,
        message: 'Saved to gallery as $savedFileName.',
      ),
      ImageSaveFailure(:final type) => ImageGalleryExportOutcome(
        isSuccess: false,
        errorType: type,
        message: _mapSaveError(type),
      ),
    };
  }

  Future<ImageBatchGalleryExportOutcome> saveMultipleToGallery(
    List<({String filePath, String suggestedFileName})> items,
  ) async {
    if (items.isEmpty) {
      return const ImageBatchGalleryExportOutcome(
        savedCount: 0,
        failedCount: 0,
        message: 'No images available to save.',
      );
    }

    final outcomes = <ImageGalleryExportOutcome>[];
    var saved = 0;
    var failed = 0;

    for (final item in items) {
      final outcome = await saveToGallery(
        filePath: item.filePath,
        suggestedFileName: item.suggestedFileName,
      );
      outcomes.add(outcome);
      if (outcome.isSuccess) {
        saved++;
      } else {
        failed++;
      }
    }

    final message = failed == 0
        ? 'Saved $saved image${saved == 1 ? '' : 's'} to gallery.'
        : 'Saved $saved image${saved == 1 ? '' : 's'}; $failed failed.';

    return ImageBatchGalleryExportOutcome(
      savedCount: saved,
      failedCount: failed,
      message: message,
      outcomes: List<ImageGalleryExportOutcome>.unmodifiable(outcomes),
    );
  }

  Future<ImageMultiShareOutcome> shareSingleImage({
    required String filePath,
    String? text,
  }) async {
    final file = File(filePath);
    if (!await file.exists() || await file.length() <= 0) {
      return const ImageMultiShareOutcome(
        isSuccess: false,
        isCancelled: false,
        missingCount: 1,
        message: 'Output image file could not be found for sharing.',
      );
    }

    final result = await _existingExportService.shareCompressedImage(
      filePath: filePath,
      text: text,
    );

    return switch (result) {
      ImageShareSuccess() => const ImageMultiShareOutcome(
        isSuccess: true,
        isCancelled: false,
        message: 'Image shared.',
      ),
      ImageShareCancelled() => const ImageMultiShareOutcome(
        isSuccess: false,
        isCancelled: true,
        message: 'Share cancelled.',
      ),
      ImageShareFailure(:final detail) => ImageMultiShareOutcome(
        isSuccess: false,
        isCancelled: false,
        message: detail ?? 'Unable to share image.',
      ),
    };
  }

  Future<ImageMultiShareOutcome> shareMultipleImages({
    required List<String> filePaths,
    String? text,
  }) async {
    if (filePaths.isEmpty) {
      return const ImageMultiShareOutcome(
        isSuccess: false,
        isCancelled: false,
        message: 'No images available to share.',
      );
    }

    if (filePaths.length == 1) {
      return shareSingleImage(filePath: filePaths.first, text: text);
    }

    final validFiles = <XFile>[];
    var missing = 0;
    for (final path in filePaths) {
      final file = File(path);
      if (await file.exists() && await file.length() > 0) {
        validFiles.add(XFile(path));
      } else {
        missing++;
      }
    }

    if (validFiles.isEmpty) {
      return ImageMultiShareOutcome(
        isSuccess: false,
        isCancelled: false,
        missingCount: missing,
        message: 'None of the output image files could be found.',
      );
    }

    try {
      final result = await _shareMultiFiles(validFiles, text: text);
      return switch (result.status) {
        ShareResultStatus.success => ImageMultiShareOutcome(
          isSuccess: true,
          isCancelled: false,
          missingCount: missing,
          message: missing == 0
              ? 'Shared ${validFiles.length} images.'
              : 'Shared ${validFiles.length} images ($missing missing).',
        ),
        ShareResultStatus.dismissed => ImageMultiShareOutcome(
          isSuccess: false,
          isCancelled: true,
          missingCount: missing,
          message: 'Share cancelled.',
        ),
        ShareResultStatus.unavailable => ImageMultiShareOutcome(
          isSuccess: false,
          isCancelled: false,
          missingCount: missing,
          message: 'Sharing is unavailable on this device.',
        ),
      };
    } catch (_) {
      return ImageMultiShareOutcome(
        isSuccess: false,
        isCancelled: false,
        missingCount: missing,
        message: 'Unable to share the selected images.',
      );
    }
  }

  String _mapSaveError(ImageSaveErrorType type) {
    return switch (type) {
      ImageSaveErrorType.missingFile => 'Output image file could not be found.',
      ImageSaveErrorType.permissionDenied =>
        'Gallery permission was denied. Enable photo permissions to save images.',
      ImageSaveErrorType.notEnoughSpace =>
        'Not enough storage space to save this image.',
      ImageSaveErrorType.unsupportedFormat =>
        'This image format cannot be saved to the device gallery.',
      ImageSaveErrorType.saveFailed => 'Unable to save image to gallery.',
    };
  }
}
