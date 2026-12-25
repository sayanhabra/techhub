import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:image/image.dart' as img;
import 'package:pdfium_dart/pdfium_dart.dart' as pdfium;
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
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compress_pdf_config.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compress_pdf_result_model.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compression_preset.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_file_utils.dart';

typedef PdfCompressDocumentOpener =
    Future<PdfDocument> Function(String filePath, {String? password});

typedef PdfCompressNewDocumentFactory =
    Future<PdfDocument> Function({required String sourceName});

/// Hybrid PDFium optimization + JPEG image downsampling service built on Phase 10.1
/// (`PdfRepository`, `PdfFileService`), `pdfrx` (`FPDF_SaveAsCopy`), and `pdfium_dart`.
class CompressPdfService {
  CompressPdfService({
    required this._pdfRepository,
    required this._pdfFileService,
    PdfCompressDocumentOpener? documentOpener,
    PdfCompressNewDocumentFactory? newDocumentFactory,
    Future<void> Function()? initializer,
  }) : _documentOpener = documentOpener ?? _defaultOpenDocument,
       _newDocumentFactory = newDocumentFactory ?? _defaultCreateDocument,
       _initializer = initializer ?? pdfrxFlutterInitialize;

  final PdfRepository _pdfRepository;
  final PdfFileService _pdfFileService;
  final PdfCompressDocumentOpener _documentOpener;
  final PdfCompressNewDocumentFactory _newDocumentFactory;
  final Future<void> Function() _initializer;

  static Future<PdfDocument> _defaultOpenDocument(
    String filePath, {
    String? password,
  }) {
    return PdfDocument.openFile(
      filePath,
      passwordProvider: password == null
          ? null
          : createSimplePasswordProvider(password),
      firstAttemptByEmptyPassword: password == null,
      useProgressiveLoading: false,
    );
  }

  static Future<PdfDocument> _defaultCreateDocument({
    required String sourceName,
  }) {
    return PdfDocument.createNew(sourceName: sourceName);
  }

  /// Generates default filename `TechHub_Compressed_YYYYMMDD_HHMMSS.pdf`.
  static String buildDefaultFileName({DateTime? now}) {
    final local = (now ?? DateTime.now()).toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    final ss = local.second.toString().padLeft(2, '0');
    return 'TechHub_Compressed_$y$m${d}_$hh$mm$ss.pdf';
  }

  /// Resolves a collision-safe output path inside `techhub_pdf_outputs/compress_pdf/`.
  Future<({String path, String fileName, String directoryPath})>
  resolveNonOverwritingOutputPath(String requestedName) async {
    final outputRoot = await _pdfFileService.getOutputDirectory();
    final compressRoot = Directory(
      '${outputRoot.path}${Platform.pathSeparator}compress_pdf',
    );
    if (!await compressRoot.exists()) {
      await compressRoot.create(recursive: true);
    }

    final trimmed = requestedName.trim();
    final rawBase = trimmed.isEmpty
        ? PdfFileUtils.sanitizeBaseName(buildDefaultFileName())
        : PdfFileUtils.sanitizeBaseName(trimmed);
    var candidateName = '$rawBase.pdf';
    var candidateFile = File(
      '${compressRoot.path}${Platform.pathSeparator}$candidateName',
    );
    var suffix = 1;
    while (await candidateFile.exists()) {
      candidateName = '${rawBase}_$suffix.pdf';
      candidateFile = File(
        '${compressRoot.path}${Platform.pathSeparator}$candidateName',
      );
      suffix++;
    }
    return (
      path: candidateFile.path,
      fileName: candidateName,
      directoryPath: compressRoot.path,
    );
  }

  Future<void> discardOutputFile(String filePath) {
    return _pdfFileService.deleteFileIfExists(filePath);
  }

  Future<
    ({
      String? candidatePath,
      int candidateSizeBytes,
      int imagesInspected,
      int imagesOptimized,
      int transparentSkipped,
    })
  > _createCustomTargetCandidates({
    required String pdfPath,
    required String? password,
    required CompressPdfConfig config,
    required int originalSizeBytes,
    required String stagingPath,
    required PdfCancellationToken token,
    required void Function(PdfProcessingProgress progress) reportProgress,
    required String opId,
  }) async {
    final profiles = <(
      PdfCompressDpiPreset dpi,
      PdfCompressJpegQuality quality,
      PdfCompressColorMode color,
      bool preserveMetadata,
    )>[
      (
        PdfCompressDpiPreset.dpi72,
        PdfCompressJpegQuality.low,
        PdfCompressColorMode.preserveOriginal,
        config.preserveMetadata,
      ),
      (
        PdfCompressDpiPreset.dpi72,
        PdfCompressJpegQuality.minimum,
        PdfCompressColorMode.preserveOriginal,
        config.preserveMetadata,
      ),
      (
        PdfCompressDpiPreset.dpi72,
        PdfCompressJpegQuality.minimum,
        PdfCompressColorMode.grayscale,
        false,
      ),
    ];

    String? smallestPath;
    var smallestSize = originalSizeBytes;
    var totalInspected = 0;
    var totalOptimized = 0;
    var totalTransparent = 0;

    await _initializer();

    for (var attempt = 0; attempt < profiles.length; attempt++) {
      token.throwIfCancelled();
      final profile = profiles[attempt];
      final attemptPath =
          '$stagingPath.custom_${attempt + 1}.attempt';
      final attemptFile = File(attemptPath);
      PdfDocument? document;

      try {
        document = await _documentOpener(pdfPath, password: password);
        final pageCount = document.pages.length;
        if (pageCount <= 0) continue;
        var imagesInspected = 0;
        var imagesOptimized = 0;
        var transparentSkipped = 0;
        final docAddress =
            await document.useNativeDocumentHandle((handle) => handle);

        for (var pageIdx = 0; pageIdx < pageCount; pageIdx++) {
          token.throwIfCancelled();
          reportProgress(
            PdfProcessingProgress(
              operationId: opId,
              progress: 0.1 + (0.70 * ((pageIdx + attempt * pageCount) /
                  (pageCount * profiles.length))),
              totalSteps: pageCount * profiles.length,
              completedSteps: pageIdx + attempt * pageCount,
              status: PdfProcessingStatus.processing,
              statusMessage:
                  'Custom target retry ${attempt + 1} of ${profiles.length}: page ${pageIdx + 1} of $pageCount...',
            ),
          );

          final scan = await PdfrxEntryFunctions.instance.compute(
            _inspectPageImageCandidatesWorker,
            (docAddress: docAddress, pageIndex: pageIdx),
          );
          transparentSkipped += scan.transparentSkipped;
          imagesInspected += scan.candidates.length;

          for (final candidate in scan.candidates) {
            token.throwIfCancelled();
            final targetW =
                ((candidate.renderWidthPt / 72.0) * profile.$1.dpi)
                    .round()
                    .clamp(16, candidate.origWidth);
            final targetH =
                ((candidate.renderHeightPt / 72.0) * profile.$1.dpi)
                    .round()
                    .clamp(16, candidate.origHeight);
            final extracted = await PdfrxEntryFunctions.instance.compute(
              _extractSingleImageBitmapWorker,
              (
                docAddress: docAddress,
                pageIndex: pageIdx,
                objectIndex: candidate.objectIndex,
              ),
            );
            if (extracted == null) continue;

            final encoded = await _runRecompressBitmapToJpegInIsolate(
              bitmapBytes: extracted.bytes,
              width: extracted.width,
              height: extracted.height,
              stride: extracted.stride,
              format: extracted.format,
              maxTargetW: targetW,
              maxTargetH: targetH,
              quality: profile.$2.qualityValue,
              grayscale: profile.$3 == PdfCompressColorMode.grayscale,
            );
            if (encoded == null ||
                encoded.isEmpty ||
                (candidate.rawStreamBytes > 0 &&
                    encoded.length >= candidate.rawStreamBytes &&
                    profile.$3 == PdfCompressColorMode.preserveOriginal)) {
              continue;
            }

            final replaced = await PdfrxEntryFunctions.instance.compute(
              _replaceImageObjectWorker,
              (
                docAddress: docAddress,
                pageIndex: pageIdx,
                objectIndex: candidate.objectIndex,
                jpegBytes: encoded,
              ),
            );
            if (replaced) imagesOptimized++;
          }
        }

        final Uint8List pdfBytes;
        if (profile.$4) {
          pdfBytes = await document.encodePdf(
            incremental: false,
            removeSecurity: false,
          );
        } else {
          final cleanDoc = await _newDocumentFactory(
            sourceName: 'custom_target_attempt_${attempt + 1}.pdf',
          );
          try {
            cleanDoc.pages = [...document.pages];
            await cleanDoc.assemble();
            pdfBytes = await cleanDoc.encodePdf(
              incremental: false,
              removeSecurity: false,
            );
          } finally {
            await cleanDoc.dispose();
          }
        }

        await attemptFile.writeAsBytes(pdfBytes, flush: true);
        final validated = await _pdfRepository.inspectDocument(
          attemptPath,
          password: password == null || password.isEmpty ? null : password,
          includePageDetails: false,
        );
        if (validated.pageCount != pageCount) {
          await attemptFile.delete();
          continue;
        }

        final attemptSize = await attemptFile.length();
        totalInspected += imagesInspected;
        totalOptimized += imagesOptimized;
        totalTransparent += transparentSkipped;

        if (attemptSize < smallestSize) {
          if (smallestPath != null) {
            await _pdfFileService.deleteFileIfExists(smallestPath);
          }
          smallestSize = attemptSize;
          smallestPath = attemptPath;
        } else {
          await attemptFile.delete();
        }

        if (config.customTargetSizeBytes != null &&
            smallestSize <= config.customTargetSizeBytes!) {
          break;
        }
      } catch (_) {
        await attemptFile.delete();
        rethrow;
      } finally {
        await document?.dispose();
      }
    }

    if (smallestPath == null || smallestSize >= originalSizeBytes) {
      if (smallestPath != null) {
        await _pdfFileService.deleteFileIfExists(smallestPath);
      }
      smallestPath = null;
      smallestSize = originalSizeBytes;
    }

    return (
      candidatePath: smallestPath,
      candidateSizeBytes: smallestSize,
      imagesInspected: totalInspected,
      imagesOptimized: totalOptimized,
      transparentSkipped: totalTransparent,
    );
  }

  /// Runs page-by-page embedded image optimization and structural non-incremental
  /// PDF rewriting inside a tracked Phase 10.1 [PdfOperationTask].
  ({
    PdfOperationTask task,
    Future<CompressPdfResultModel?> Function() getCompressionResult,
  })
  startCompression({
    required String pdfPath,
    required String pdfFileName,
    required CompressPdfConfig config,
    String? password,
    void Function(bool isFinalizingWrite)? onFinalizingChanged,
  }) {
    final opId = 'pdf_compress_${DateTime.now().microsecondsSinceEpoch}';
    CompressPdfResultModel? detailedResult;

    final operation = PdfOperationModel(
      operationId: opId,
      type: PdfOperationType.compressPdf,
      inputPaths: [pdfPath],
      outputFileNameHint: config.outputFileName,
      options: {
        'preset': config.preset.name,
        'targetDpi': config.targetDpi.dpi,
        'jpegQuality': config.jpegQuality.qualityValue,
        'colorMode': config.colorMode.name,
        'preserveMetadata': config.preserveMetadata,
        'customTargetSizeBytes': config.customTargetSizeBytes,
      },
      createdAt: DateTime.now().toUtc(),
    );

    final task = _pdfRepository.startOperation(
      operation: operation,
      validatePdfInputs: true,
      executor: (token, reportProgress) async {
        final sourceFile = File(pdfPath);
        final originalSizeBytes = await sourceFile.length();
        final outputTarget = await resolveNonOverwritingOutputPath(
          config.outputFileName,
        );
        final stagingPath = await _pdfRepository.createOutputPath(
          sourceName: outputTarget.fileName,
          operation: PdfOperationType.compressPdf,
          extension: 'pdf',
          temporary: true,
        );

        PdfDocument? document;
        var createdFinalOutput = false;
        var imagesInspected = 0;
        var imagesOptimized = 0;
        var transparentSkipped = 0;

        try {
          await _initializer();
          if (config.preset == CompressionPreset.custom) {
            final custom = await _createCustomTargetCandidates(
              pdfPath: pdfPath,
              password: password,
              config: config,
              originalSizeBytes: originalSizeBytes,
              stagingPath: stagingPath,
              token: token,
              reportProgress: reportProgress,
              opId: opId,
            );

            token.throwIfCancelled();
            if (custom.candidatePath == null) {
              detailedResult = CompressPdfResultModel(
                outputFilePath: pdfPath,
                outputFileName: pdfFileName,
                outputDirectoryPath: File(pdfPath).parent.path,
                sourceFileName: pdfFileName,
                originalSizeBytes: originalSizeBytes,
                compressedSizeBytes: originalSizeBytes,
                imagesInspectedCount: custom.imagesInspected,
                imagesOptimizedCount: custom.imagesOptimized,
                transparentImagesSkipped: custom.transparentSkipped,
                preset: config.preset,
                targetSizeBytes: config.customTargetSizeBytes,
                targetAchieved: false,
                targetNotAchievedMessage:
                    'Your PDF could not be compressed to the selected size without excessive quality loss. The smallest available output is shown.',
                durationMs: 0,
              );
              return PdfProcessingResult.success(
                outputFilePath: pdfPath,
                outputFileName: pdfFileName,
                outputFileSizeBytes: originalSizeBytes,
              );
            }

            final candidateFile = File(custom.candidatePath!);
            final outFile = File(outputTarget.path);
            try {
              await candidateFile.rename(outFile.path);
            } catch (_) {
              await candidateFile.copy(outFile.path);
              await _pdfFileService.deleteFileIfExists(custom.candidatePath!);
            }
            createdFinalOutput = true;
            final target = config.customTargetSizeBytes;
            final targetAchieved =
                target != null && custom.candidateSizeBytes <= target;
            detailedResult = CompressPdfResultModel(
              outputFilePath: outFile.path,
              outputFileName: outputTarget.fileName,
              outputDirectoryPath: outputTarget.directoryPath,
              sourceFileName: pdfFileName,
              originalSizeBytes: originalSizeBytes,
              compressedSizeBytes: custom.candidateSizeBytes,
              imagesInspectedCount: custom.imagesInspected,
              imagesOptimizedCount: custom.imagesOptimized,
              transparentImagesSkipped: custom.transparentSkipped,
              preset: config.preset,
              targetSizeBytes: target,
              targetAchieved: targetAchieved,
              targetNotAchievedMessage: targetAchieved
                  ? null
                  : 'Your PDF could not be compressed to the selected size without excessive quality loss. The smallest available output is shown.',
              durationMs: 0,
            );
            return PdfProcessingResult.success(
              outputFilePath: outFile.path,
              outputFileName: outputTarget.fileName,
              outputFileSizeBytes: custom.candidateSizeBytes,
            );
          }

          document = await _documentOpener(pdfPath, password: password);
          final pageCount = document.pages.length;
          if (pageCount <= 0) {
            throw PdfProcessingException.corruptedPdf(
              '$pdfFileName contains zero readable pages.',
            );
          }

          final docAddress = await document.useNativeDocumentHandle((h) => h);

          for (var pageIdx = 0; pageIdx < pageCount; pageIdx++) {
            token.throwIfCancelled();

            reportProgress(
              PdfProcessingProgress(
                operationId: opId,
                progress: 0.1 + (0.70 * (pageIdx / pageCount)),
                totalSteps: pageCount,
                completedSteps: pageIdx,
                status: PdfProcessingStatus.processing,
                statusMessage:
                    'Optimizing images on page ${pageIdx + 1} of $pageCount...',
              ),
            );

            final scan = await PdfrxEntryFunctions.instance.compute(
              _inspectPageImageCandidatesWorker,
              (docAddress: docAddress, pageIndex: pageIdx),
            );

            transparentSkipped += scan.transparentSkipped;
            imagesInspected += scan.candidates.length;

            for (final candidate in scan.candidates) {
              token.throwIfCancelled();

              // Compute target display pixels at configured DPI, never upscaling.
              final targetW =
                  ((candidate.renderWidthPt / 72.0) * config.targetDpi.dpi)
                      .round()
                      .clamp(16, candidate.origWidth);
              final targetH =
                  ((candidate.renderHeightPt / 72.0) * config.targetDpi.dpi)
                      .round()
                      .clamp(16, candidate.origHeight);
              final needsResize =
                  targetW < candidate.origWidth ||
                  targetH < candidate.origHeight;
              final forceGrayscale =
                  config.colorMode == PdfCompressColorMode.grayscale;

              // Skip low-preset lossless pass on already-compact small images unless oversized.
              if (config.preset == CompressionPreset.low &&
                  !needsResize &&
                  !forceGrayscale &&
                  candidate.rawStreamBytes > 0 &&
                  candidate.rawStreamBytes <
                      (candidate.origWidth * candidate.origHeight) ~/ 2) {
                continue;
              }

              final extracted = await PdfrxEntryFunctions.instance
                  .compute(_extractSingleImageBitmapWorker, (
                    docAddress: docAddress,
                    pageIndex: pageIdx,
                    objectIndex: candidate.objectIndex,
                  ));
              if (extracted == null) continue;

              final encodedJpeg = await _runRecompressBitmapToJpegInIsolate(
                bitmapBytes: extracted.bytes,
                width: extracted.width,
                height: extracted.height,
                stride: extracted.stride,
                format: extracted.format,
                maxTargetW: targetW,
                maxTargetH: targetH,
                quality: config.jpegQuality.qualityValue,
                grayscale: forceGrayscale,
              );
              if (encodedJpeg == null || encodedJpeg.isEmpty) continue;

              // Replace embedded image only when smaller (or explicit grayscale conversion).
              final rawLen = candidate.rawStreamBytes;
              final strictlySmaller =
                  rawLen <= 0 || encodedJpeg.length < rawLen;
              final acceptableGrayscale =
                  forceGrayscale &&
                  (rawLen <= 0 ||
                      encodedJpeg.length <= (rawLen * 1.05).round());

              if (!strictlySmaller && !acceptableGrayscale) {
                continue;
              }

              token.throwIfCancelled();
              final replaced = await PdfrxEntryFunctions.instance
                  .compute(_replaceImageObjectWorker, (
                    docAddress: docAddress,
                    pageIndex: pageIdx,
                    objectIndex: candidate.objectIndex,
                    jpegBytes: encodedJpeg,
                  ));
              if (replaced) {
                imagesOptimized++;
              }
            }
          }

          token.throwIfCancelled();
          onFinalizingChanged?.call(true);
          reportProgress(
            PdfProcessingProgress(
              operationId: opId,
              progress: 0.85,
              totalSteps: pageCount,
              completedSteps: pageCount,
              status: PdfProcessingStatus.processing,
              statusMessage: 'Optimizing PDF structure and writing output...',
            ),
          );

          final Uint8List pdfBytes;
          if (config.preserveMetadata) {
            pdfBytes = await document.encodePdf(
              incremental: false,
              removeSecurity: false,
            );
          } else {
            // Re-importing pages into a fresh PDF strips document-level /Info
            // metadata and outlines while keeping vectors, fonts, and text.
            PdfDocument? cleanDoc;
            try {
              cleanDoc = await _newDocumentFactory(
                sourceName: outputTarget.fileName,
              );
              cleanDoc.pages = [...document.pages];
              await cleanDoc.assemble();
              pdfBytes = await cleanDoc.encodePdf(
                incremental: false,
                removeSecurity: false,
              );
            } finally {
              await cleanDoc?.dispose();
            }
          }
          onFinalizingChanged?.call(false);

          token.throwIfCancelled();
          if (pdfBytes.isEmpty) {
            throw PdfProcessingException.processingFailed(
              'PDF encoder generated an empty compressed file.',
            );
          }

          final stagingFile = File(stagingPath);
          await stagingFile.writeAsBytes(pdfBytes, flush: true);

          token.throwIfCancelled();
          reportProgress(
            PdfProcessingProgress(
              operationId: opId,
              progress: 0.94,
              totalSteps: pageCount,
              completedSteps: pageCount,
              status: PdfProcessingStatus.processing,
              statusMessage: 'Validating compressed PDF...',
            ),
          );

          // Validate generated staging output before publishing as final output.
          final validatedOut = await _pdfRepository.inspectDocument(
            stagingPath,
            password: password,
            includePageDetails: false,
          );
          if (validatedOut.pageCount != pageCount) {
            throw PdfProcessingException.processingFailed(
              'Compressed PDF validation failed: page count mismatch.',
            );
          }

          token.throwIfCancelled();
          final stagingSizeBytes = await stagingFile.length();
          final isCustomTarget = config.preset == CompressionPreset.custom;
          final customTargetBytes = config.customTargetSizeBytes;
          final candidateIsSmallerThanOriginal =
              stagingSizeBytes < originalSizeBytes;
          final targetAchieved =
              isCustomTarget &&
              customTargetBytes != null &&
              candidateIsSmallerThanOriginal &&
              stagingSizeBytes <= customTargetBytes;

          if (isCustomTarget && !candidateIsSmallerThanOriginal) {
            await _pdfFileService.deleteFileIfExists(stagingPath);
            final smallestMessage =
                'Your PDF could not be compressed to the selected size without excessive quality loss. The smallest available output is shown.';
            final sourceDirectory = File(pdfPath).parent.path;
            detailedResult = CompressPdfResultModel(
              outputFilePath: pdfPath,
              outputFileName: pdfFileName,
              outputDirectoryPath: sourceDirectory,
              sourceFileName: pdfFileName,
              originalSizeBytes: originalSizeBytes,
              compressedSizeBytes: originalSizeBytes,
              imagesInspectedCount: imagesInspected,
              imagesOptimizedCount: imagesOptimized,
              transparentImagesSkipped: transparentSkipped,
              preset: config.preset,
              targetSizeBytes: customTargetBytes,
              targetAchieved: false,
              targetNotAchievedMessage: smallestMessage,
              durationMs: 0,
            );
          } else {
            final outFile = File(outputTarget.path);
            try {
              await stagingFile.rename(outFile.path);
            } catch (_) {
              await stagingFile.copy(outFile.path);
              await _pdfFileService.deleteFileIfExists(stagingPath);
            }
            createdFinalOutput = true;

            final compressedSizeBytes = await outFile.length();
            detailedResult = CompressPdfResultModel(
              outputFilePath: outFile.path,
              outputFileName: outputTarget.fileName,
              outputDirectoryPath: outputTarget.directoryPath,
              sourceFileName: pdfFileName,
              originalSizeBytes: originalSizeBytes,
              compressedSizeBytes: compressedSizeBytes,
              imagesInspectedCount: imagesInspected,
              imagesOptimizedCount: imagesOptimized,
              transparentImagesSkipped: transparentSkipped,
              preset: config.preset,
              targetSizeBytes: customTargetBytes,
              targetAchieved: targetAchieved,
              targetNotAchievedMessage: isCustomTarget && !targetAchieved
                  ? 'Your PDF could not be compressed to the selected size without excessive quality loss. The smallest available output is shown.'
                  : null,
              durationMs: 0,
            );
          }

          final result = detailedResult;
          if (result == null) {
            throw PdfProcessingException.processingFailed(
              'Compressed PDF result could not be created.',
            );
          }
          final resultPath = result.outputFilePath;
          final resultName = result.outputFileName;
          final resultSize = result.compressedSizeBytes;
          return PdfProcessingResult.success(
            outputFilePath: resultPath,
            outputFileName: resultName,
            outputFileSizeBytes: resultSize,
          );
        } catch (error) {
          await _pdfFileService.deleteFileIfExists(stagingPath);
          if (createdFinalOutput) {
            await _pdfFileService.deleteFileIfExists(outputTarget.path);
          }
          rethrow;
        } finally {
          onFinalizingChanged?.call(false);
          await _pdfFileService.deleteFileIfExists(stagingPath);
          await document?.dispose();
        }
      },
    );

    return (task: task, getCompressionResult: () async => detailedResult);
  }
}

pdfium.PDFium? _workerPdfium;

pdfium.PDFium _getWorkerPdfium() {
  return _workerPdfium ??= pdfium.getPdfium(modulePath: Pdfrx.pdfiumModulePath);
}

typedef _PageImageCandidate = ({
  int objectIndex,
  int origWidth,
  int origHeight,
  double renderWidthPt,
  double renderHeightPt,
  int rawStreamBytes,
});

({List<_PageImageCandidate> candidates, int transparentSkipped})
_inspectPageImageCandidatesWorker(({int docAddress, int pageIndex}) params) {
  final lib = _getWorkerPdfium();
  final doc = pdfium.FPDF_DOCUMENT.fromAddress(params.docAddress);
  final page = lib.FPDF_LoadPage(doc, params.pageIndex);
  if (page == nullptr) {
    return (candidates: const [], transparentSkipped: 0);
  }

  final candidates = <_PageImageCandidate>[];
  var transparentSkipped = 0;

  try {
    final objCount = lib.FPDFPage_CountObjects(page);
    using((arena) {
      final meta = arena<pdfium.FPDF_IMAGEOBJ_METADATA>();
      final mat = arena<pdfium.FS_MATRIX>();
      final left = arena<Float>();
      final bottom = arena<Float>();
      final right = arena<Float>();
      final top = arena<Float>();

      for (var i = 0; i < objCount; i++) {
        final obj = lib.FPDFPage_GetObject(page, i);
        if (obj == nullptr) continue;
        if (lib.FPDFPageObj_GetType(obj) != pdfium.FPDF_PAGEOBJ_IMAGE) {
          continue;
        }
        if (lib.FPDFPageObj_HasTransparency(obj) != 0) {
          transparentSkipped++;
          continue;
        }
        if (lib.FPDFImageObj_GetImageMetadata(obj, page, meta) == 0) {
          continue;
        }
        final origW = meta.ref.width;
        final origH = meta.ref.height;
        if (origW < 48 && origH < 48) {
          continue;
        }

        double wPt = 0;
        double hPt = 0;
        if (lib.FPDFPageObj_GetMatrix(obj, mat) != 0) {
          wPt = math.sqrt(mat.ref.a * mat.ref.a + mat.ref.b * mat.ref.b);
          hPt = math.sqrt(mat.ref.c * mat.ref.c + mat.ref.d * mat.ref.d);
        }
        if (wPt < 1 || hPt < 1) {
          if (lib.FPDFPageObj_GetBounds(obj, left, bottom, right, top) != 0) {
            wPt = (right.value - left.value).abs();
            hPt = (top.value - bottom.value).abs();
          }
        }
        if (wPt < 1 || hPt < 1) {
          wPt = origW.toDouble();
          hPt = origH.toDouble();
        }

        final rawLen = lib.FPDFImageObj_GetImageDataRaw(obj, nullptr, 0);
        candidates.add((
          objectIndex: i,
          origWidth: origW,
          origHeight: origH,
          renderWidthPt: wPt,
          renderHeightPt: hPt,
          rawStreamBytes: rawLen,
        ));
      }
    });
  } finally {
    lib.FPDF_ClosePage(page);
  }

  return (candidates: candidates, transparentSkipped: transparentSkipped);
}

({Uint8List bytes, int width, int height, int stride, int format})?
_extractSingleImageBitmapWorker(
  ({int docAddress, int pageIndex, int objectIndex}) params,
) {
  final lib = _getWorkerPdfium();
  final doc = pdfium.FPDF_DOCUMENT.fromAddress(params.docAddress);
  final page = lib.FPDF_LoadPage(doc, params.pageIndex);
  if (page == nullptr) return null;

  pdfium.FPDF_BITMAP bitmap = nullptr;
  try {
    final obj = lib.FPDFPage_GetObject(page, params.objectIndex);
    if (obj == nullptr) return null;
    bitmap = lib.FPDFImageObj_GetBitmap(obj);
    if (bitmap == nullptr) return null;

    final w = lib.FPDFBitmap_GetWidth(bitmap);
    final h = lib.FPDFBitmap_GetHeight(bitmap);
    final stride = lib.FPDFBitmap_GetStride(bitmap);
    final format = lib.FPDFBitmap_GetFormat(bitmap);
    final buf = lib.FPDFBitmap_GetBuffer(bitmap);
    if (w <= 0 || h <= 0 || stride <= 0 || buf == nullptr) {
      return null;
    }

    final totalBytes = stride * h;
    final copy = Uint8List.fromList(buf.cast<Uint8>().asTypedList(totalBytes));
    return (bytes: copy, width: w, height: h, stride: stride, format: format);
  } finally {
    if (bitmap != nullptr) {
      lib.FPDFBitmap_Destroy(bitmap);
    }
    lib.FPDF_ClosePage(page);
  }
}

bool _replaceImageObjectWorker(
  ({int docAddress, int pageIndex, int objectIndex, Uint8List jpegBytes})
  params,
) {
  final lib = _getWorkerPdfium();
  final doc = pdfium.FPDF_DOCUMENT.fromAddress(params.docAddress);
  final page = lib.FPDF_LoadPage(doc, params.pageIndex);
  if (page == nullptr) return false;

  final dataLen = params.jpegBytes.length;
  final dataBuffer = malloc<Uint8>(dataLen);
  NativeCallable<
    Int Function(
      Pointer<Void>,
      UnsignedLong,
      Pointer<UnsignedChar>,
      UnsignedLong,
    )
  >?
  readCallable;
  Pointer<pdfium.FPDF_FILEACCESS>? fileAccess;

  try {
    final obj = lib.FPDFPage_GetObject(page, params.objectIndex);
    if (obj == nullptr) return false;

    dataBuffer.asTypedList(dataLen).setAll(0, params.jpegBytes);
    final fa = calloc<pdfium.FPDF_FILEACCESS>();
    fileAccess = fa;
    fa.ref.m_FileLen = dataLen;
    fa.ref.m_Param = nullptr;

    final callable =
        NativeCallable<
          Int Function(
            Pointer<Void>,
            UnsignedLong,
            Pointer<UnsignedChar>,
            UnsignedLong,
          )
        >.isolateLocal((
          Pointer<Void> param,
          int position,
          Pointer<UnsignedChar> pBuf,
          int size,
        ) {
          final remaining = dataLen - position;
          final toCopy = size < remaining ? size : remaining;
          if (toCopy <= 0) return 0;
          final srcPtr = dataBuffer + position;
          pBuf
              .cast<Uint8>()
              .asTypedList(toCopy)
              .setAll(0, srcPtr.asTypedList(toCopy));
          return toCopy;
        }, exceptionalReturn: 0);
    readCallable = callable;
    fa.ref.m_GetBlock = callable.nativeFunction;

    return using((arena) {
      final savedMatrix = arena<pdfium.FS_MATRIX>();
      final hasMatrix = lib.FPDFPageObj_GetMatrix(obj, savedMatrix) != 0;

      final pagesArr = arena<pdfium.FPDF_PAGE>();
      pagesArr.value = page;

      final ok = lib.FPDFImageObj_LoadJpegFileInline(pagesArr, 1, obj, fa);
      if (ok == 0) return false;

      if (hasMatrix) {
        lib.FPDFPageObj_SetMatrix(obj, savedMatrix);
      }
      return lib.FPDFPage_GenerateContent(page) != 0;
    });
  } finally {
    readCallable?.close();
    if (fileAccess != null) {
      calloc.free(fileAccess);
    }
    malloc.free(dataBuffer);
    lib.FPDF_ClosePage(page);
  }
}

Future<Uint8List?> _runRecompressBitmapToJpegInIsolate({
  required Uint8List bitmapBytes,
  required int width,
  required int height,
  required int stride,
  required int format,
  required int maxTargetW,
  required int maxTargetH,
  required int quality,
  required bool grayscale,
}) {
  return Isolate.run(
    () => _recompressBitmapToJpeg(
      bitmapBytes: bitmapBytes,
      width: width,
      height: height,
      stride: stride,
      format: format,
      maxTargetW: maxTargetW,
      maxTargetH: maxTargetH,
      quality: quality,
      grayscale: grayscale,
    ),
  );
}

Uint8List? _recompressBitmapToJpeg({
  required Uint8List bitmapBytes,
  required int width,
  required int height,
  required int stride,
  required int format,
  required int maxTargetW,
  required int maxTargetH,
  required int quality,
  required bool grayscale,
}) {
  img.Image? decoded;
  switch (format) {
    case pdfium.FPDFBitmap_Gray:
      decoded = img.Image(width: width, height: height, numChannels: 1);
      for (var y = 0; y < height; y++) {
        final rowStart = y * stride;
        for (var x = 0; x < width; x++) {
          final v = bitmapBytes[rowStart + x];
          decoded.setPixelR(x, y, v);
        }
      }
    case pdfium.FPDFBitmap_BGR:
      decoded = img.Image(width: width, height: height, numChannels: 3);
      for (var y = 0; y < height; y++) {
        final rowStart = y * stride;
        for (var x = 0; x < width; x++) {
          final idx = rowStart + x * 3;
          decoded.setPixelRgb(
            x,
            y,
            bitmapBytes[idx + 2],
            bitmapBytes[idx + 1],
            bitmapBytes[idx],
          );
        }
      }
    case pdfium.FPDFBitmap_BGRx:
    case pdfium.FPDFBitmap_BGRA:
    case pdfium.FPDFBitmap_BGRA_Premul:
      decoded = img.Image(width: width, height: height, numChannels: 3);
      for (var y = 0; y < height; y++) {
        final rowStart = y * stride;
        for (var x = 0; x < width; x++) {
          final idx = rowStart + x * 4;
          decoded.setPixelRgb(
            x,
            y,
            bitmapBytes[idx + 2],
            bitmapBytes[idx + 1],
            bitmapBytes[idx],
          );
        }
      }
    default:
      return null;
  }

  var working = decoded;
  if (maxTargetW < width || maxTargetH < height) {
    final scale = math.min(
      1.0,
      math.min(maxTargetW / width, maxTargetH / height),
    );
    final newW = (width * scale).round().clamp(16, width);
    final newH = (height * scale).round().clamp(16, height);
    if (newW < width || newH < height) {
      working = img.copyResize(
        working,
        width: newW,
        height: newH,
        interpolation: img.Interpolation.average,
      );
    }
  }

  if (grayscale) {
    working = img.grayscale(working);
  }

  return Uint8List.fromList(img.encodeJpg(working, quality: quality));
}
