import 'dart:io';

import 'package:techhub_app/features/pdf_tools/core/exceptions/pdf_processing_exception.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_file_utils.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_size_utils.dart';

/// Result returned by [PdfValidationService.validateFile].
class PdfValidationReport {
  const PdfValidationReport({
    required this.filePath,
    required this.fileName,
    required this.fileSizeBytes,
    required this.probe,
  });

  final String filePath;
  final String fileName;
  final int fileSizeBytes;
  final PdfBinaryProbe probe;
}

/// Validates PDF existence, permissions, size bounds, and `%PDF-` / `%%EOF` structure.
abstract interface class PdfValidationService {
  Future<PdfValidationReport> validateFile(String filePath);

  Future<List<PdfValidationReport>> validateFiles(List<String> filePaths);
}

class DefaultPdfValidationService implements PdfValidationService {
  const DefaultPdfValidationService({
    this.maxFileSizeBytes = PdfSizeUtils.defaultMaxInputBytes,
  });

  final int maxFileSizeBytes;

  @override
  Future<PdfValidationReport> validateFile(String filePath) async {
    final cleanPath = filePath.trim();
    if (cleanPath.isEmpty) {
      throw PdfProcessingException.fileNotFound('Empty file path');
    }

    final file = File(cleanPath);
    if (!await file.exists()) {
      throw PdfProcessingException.fileNotFound('Missing path: $cleanPath');
    }

    final ext = PdfFileUtils.extractExtension(cleanPath);
    if (ext != 'pdf') {
      throw PdfProcessingException.unsupportedFormat(
        'Unexpected extension: .$ext',
      );
    }

    final int length;
    try {
      length = await file.length();
    } catch (error, stackTrace) {
      throw PdfProcessingException.fromError(error, stackTrace: stackTrace);
    }

    if (length <= 0) {
      throw PdfProcessingException.corruptedPdf('PDF file is empty (0 bytes)');
    }
    if (length > maxFileSizeBytes) {
      throw PdfProcessingException.unsupportedFormat(
        'File size $length exceeds limit $maxFileSizeBytes',
      );
    }

    final PdfBinaryProbe probe;
    try {
      probe = await PdfFileUtils.probeFile(file);
    } catch (error, stackTrace) {
      throw PdfProcessingException.fromError(error, stackTrace: stackTrace);
    }

    if (!probe.hasValidHeader) {
      throw PdfProcessingException.invalidPdf('Missing %PDF- signature');
    }

    if (!probe.hasEofMarker && length < 2048) {
      throw PdfProcessingException.corruptedPdf(
        'Truncated PDF without %%EOF trailer',
      );
    }

    return PdfValidationReport(
      filePath: cleanPath,
      fileName: PdfFileUtils.extractFileName(cleanPath),
      fileSizeBytes: length,
      probe: probe,
    );
  }

  @override
  Future<List<PdfValidationReport>> validateFiles(
    List<String> filePaths,
  ) async {
    if (filePaths.isEmpty) {
      throw PdfProcessingException.fileNotFound('No input files supplied');
    }
    final reports = <PdfValidationReport>[];
    for (final path in filePaths) {
      reports.add(await validateFile(path));
    }
    return List<PdfValidationReport>.unmodifiable(reports);
  }
}
