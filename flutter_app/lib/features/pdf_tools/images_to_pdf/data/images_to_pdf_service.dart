import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:techhub_app/features/pdf_tools/core/enums/pdf_operation_type.dart';
import 'package:techhub_app/features/pdf_tools/core/enums/pdf_processing_status.dart';
import 'package:techhub_app/features/pdf_tools/core/exceptions/pdf_processing_exception.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_document_model.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_operation_model.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_processing_progress.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_processing_result.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_file_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_processing_service.dart';
import 'package:techhub_app/features/pdf_tools/domain/repositories/pdf_repository.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/domain/models/image_to_pdf_config.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/domain/models/selected_image_model.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_file_utils.dart';

typedef PickedImageInput = ({String path, String name});

/// Result of inspecting newly selected device images before queueing.
class ImageSelectionBatchReport {
  const ImageSelectionBatchReport({
    required this.accepted,
    required this.skippedFileNames,
    required this.duplicateCount,
  });

  final List<SelectedImageModel> accepted;
  final List<String> skippedFileNames;
  final int duplicateCount;
}

/// Generates multi-page PDF documents from ordered images using the `pdf` library
/// and Phase 10.1's `PdfRepository` / `PdfProcessingService` lifecycle.
class ImagesToPdfService {
  const ImagesToPdfService({
    required this._pdfRepository,
    required this._pdfFileService,
  });

  static const int maxSingleImageBytes = 25 * 1024 * 1024;
  static const Set<String> supportedExtensions = {'jpg', 'jpeg', 'png', 'webp'};

  final PdfRepository _pdfRepository;
  final PdfFileService _pdfFileService;

  /// Validates format headers, size limits, duplicates, and decodes image dimensions
  /// in a background Isolate without retaining full bitmaps in memory.
  Future<ImageSelectionBatchReport> inspectPickedImages(
    List<PickedImageInput> inputs, {
    Set<String> existingPaths = const {},
  }) async {
    final seenPaths = Set<String>.from(existingPaths);
    final accepted = <SelectedImageModel>[];
    final skipped = <String>[];
    var duplicates = 0;

    for (var i = 0; i < inputs.length; i++) {
      final item = inputs[i];
      final cleanPath = item.path.trim();
      final cleanName = item.name.trim().isEmpty
          ? PdfFileUtils.extractFileName(cleanPath)
          : item.name.trim();

      if (cleanPath.isEmpty || seenPaths.contains(cleanPath)) {
        if (cleanPath.isNotEmpty) duplicates++;
        continue;
      }

      final ext = PdfFileUtils.extractExtension(cleanName);
      if (!supportedExtensions.contains(ext)) {
        skipped.add(cleanName);
        continue;
      }

      final file = File(cleanPath);
      if (!await file.exists()) {
        skipped.add(cleanName);
        continue;
      }

      final length = await file.length();
      if (length <= 0 || length > maxSingleImageBytes) {
        skipped.add(cleanName);
        continue;
      }

      try {
        final bytes = await file.readAsBytes();
        final formatLabel = _detectFormatFromMagic(bytes);
        if (formatLabel == null) {
          skipped.add(cleanName);
          continue;
        }

        final meta = await _runInspectImageDimensionsInIsolate(bytes);
        if (meta == null || meta.width <= 0 || meta.height <= 0) {
          skipped.add(cleanName);
          continue;
        }

        seenPaths.add(cleanPath);
        accepted.add(
          SelectedImageModel(
            id: 'img_${DateTime.now().microsecondsSinceEpoch}_$i',
            filePath: cleanPath,
            fileName: cleanName,
            fileSizeBytes: length,
            width: meta.width,
            height: meta.height,
            formatLabel: formatLabel,
          ),
        );
      } catch (_) {
        skipped.add(cleanName);
      }
    }

    return ImageSelectionBatchReport(
      accepted: List<SelectedImageModel>.unmodifiable(accepted),
      skippedFileNames: List<String>.unmodifiable(skipped),
      duplicateCount: duplicates,
    );
  }

  /// Generates a default timestamped filename: `TechHub_Images_to_PDF_YYYYMMDD_HHMMSS.pdf`.
  static String buildDefaultFileName([DateTime? now]) {
    final local = (now ?? DateTime.now()).toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    final ss = local.second.toString().padLeft(2, '0');
    return 'TechHub_Images_to_PDF_$y$m${d}_$hh$mm$ss.pdf';
  }

  /// Resolves a collision-safe output file path inside the app output directory.
  Future<({String path, String fileName})> resolveNonOverwritingOutputPath(
    String requestedName,
  ) async {
    final outputDir = await _pdfFileService.getOutputDirectory();
    final trimmed = requestedName.trim();
    final rawBase = trimmed.isEmpty
        ? PdfFileUtils.sanitizeBaseName(buildDefaultFileName())
        : PdfFileUtils.sanitizeBaseName(trimmed);
    var candidateName = '$rawBase.pdf';
    var candidateFile = File(
      '${outputDir.path}${Platform.pathSeparator}$candidateName',
    );
    var suffix = 1;
    while (await candidateFile.exists()) {
      candidateName = '${rawBase}_$suffix.pdf';
      candidateFile = File(
        '${outputDir.path}${Platform.pathSeparator}$candidateName',
      );
      suffix++;
    }
    return (path: candidateFile.path, fileName: candidateName);
  }

  /// Safely renames an existing output PDF inside the app output directory without
  /// overwriting any existing file.
  Future<({String path, String fileName})> renameOutputPdf({
    required String currentPath,
    required String desiredName,
  }) async {
    final currentFile = File(currentPath);
    if (!await currentFile.exists()) {
      throw PdfProcessingException.fileNotFound(
        'Output PDF no longer exists: $currentPath',
      );
    }
    final target = await resolveNonOverwritingOutputPath(desiredName);
    try {
      await currentFile.rename(target.path);
      return target;
    } catch (_) {
      // Fallback copy + delete if across mount boundaries.
      await currentFile.copy(target.path);
      await currentFile.delete();
      return target;
    }
  }

  /// Starts a tracked Phase 10.1 [PdfOperationTask] converting [images] into one PDF.
  PdfOperationTask startPdfGeneration({
    required List<SelectedImageModel> images,
    required ImageToPdfConfig config,
  }) {
    final opId = 'img2pdf_${DateTime.now().microsecondsSinceEpoch}';
    final operation = PdfOperationModel(
      operationId: opId,
      type: PdfOperationType.imagesToPdf,
      inputPaths: images.map((e) => e.filePath).toList(growable: false),
      outputFileNameHint: config.outputFileName,
      createdAt: DateTime.now().toUtc(),
    );

    return _pdfRepository.startOperation(
      operation: operation,
      validatePdfInputs: false,
      executor: (token, reportProgress) async {
        if (images.isEmpty) {
          throw PdfProcessingException.fileNotFound('No images selected');
        }

        final doc = pw.Document(
          title: config.outputFileName.trim().isNotEmpty
              ? config.outputFileName.trim()
              : 'TechHub+ Images to PDF',
          creator: 'TechHub+',
          producer: 'TechHub+ PDF Engine',
        );

        final total = images.length;
        final marginPt = config.effectiveMarginPt;
        final qualitySpec = _qualitySpec(config.quality);
        final boxFit = switch (config.fitMode) {
          PdfImageFitOption.fitInside => pw.BoxFit.contain,
          PdfImageFitOption.fillPage => pw.BoxFit.cover,
          PdfImageFitOption.originalAspect => pw.BoxFit.scaleDown,
        };

        for (var i = 0; i < total; i++) {
          token.throwIfCancelled();
          final item = images[i];
          final file = File(item.filePath);
          if (!await file.exists()) {
            throw PdfProcessingException.fileNotFound(
              'Missing image: ${item.fileName}',
            );
          }

          final sourceBytes = await file.readAsBytes();
          final prepared = await _runPrepareImageInIsolate(
            sourceBytes: sourceBytes,
            maxEdgePx: qualitySpec.maxEdgePx,
            jpegQuality: qualitySpec.jpegQuality,
          );
          if (prepared == null) {
            throw PdfProcessingException.processingFailed(
              'Failed to decode image ${item.fileName}',
            );
          }

          token.throwIfCancelled();

          final pageFormat = _resolvePageFormat(
            config: config,
            imageWidthPx: prepared.width,
            imageHeightPx: prepared.height,
            marginPt: marginPt,
          );

          final memoryImage = pw.MemoryImage(prepared.bytes);
          doc.addPage(
            pw.Page(
              pageFormat: pageFormat,
              build: (_) => pw.SizedBox.expand(
                child: pw.ClipRect(
                  child: pw.Image(
                    memoryImage,
                    fit: boxFit,
                    alignment: pw.Alignment.center,
                  ),
                ),
              ),
            ),
          );

          reportProgress(
            PdfProcessingProgress(
              operationId: opId,
              progress: 0.1 + (0.8 * ((i + 1) / total)),
              totalSteps: total,
              completedSteps: i + 1,
              status: PdfProcessingStatus.processing,
              statusMessage: 'Preparing page ${i + 1} of $total...',
            ),
          );
        }

        token.throwIfCancelled();
        reportProgress(
          PdfProcessingProgress(
            operationId: opId,
            progress: 0.94,
            totalSteps: total,
            completedSteps: total,
            status: PdfProcessingStatus.processing,
            statusMessage: 'Writing PDF file...',
          ),
        );

        final pdfBytes = await doc.save();
        token.throwIfCancelled();

        final output = await resolveNonOverwritingOutputPath(
          config.outputFileName,
        );
        final outFile = File(output.path);
        await outFile.writeAsBytes(pdfBytes, flush: true);
        final writtenSize = await outFile.length();
        final nowUtc = DateTime.now().toUtc();

        return PdfProcessingResult.success(
          outputFilePath: output.path,
          outputFileName: output.fileName,
          outputFileSizeBytes: writtenSize,
          outputFilePaths: [output.path],
          document: PdfDocumentModel(
            filePath: output.path,
            fileName: output.fileName,
            fileSizeBytes: writtenSize,
            pageCount: total,
            createdAt: nowUtc,
            modifiedAt: nowUtc,
          ),
        );
      },
    );
  }

  static ({int maxEdgePx, int jpegQuality}) _qualitySpec(
    PdfImageQualityOption quality,
  ) {
    return switch (quality) {
      PdfImageQualityOption.low => (maxEdgePx: 1280, jpegQuality: 60),
      PdfImageQualityOption.medium => (maxEdgePx: 1920, jpegQuality: 80),
      PdfImageQualityOption.high => (maxEdgePx: 3000, jpegQuality: 92),
    };
  }

  static PdfPageFormat _resolvePageFormat({
    required ImageToPdfConfig config,
    required int imageWidthPx,
    required int imageHeightPx,
    required double marginPt,
  }) {
    if (config.pageSize == PdfPageSizeOption.original) {
      final rawW = (imageWidthPx * 72.0 / 96.0).clamp(144.0, 14000.0);
      final rawH = (imageHeightPx * 72.0 / 96.0).clamp(144.0, 14000.0);
      return PdfPageFormat(
        rawW + (marginPt * 2),
        rawH + (marginPt * 2),
        marginAll: marginPt,
      );
    }

    final base = switch (config.pageSize) {
      PdfPageSizeOption.a3 => PdfPageFormat.a3,
      PdfPageSizeOption.letter => PdfPageFormat.letter,
      PdfPageSizeOption.legal => PdfPageFormat.legal,
      PdfPageSizeOption.a4 || PdfPageSizeOption.original => PdfPageFormat.a4,
    };

    final useLandscape = switch (config.orientation) {
      PdfPageOrientationOption.landscape => true,
      PdfPageOrientationOption.portrait => false,
      PdfPageOrientationOption.auto => imageWidthPx > imageHeightPx,
    };

    final width = useLandscape ? base.height : base.width;
    final height = useLandscape ? base.width : base.height;
    return PdfPageFormat(width, height, marginAll: marginPt);
  }

  static String? _detectFormatFromMagic(Uint8List bytes) {
    if (bytes.length < 12) return null;
    if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) return 'JPG';
    if (bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'PNG';
    }
    if (bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'WEBP';
    }
    return null;
  }
}

class _PreparedPdfImage {
  const _PreparedPdfImage({
    required this.bytes,
    required this.width,
    required this.height,
  });

  final Uint8List bytes;
  final int width;
  final int height;
}

Future<({int width, int height})?> _runInspectImageDimensionsInIsolate(
  Uint8List bytes,
) {
  return Isolate.run(() {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;
    final oriented = img.bakeOrientation(decoded);
    return (width: oriented.width, height: oriented.height);
  });
}

Future<_PreparedPdfImage?> _runPrepareImageInIsolate({
  required Uint8List sourceBytes,
  required int maxEdgePx,
  required int jpegQuality,
}) {
  return Isolate.run(
    () => _prepareImageForPdfInIsolate(
      sourceBytes: sourceBytes,
      maxEdgePx: maxEdgePx,
      jpegQuality: jpegQuality,
    ),
  );
}

_PreparedPdfImage? _prepareImageForPdfInIsolate({
  required Uint8List sourceBytes,
  required int maxEdgePx,
  required int jpegQuality,
}) {
  final raw = img.decodeImage(sourceBytes);
  if (raw == null) return null;
  var processed = img.bakeOrientation(raw);

  final longestEdge = processed.width > processed.height
      ? processed.width
      : processed.height;
  if (longestEdge > maxEdgePx) {
    if (processed.width >= processed.height) {
      processed = img.copyResize(processed, width: maxEdgePx);
    } else {
      processed = img.copyResize(processed, height: maxEdgePx);
    }
  }

  // Keep PNG for alpha transparency so transparent pixels are never silently corrupted;
  // encode opaque photos (including WebP) as memory-efficient JPEG for `pdf` embedding.
  final Uint8List encoded;
  if (processed.hasAlpha) {
    encoded = Uint8List.fromList(img.encodePng(processed, level: 6));
  } else {
    encoded = Uint8List.fromList(
      img.encodeJpg(processed, quality: jpegQuality),
    );
  }

  return _PreparedPdfImage(
    bytes: encoded,
    width: processed.width,
    height: processed.height,
  );
}
