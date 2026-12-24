import 'dart:io';

import 'package:flutter/foundation.dart';

/// Structured error categories shared across all Phase 11 image tools.
enum ImageErrorCode {
  fileNotFound,
  emptyFile,
  corruptedImage,
  invalidSignature,
  unsupportedFormat,
  unsupportedDecode,
  unsupportedEncode,
  unsupportedAnimatedImage,
  fileTooLarge,
  dimensionsTooLarge,
  invalidDimensions,
  invalidQuality,
  duplicateSelection,
  permissionDenied,
  insufficientStorage,
  cancelled,
  processingFailed,
}

/// Safe, structured image exception separating user-facing messages from debug details.
@immutable
class ImageProcessingException implements Exception {
  const ImageProcessingException({
    required this.code,
    required this.userMessage,
    this.technicalDetail,
  });

  final ImageErrorCode code;

  /// Safe message suitable for direct UI display.
  final String userMessage;

  /// Internal diagnostic detail for debug logging only.
  final String? technicalDetail;

  factory ImageProcessingException.fileNotFound([String? detail]) =>
      ImageProcessingException(
        code: ImageErrorCode.fileNotFound,
        userMessage: 'The selected image file could not be found.',
        technicalDetail: detail,
      );

  factory ImageProcessingException.emptyFile([String? detail]) =>
      ImageProcessingException(
        code: ImageErrorCode.emptyFile,
        userMessage: 'The selected image file is empty.',
        technicalDetail: detail,
      );

  factory ImageProcessingException.corruptedImage([String? detail]) =>
      ImageProcessingException(
        code: ImageErrorCode.corruptedImage,
        userMessage: 'This image appears damaged or cannot be decoded.',
        technicalDetail: detail,
      );

  factory ImageProcessingException.invalidSignature([String? detail]) =>
      ImageProcessingException(
        code: ImageErrorCode.invalidSignature,
        userMessage:
            'The file content does not match a recognized image format.',
        technicalDetail: detail,
      );

  factory ImageProcessingException.unsupportedFormat(
    String userMessage, {
    String? technicalDetail,
  }) => ImageProcessingException(
    code: ImageErrorCode.unsupportedFormat,
    userMessage: userMessage,
    technicalDetail: technicalDetail,
  );

  factory ImageProcessingException.unsupportedAnimatedImage([String? detail]) =>
      ImageProcessingException(
        code: ImageErrorCode.unsupportedAnimatedImage,
        userMessage:
            'Animated images are not supported by this operation because animation frames would be lost.',
        technicalDetail: detail,
      );

  factory ImageProcessingException.fileTooLarge(
    String limitLabel, {
    String? technicalDetail,
  }) => ImageProcessingException(
    code: ImageErrorCode.fileTooLarge,
    userMessage: 'This image exceeds the maximum allowed size of $limitLabel.',
    technicalDetail: technicalDetail,
  );

  factory ImageProcessingException.dimensionsTooLarge(
    String limitLabel, {
    String? technicalDetail,
  }) => ImageProcessingException(
    code: ImageErrorCode.dimensionsTooLarge,
    userMessage: 'Image dimensions exceed the safe limit of $limitLabel.',
    technicalDetail: technicalDetail,
  );

  factory ImageProcessingException.invalidDimensions([String? detail]) =>
      ImageProcessingException(
        code: ImageErrorCode.invalidDimensions,
        userMessage: 'Please enter valid positive image dimensions.',
        technicalDetail: detail,
      );

  factory ImageProcessingException.invalidQuality([String? detail]) =>
      ImageProcessingException(
        code: ImageErrorCode.invalidQuality,
        userMessage: 'Quality must be between 1 and 100.',
        technicalDetail: detail,
      );

  factory ImageProcessingException.duplicateSelection([String? detail]) =>
      ImageProcessingException(
        code: ImageErrorCode.duplicateSelection,
        userMessage: 'This image is already selected.',
        technicalDetail: detail,
      );

  factory ImageProcessingException.permissionDenied([String? detail]) =>
      ImageProcessingException(
        code: ImageErrorCode.permissionDenied,
        userMessage: 'Permission is required to access or save this image.',
        technicalDetail: detail,
      );

  factory ImageProcessingException.insufficientStorage([String? detail]) =>
      ImageProcessingException(
        code: ImageErrorCode.insufficientStorage,
        userMessage: 'Not enough storage space is available on this device.',
        technicalDetail: detail,
      );

  factory ImageProcessingException.cancelled([String? detail]) =>
      ImageProcessingException(
        code: ImageErrorCode.cancelled,
        userMessage: 'Image processing was cancelled.',
        technicalDetail: detail,
      );

  factory ImageProcessingException.processingFailed([String? detail]) =>
      ImageProcessingException(
        code: ImageErrorCode.processingFailed,
        userMessage:
            'Unable to complete the image operation. Please try again.',
        technicalDetail: detail,
      );

  /// Maps low-level I/O or runtime errors into safe domain exceptions.
  factory ImageProcessingException.fromError(
    Object error, {
    StackTrace? stackTrace,
  }) {
    if (error is ImageProcessingException) return error;

    final ImageProcessingException mapped;
    if (error is FileSystemException) {
      final osCode = error.osError?.errorCode;
      final lower = error.message.toLowerCase();
      if (osCode == 2 || lower.contains('no such file')) {
        mapped = ImageProcessingException.fileNotFound(error.message);
      } else if (osCode == 13 ||
          osCode == 5 ||
          lower.contains('permission') ||
          lower.contains('access is denied')) {
        mapped = ImageProcessingException.permissionDenied(error.message);
      } else if (osCode == 28 ||
          osCode == 112 ||
          lower.contains('space') ||
          lower.contains('disk full')) {
        mapped = ImageProcessingException.insufficientStorage(error.message);
      } else {
        mapped = ImageProcessingException.processingFailed(error.message);
      }
    } else {
      mapped = ImageProcessingException.processingFailed(error.toString());
    }

    if (kDebugMode) {
      debugPrint(
        '[ImageTools] ${mapped.code.name}: ${mapped.technicalDetail ?? error}'
        '${stackTrace != null ? '\n$stackTrace' : ''}',
      );
    }
    return mapped;
  }

  @override
  String toString() => 'ImageProcessingException(${code.name}): $userMessage';
}
