import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:pdfrx/pdfrx.dart';

/// Structured error categories for all PDF foundation and tool operations.
enum PdfErrorCode {
  invalidPdf,
  corruptedPdf,
  fileNotFound,
  permissionDenied,
  insufficientStorage,
  unsupportedFormat,
  passwordRequired,
  incorrectPassword,
  processingFailed,
  cancelled,
  libraryError,
}

/// Safe, structured PDF exception separating user-facing messages from internal diagnostics.
@immutable
class PdfProcessingException implements Exception {
  const PdfProcessingException({
    required this.code,
    required this.userMessage,
    this.technicalDetail,
  });

  final PdfErrorCode code;

  /// Safe, non-technical message suitable for UI display.
  final String userMessage;

  /// Diagnostic detail for debug logging only; never expose directly to users.
  final String? technicalDetail;

  factory PdfProcessingException.fileNotFound([String? detail]) =>
      PdfProcessingException(
        code: PdfErrorCode.fileNotFound,
        userMessage: 'The selected PDF file could not be found.',
        technicalDetail: detail,
      );

  factory PdfProcessingException.invalidPdf([String? detail]) =>
      PdfProcessingException(
        code: PdfErrorCode.invalidPdf,
        userMessage: 'The selected file is not a valid PDF document.',
        technicalDetail: detail,
      );

  factory PdfProcessingException.corruptedPdf([String? detail]) =>
      PdfProcessingException(
        code: PdfErrorCode.corruptedPdf,
        userMessage:
            'This PDF appears damaged or incomplete and could not be read.',
        technicalDetail: detail,
      );

  factory PdfProcessingException.permissionDenied([String? detail]) =>
      PdfProcessingException(
        code: PdfErrorCode.permissionDenied,
        userMessage:
            'Storage permission is required to access or save this file.',
        technicalDetail: detail,
      );

  factory PdfProcessingException.insufficientStorage([String? detail]) =>
      PdfProcessingException(
        code: PdfErrorCode.insufficientStorage,
        userMessage: 'Not enough storage space is available on this device.',
        technicalDetail: detail,
      );

  factory PdfProcessingException.unsupportedFormat([String? detail]) =>
      PdfProcessingException(
        code: PdfErrorCode.unsupportedFormat,
        userMessage: 'This file format or PDF feature is not supported.',
        technicalDetail: detail,
      );

  factory PdfProcessingException.passwordRequired([String? detail]) =>
      PdfProcessingException(
        code: PdfErrorCode.passwordRequired,
        userMessage:
            'This PDF is password-protected. Enter the password to continue.',
        technicalDetail: detail,
      );

  factory PdfProcessingException.incorrectPassword([String? detail]) =>
      PdfProcessingException(
        code: PdfErrorCode.incorrectPassword,
        userMessage: 'The password entered for this PDF is incorrect.',
        technicalDetail: detail,
      );

  factory PdfProcessingException.cancelled([String? detail]) =>
      PdfProcessingException(
        code: PdfErrorCode.cancelled,
        userMessage: 'PDF operation was cancelled.',
        technicalDetail: detail,
      );

  factory PdfProcessingException.processingFailed([String? detail]) =>
      PdfProcessingException(
        code: PdfErrorCode.processingFailed,
        userMessage: 'Unable to complete the PDF operation. Please try again.',
        technicalDetail: detail,
      );

  factory PdfProcessingException.libraryError([String? detail]) =>
      PdfProcessingException(
        code: PdfErrorCode.libraryError,
        userMessage: 'The PDF engine encountered an error reading this file.',
        technicalDetail: detail,
      );

  /// Maps low-level I/O, PDFium, or unexpected errors into safe domain exceptions.
  factory PdfProcessingException.fromError(
    Object error, {
    StackTrace? stackTrace,
    bool hasSuppliedPassword = false,
  }) {
    if (error is PdfProcessingException) return error;

    final PdfProcessingException mapped;
    if (error is PdfPasswordException) {
      mapped = hasSuppliedPassword
          ? PdfProcessingException.incorrectPassword(error.toString())
          : PdfProcessingException.passwordRequired(error.toString());
    } else if (error is PdfException) {
      mapped = PdfProcessingException.libraryError(error.toString());
    } else if (error is FileSystemException) {
      final osCode = error.osError?.errorCode;
      final lower = error.message.toLowerCase();
      if (osCode == 2 || lower.contains('no such file')) {
        mapped = PdfProcessingException.fileNotFound(error.message);
      } else if (osCode == 13 ||
          osCode == 5 ||
          lower.contains('permission') ||
          lower.contains('access is denied')) {
        mapped = PdfProcessingException.permissionDenied(error.message);
      } else if (osCode == 28 ||
          osCode == 112 ||
          lower.contains('space') ||
          lower.contains('disk full')) {
        mapped = PdfProcessingException.insufficientStorage(error.message);
      } else {
        mapped = PdfProcessingException.processingFailed(error.message);
      }
    } else {
      mapped = PdfProcessingException.processingFailed(error.toString());
    }

    if (kDebugMode) {
      debugPrint(
        '[PDF] ${mapped.code.name}: ${mapped.technicalDetail ?? error}'
        '${stackTrace != null ? '\n$stackTrace' : ''}',
      );
    }
    return mapped;
  }

  @override
  String toString() => 'PdfProcessingException(${code.name}): $userMessage';
}
