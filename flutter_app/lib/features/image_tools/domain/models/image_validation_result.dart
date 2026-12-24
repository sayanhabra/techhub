import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_error_code.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';

/// Structured outcome of validating a candidate image file or target config.
@immutable
class ImageValidationResult {
  const ImageValidationResult._({
    required this.isValid,
    required this.filePath,
    this.detectedFormat = ImageFormat.unknown,
    this.fileSizeBytes = 0,
    this.isAnimated = false,
    this.frameCount,
    this.errorCode,
    this.userMessage,
    this.warnings = const [],
  });

  factory ImageValidationResult.valid({
    required String filePath,
    required ImageFormat detectedFormat,
    required int fileSizeBytes,
    bool isAnimated = false,
    int? frameCount,
    List<String> warnings = const [],
  }) => ImageValidationResult._(
    isValid: true,
    filePath: filePath,
    detectedFormat: detectedFormat,
    fileSizeBytes: fileSizeBytes,
    isAnimated: isAnimated,
    frameCount: frameCount,
    warnings: List.unmodifiable(warnings),
  );

  factory ImageValidationResult.invalid({
    required String filePath,
    required ImageErrorCode errorCode,
    required String userMessage,
    ImageFormat detectedFormat = ImageFormat.unknown,
    int fileSizeBytes = 0,
    bool isAnimated = false,
    int? frameCount,
  }) => ImageValidationResult._(
    isValid: false,
    filePath: filePath,
    detectedFormat: detectedFormat,
    fileSizeBytes: fileSizeBytes,
    isAnimated: isAnimated,
    frameCount: frameCount,
    errorCode: errorCode,
    userMessage: userMessage,
  );

  final bool isValid;
  final String filePath;
  final ImageFormat detectedFormat;
  final int fileSizeBytes;
  final bool isAnimated;
  final int? frameCount;
  final ImageErrorCode? errorCode;
  final String? userMessage;
  final List<String> warnings;

  ImageProcessingException toException() => ImageProcessingException(
    code: errorCode ?? ImageErrorCode.processingFailed,
    userMessage: userMessage ?? 'Image validation failed.',
  );
}
