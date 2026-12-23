import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdfrx/pdfrx.dart';
import 'package:techhub_app/features/pdf_tools/core/enums/pdf_operation_type.dart';
import 'package:techhub_app/features/pdf_tools/core/enums/pdf_processing_status.dart';
import 'package:techhub_app/features/pdf_tools/core/exceptions/pdf_processing_exception.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_operation_model.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_processing_progress.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_processing_result.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_file_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_processing_service.dart';
import 'package:techhub_app/features/pdf_tools/domain/repositories/pdf_repository.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/domain/models/converted_image_model.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/domain/models/pdf_to_images_config.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_file_utils.dart';

/// Bundle returned alongside [PdfProcessingResult] for detailed UI display.
class PdfToImagesConversionOutput {
  const PdfToImagesConversionOutput({
    required this.images,
    required this.sessionDirectoryPath,
    required this.totalOutputBytes,
  });

  final List<ConvertedImageModel> images;
  final String sessionDirectoryPath;
  final int totalOutputBytes;
}

typedef PdfRenderDocumentOpener =
    Future<PdfDocument> Function(String filePath, {String? password});

/// Sequential PDF page rendering and PNG/JPEG/WebP encoding service backed by
/// Phase 10.1 (`PdfRepository`, `pdfrx` PDFium) and `package:image`.
class PdfToImagesService {
  PdfToImagesService({
    required this._pdfRepository,
    required this._pdfFileService,
    PdfRenderDocumentOpener? documentOpener,
    Future<void> Function()? initializer,
  }) : _documentOpener = documentOpener ?? _defaultOpen,
       _initializer = initializer ?? pdfrxFlutterInitialize;

  /// Safeguard limiting raw BGRA allocations (~180 MB) on mobile devices without
  /// silently lowering the user's chosen DPI setting.
  static const int maxSinglePagePixels = 45000000;

  final PdfRepository _pdfRepository;
  final PdfFileService _pdfFileService;
  final PdfRenderDocumentOpener _documentOpener;
  final Future<void> Function() _initializer;

  static Future<PdfDocument> _defaultOpen(String filePath, {String? password}) {
    return PdfDocument.openFile(
      filePath,
      passwordProvider: password == null
          ? null
          : createSimplePasswordProvider(password),
      firstAttemptByEmptyPassword: password == null,
      useProgressiveLoading: true,
    );
  }

  /// Opens a progressive PDFium document handle for lazy thumbnail previews.
  Future<PdfDocument> openDocumentForPreview(
    String filePath, {
    String? password,
  }) async {
    await _initializer();
    return _documentOpener(filePath, password: password);
  }

  /// Renders a lightweight thumbnail PNG (`~180 px` wide) for lazy grid display.
  Future<Uint8List?> renderPageThumbnail({
    required PdfDocument document,
    required int pageNumber,
    double targetWidth = 180,
  }) async {
    if (pageNumber < 1 || pageNumber > document.pages.length) return null;
    final page = document.pages[pageNumber - 1];
    final aspect = page.height / (page.width <= 0 ? 1 : page.width);
    final w = targetWidth.round().clamp(48, 320);
    final h = (targetWidth * aspect).round().clamp(48, 640);

    final rendered = await page.render(
      width: w,
      height: h,
      fullWidth: w.toDouble(),
      fullHeight: h.toDouble(),
      backgroundColor: 0xffffffff,
    );
    if (rendered == null) return null;

    final Uint8List bgraCopy;
    final int outW;
    final int outH;
    try {
      outW = rendered.width;
      outH = rendered.height;
      bgraCopy = Uint8List.fromList(rendered.pixels);
    } finally {
      rendered.dispose();
    }

    return _runEncodeBgraInIsolate(
      bgraBytes: bgraCopy,
      width: outW,
      height: outH,
      format: PdfToImagesFormat.png,
      quality: 80,
      transparentBackground: false,
    );
  }

  /// Converts [selectedPageNumbers] sequentially into uniquely named images
  /// under `techhub_pdf_outputs/pdf_to_images/<session>/`.
  ({
    PdfOperationTask task,
    Future<PdfToImagesConversionOutput?> Function() getConversionOutput,
  })
  startConversion({
    required String pdfPath,
    required String pdfFileName,
    required List<int> selectedPageNumbers,
    required PdfToImagesConfig config,
    String? password,
  }) {
    final opId = 'pdf2img_${DateTime.now().microsecondsSinceEpoch}';
    PdfToImagesConversionOutput? detailedOutput;

    final operation = PdfOperationModel(
      operationId: opId,
      type: PdfOperationType.pdfToImages,
      inputPaths: [pdfPath],
      options: {
        'pages': selectedPageNumbers,
        'format': config.format.name,
        'dpi': config.dpiPreset.dpi,
        'quality': config.qualityPreset.name,
        'background': config.effectiveBackground.name,
      },
      createdAt: DateTime.now().toUtc(),
    );

    final task = _pdfRepository.startOperation(
      operation: operation,
      validatePdfInputs: true,
      executor: (token, reportProgress) async {
        if (selectedPageNumbers.isEmpty) {
          throw PdfProcessingException.processingFailed(
            'Select at least one page to convert.',
          );
        }

        final sessionDir = await _createUniqueSessionDirectory(pdfFileName);
        final generatedModels = <ConvertedImageModel>[];
        PdfDocument? document;
        var totalOutputBytes = 0;

        try {
          await _initializer();
          document = await _documentOpener(pdfPath, password: password);
          final totalPages = document.pages.length;

          for (var i = 0; i < selectedPageNumbers.length; i++) {
            token.throwIfCancelled();
            final pageNum = selectedPageNumbers[i];
            if (pageNum < 1 || pageNum > totalPages) {
              throw PdfProcessingException.processingFailed(
                'Requested page $pageNum is outside 1–$totalPages.',
              );
            }

            final page = document.pages[pageNum - 1];
            final pixelSize = config.expectedPixelSize(page.width, page.height);
            final totalPixels = pixelSize.width * pixelSize.height;
            if (totalPixels > maxSinglePagePixels) {
              throw PdfProcessingException(
                code: PdfErrorCode.processingFailed,
                userMessage:
                    'Page $pageNum at ${config.dpiPreset.label} (${pixelSize.width}×${pixelSize.height}px) exceeds safe device memory limits. Select a lower DPI.',
              );
            }

            final renderToken = page.createCancellationToken();
            final useTransparent =
                config.effectiveBackground ==
                PdfPageBackgroundOption.transparent;
            final bgColor = useTransparent ? 0x00000000 : 0xffffffff;

            reportProgress(
              PdfProcessingProgress(
                operationId: opId,
                progress: 0.1 + (0.88 * (i / selectedPageNumbers.length)),
                totalSteps: selectedPageNumbers.length,
                completedSteps: i,
                status: PdfProcessingStatus.processing,
                statusMessage:
                    'Rendering page $pageNum (${i + 1} of ${selectedPageNumbers.length})...',
              ),
            );

            // Check cancellation just before invoking native render.
            if (token.isCancelled) {
              renderToken.cancel();
              token.throwIfCancelled();
            }

            final rendered = await page.render(
              width: pixelSize.width,
              height: pixelSize.height,
              fullWidth: pixelSize.width.toDouble(),
              fullHeight: pixelSize.height.toDouble(),
              backgroundColor: bgColor,
              cancellationToken: renderToken,
            );

            if (token.isCancelled) {
              rendered?.dispose();
              token.throwIfCancelled();
            }
            if (rendered == null) {
              throw PdfProcessingException.processingFailed(
                'PDF renderer returned empty output for page $pageNum.',
              );
            }

            final Uint8List bgraCopy;
            final int outW;
            final int outH;
            try {
              outW = rendered.width;
              outH = rendered.height;
              bgraCopy = Uint8List.fromList(rendered.pixels);
            } finally {
              rendered.dispose();
            }

            token.throwIfCancelled();

            final encodedBytes = await _runEncodeBgraInIsolate(
              bgraBytes: bgraCopy,
              width: outW,
              height: outH,
              format: config.format,
              quality: config.qualityPreset.qualityValue,
              transparentBackground: useTransparent,
            );

            token.throwIfCancelled();

            final paddedPage = pageNum.toString().padLeft(3, '0');
            var outFileName =
                'TechHub_PDF_Page_$paddedPage.${config.fileExtension}';
            var outFile = File(
              '${sessionDir.path}${Platform.pathSeparator}$outFileName',
            );
            var suffix = 1;
            while (await outFile.exists()) {
              outFileName =
                  'TechHub_PDF_Page_${paddedPage}_$suffix.${config.fileExtension}';
              outFile = File(
                '${sessionDir.path}${Platform.pathSeparator}$outFileName',
              );
              suffix++;
            }

            await outFile.writeAsBytes(encodedBytes, flush: true);
            final fileBytes = encodedBytes.length;
            totalOutputBytes += fileBytes;

            generatedModels.add(
              ConvertedImageModel(
                pageNumber: pageNum,
                outputFilePath: outFile.path,
                outputFileName: outFileName,
                fileSizeBytes: fileBytes,
                width: outW,
                height: outH,
                formatLabel: config.formatLabel,
              ),
            );

            reportProgress(
              PdfProcessingProgress(
                operationId: opId,
                progress: 0.1 + (0.88 * ((i + 1) / selectedPageNumbers.length)),
                totalSteps: selectedPageNumbers.length,
                completedSteps: i + 1,
                status: PdfProcessingStatus.processing,
                statusMessage:
                    'Converted page $pageNum (${i + 1} of ${selectedPageNumbers.length})',
              ),
            );
          }

          detailedOutput = PdfToImagesConversionOutput(
            images: List<ConvertedImageModel>.unmodifiable(generatedModels),
            sessionDirectoryPath: sessionDir.path,
            totalOutputBytes: totalOutputBytes,
          );

          return PdfProcessingResult.success(
            outputFilePath: sessionDir.path,
            outputFileName: PdfFileUtils.extractFileName(sessionDir.path),
            outputFileSizeBytes: totalOutputBytes,
            outputFilePaths: generatedModels
                .map((e) => e.outputFilePath)
                .toList(growable: false),
          );
        } catch (error) {
          // Clean up incomplete files / session folder on failure or cancellation.
          await _cleanupIncompleteSession(sessionDir, generatedModels);
          rethrow;
        } finally {
          await document?.dispose();
        }
      },
    );

    return (task: task, getConversionOutput: () async => detailedOutput);
  }

  Future<Directory> _createUniqueSessionDirectory(String pdfFileName) async {
    final outputRoot = await _pdfFileService.getOutputDirectory();
    final pdfToImagesRoot = Directory(
      '${outputRoot.path}${Platform.pathSeparator}pdf_to_images',
    );
    if (!await pdfToImagesRoot.exists()) {
      await pdfToImagesRoot.create(recursive: true);
    }

    final base = PdfFileUtils.sanitizeBaseName(pdfFileName);
    final ts = DateTime.now().microsecondsSinceEpoch;
    final dir = Directory(
      '${pdfToImagesRoot.path}${Platform.pathSeparator}${base}_$ts',
    );
    await dir.create(recursive: true);
    return dir;
  }

  Future<void> _cleanupIncompleteSession(
    Directory sessionDir,
    List<ConvertedImageModel> createdFiles,
  ) async {
    for (final file in createdFiles) {
      await _pdfFileService.deleteFileIfExists(file.outputFilePath);
    }
    try {
      if (await sessionDir.exists()) {
        await sessionDir.delete(recursive: true);
      }
    } catch (_) {}
  }
}

Future<Uint8List> _runEncodeBgraInIsolate({
  required Uint8List bgraBytes,
  required int width,
  required int height,
  required PdfToImagesFormat format,
  required int quality,
  required bool transparentBackground,
}) {
  return Isolate.run(
    () => _encodeBgraInIsolate(
      bgraBytes: bgraBytes,
      width: width,
      height: height,
      format: format,
      quality: quality,
      transparentBackground: transparentBackground,
    ),
  );
}

Uint8List _encodeBgraInIsolate({
  required Uint8List bgraBytes,
  required int width,
  required int height,
  required PdfToImagesFormat format,
  required int quality,
  required bool transparentBackground,
}) {
  final decoded = img.Image.fromBytes(
    width: width,
    height: height,
    bytes: bgraBytes.buffer,
    order: img.ChannelOrder.bgra,
    numChannels: 4,
  );

  switch (format) {
    case PdfToImagesFormat.png:
      return Uint8List.fromList(img.encodePng(decoded, level: 6));
    case PdfToImagesFormat.webp:
      return Uint8List.fromList(
        img.encodeWebP(
          decoded,
          lossless: false,
          quality: quality,
          method: 4,
          alphaQuality: transparentBackground ? quality : 100,
        ),
      );
    case PdfToImagesFormat.jpeg:
      // Ensure opaque RGB canvas before JPEG encoding.
      final rgb = img.Image(width: width, height: height);
      img.fill(rgb, color: img.ColorRgb8(255, 255, 255));
      img.compositeImage(rgb, decoded);
      return Uint8List.fromList(img.encodeJpg(rgb, quality: quality));
  }
}
