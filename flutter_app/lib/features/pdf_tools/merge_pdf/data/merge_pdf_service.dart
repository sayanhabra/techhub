import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdfrx/pdfrx.dart';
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
import 'package:techhub_app/features/pdf_tools/merge_pdf/domain/models/merge_pdf_config.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/domain/models/merge_pdf_result_model.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_file_utils.dart';

typedef PdfMergeDocumentOpener =
    Future<PdfDocument> Function(String filePath, {String? password});

typedef PdfMergeNewDocumentFactory =
    Future<PdfDocument> Function({required String sourceName});

/// Validated source entry passed to [MergePdfService.startMerge] in target order.
class MergePdfInput {
  const MergePdfInput({
    required this.filePath,
    required this.fileName,
    required this.expectedPageCount,
    this.password,
  });

  final String filePath;
  final String fileName;
  final int expectedPageCount;
  final String? password;
}

/// Native page-preserving PDF assembly service built on `pdfrx` (`FPDF_ImportPagesByIndex`)
/// and Phase 10.1 (`PdfRepository`, `PdfFileService`).
class MergePdfService {
  MergePdfService({
    required this._pdfRepository,
    required this._pdfFileService,
    PdfMergeDocumentOpener? documentOpener,
    PdfMergeNewDocumentFactory? newDocumentFactory,
    Future<void> Function()? initializer,
  }) : _documentOpener = documentOpener ?? _defaultOpenDocument,
       _newDocumentFactory = newDocumentFactory ?? _defaultCreateDocument,
       _initializer = initializer ?? pdfrxFlutterInitialize;

  final PdfRepository _pdfRepository;
  final PdfFileService _pdfFileService;
  final PdfMergeDocumentOpener _documentOpener;
  final PdfMergeNewDocumentFactory _newDocumentFactory;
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

  /// Generates default filename `TechHub_Merged_PDF_YYYYMMDD_HHMMSS.pdf`.
  static String buildDefaultFileName({DateTime? now}) {
    final local = (now ?? DateTime.now()).toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    final ss = local.second.toString().padLeft(2, '0');
    return 'TechHub_Merged_PDF_$y$m${d}_$hh$mm$ss.pdf';
  }

  /// Validates and inspects a candidate source PDF using Phase 10.1 services.
  Future<PdfDocumentModel> inspectCandidatePdf(
    String filePath, {
    String? password,
  }) async {
    final model = await _pdfRepository.inspectDocument(
      filePath,
      password: password,
      includePageDetails: true,
    );
    if (model.pageCount <= 0) {
      throw PdfProcessingException.corruptedPdf(
        'Selected PDF contains zero pages.',
      );
    }
    return model;
  }

  /// Reads non-encrypted validation & header metadata when a PDF requires a password.
  Future<PdfDocumentModel> inspectLockedMetadata(String filePath) async {
    final report = await _pdfRepository.validatePdf(filePath);
    return PdfDocumentModel(
      filePath: report.filePath,
      fileName: report.fileName,
      fileSizeBytes: report.fileSizeBytes,
      pageCount: 0,
      createdAt: report.probe.creationDate,
      modifiedAt: report.probe.modificationDate,
      pdfVersion: report.probe.pdfVersion,
      isEncrypted: true,
      title: report.probe.title,
      author: report.probe.author,
      subject: report.probe.subject,
      creator: report.probe.creator,
      producer: report.probe.producer,
    );
  }

  /// Renders a lightweight page-1 PNG thumbnail without retaining native handles.
  Future<Uint8List?> renderFirstPageThumbnail({
    required String filePath,
    String? password,
    double targetWidth = 104,
  }) async {
    PdfDocument? document;
    try {
      await _initializer();
      document = await _documentOpener(filePath, password: password);
      if (document.pages.isEmpty) return null;
      final page = document.pages.first;
      final aspect = page.height / (page.width <= 0 ? 1 : page.width);
      final w = targetWidth.round().clamp(48, 220);
      final h = (targetWidth * aspect).round().clamp(48, 320);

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

      return _runEncodePngFromBgraInIsolate(
        bgraBytes: bgraCopy,
        width: outW,
        height: outH,
      );
    } catch (_) {
      return null;
    } finally {
      await document?.dispose();
    }
  }

  /// Resolves a collision-safe output path inside [PdfFileService.getOutputDirectory].
  Future<({String path, String fileName, String directoryPath})>
  resolveNonOverwritingOutputPath(String requestedName) async {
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
    return (
      path: candidateFile.path,
      fileName: candidateName,
      directoryPath: outputDir.path,
    );
  }

  /// Starts a tracked Phase 10.1 [PdfOperationTask] merging [inputs] in order.
  ///
  /// Each source document is opened, natively imported into the target document
  /// via `assemble()` + `reloadPages(pageNumbersToReload: ...)`, and immediately
  /// disposed before opening the next PDF, preserving vector graphics, fonts,
  /// searchable text, and original mixed page dimensions without rasterization.
  ({
    PdfOperationTask task,
    Future<MergePdfResultModel?> Function() getMergeOutput,
  })
  startMerge({
    required List<MergePdfInput> inputs,
    required MergePdfConfig config,
  }) {
    final opId = 'pdf_merge_${DateTime.now().microsecondsSinceEpoch}';
    MergePdfResultModel? mergeOutput;

    final operation = PdfOperationModel(
      operationId: opId,
      type: PdfOperationType.mergePdf,
      inputPaths: inputs.map((e) => e.filePath).toList(growable: false),
      outputFileNameHint: config.outputFileName,
      createdAt: DateTime.now().toUtc(),
    );

    final task = _pdfRepository.startOperation(
      operation: operation,
      validatePdfInputs: true,
      executor: (token, reportProgress) async {
        if (inputs.length < 2) {
          throw PdfProcessingException.processingFailed(
            'Select at least two valid PDF documents to merge.',
          );
        }

        final outputTarget = await resolveNonOverwritingOutputPath(
          config.outputFileName,
        );
        final tempStagingPath = await _pdfRepository.createOutputPath(
          sourceName: outputTarget.fileName,
          operation: PdfOperationType.mergePdf,
          extension: 'tmp',
          temporary: true,
        );

        PdfDocument? targetDoc;
        var createdFinalOutput = false;
        var mergedPageCount = 0;

        try {
          await _initializer();
          targetDoc = await _newDocumentFactory(
            sourceName: outputTarget.fileName,
          );

          for (var i = 0; i < inputs.length; i++) {
            token.throwIfCancelled();
            final item = inputs[i];

            reportProgress(
              PdfProcessingProgress(
                operationId: opId,
                progress: 0.1 + (0.75 * (i / inputs.length)),
                totalSteps: inputs.length,
                completedSteps: i,
                status: PdfProcessingStatus.processing,
                statusMessage:
                    'Assembling document ${i + 1} of ${inputs.length}: ${item.fileName}',
              ),
            );

            PdfDocument? srcDoc;
            try {
              srcDoc = await _documentOpener(
                item.filePath,
                password: item.password,
              );
              token.throwIfCancelled();

              if (srcDoc.pages.isEmpty) {
                throw PdfProcessingException.corruptedPdf(
                  '${item.fileName} has no readable pages.',
                );
              }

              final previousCount = targetDoc.pages.length;
              final nextTotalCount = previousCount + srcDoc.pages.length;

              // Append source pages in exact document sequence and import natively.
              targetDoc.pages = [...targetDoc.pages, ...srcDoc.pages];
              final assembled = await targetDoc.assemble();
              if (!assembled && nextTotalCount > previousCount) {
                throw PdfProcessingException.processingFailed(
                  'Failed to import pages from ${item.fileName}.',
                );
              }

              // Rebind targetDoc page handles to targetDoc before disposing srcDoc.
              await targetDoc.reloadPages(
                pageNumbersToReload: List<int>.generate(
                  nextTotalCount,
                  (idx) => idx + 1,
                  growable: false,
                ),
              );
              mergedPageCount = targetDoc.pages.length;
            } finally {
              await srcDoc?.dispose();
            }
          }

          token.throwIfCancelled();
          reportProgress(
            PdfProcessingProgress(
              operationId: opId,
              progress: 0.90,
              totalSteps: inputs.length,
              completedSteps: inputs.length,
              status: PdfProcessingStatus.processing,
              statusMessage: 'Writing merged PDF ($mergedPageCount pages)...',
            ),
          );

          final encodedBytes = await targetDoc.encodePdf(
            incremental: false,
            removeSecurity: false,
          );

          token.throwIfCancelled();
          if (encodedBytes.isEmpty) {
            throw PdfProcessingException.processingFailed(
              'PDF encoder produced an empty output document.',
            );
          }

          final stagingFile = File(tempStagingPath);
          await stagingFile.writeAsBytes(encodedBytes, flush: true);

          token.throwIfCancelled();
          final outFile = File(outputTarget.path);
          try {
            await stagingFile.rename(outFile.path);
          } catch (_) {
            await stagingFile.copy(outFile.path);
            await _pdfFileService.deleteFileIfExists(tempStagingPath);
          }
          createdFinalOutput = true;

          final finalSize = await outFile.length();
          mergeOutput = MergePdfResultModel(
            outputFilePath: outFile.path,
            outputFileName: outputTarget.fileName,
            outputFileSizeBytes: finalSize,
            mergedPageCount: mergedPageCount,
            sourceDocumentCount: inputs.length,
            sourceFileNames: inputs
                .map((e) => e.fileName)
                .toList(growable: false),
            durationMs: 0,
            outputDirectoryPath: outputTarget.directoryPath,
          );

          return PdfProcessingResult.success(
            outputFilePath: outFile.path,
            outputFileName: outputTarget.fileName,
            outputFileSizeBytes: finalSize,
          );
        } catch (error) {
          await _pdfFileService.deleteFileIfExists(tempStagingPath);
          if (createdFinalOutput) {
            await _pdfFileService.deleteFileIfExists(outputTarget.path);
          }
          rethrow;
        } finally {
          await _pdfFileService.deleteFileIfExists(tempStagingPath);
          await targetDoc?.dispose();
        }
      },
    );

    return (task: task, getMergeOutput: () async => mergeOutput);
  }
}

Future<Uint8List> _runEncodePngFromBgraInIsolate({
  required Uint8List bgraBytes,
  required int width,
  required int height,
}) {
  return Isolate.run(
    () =>
        _encodePngFromBgra(bgraBytes: bgraBytes, width: width, height: height),
  );
}

Uint8List _encodePngFromBgra({
  required Uint8List bgraBytes,
  required int width,
  required int height,
}) {
  final decoded = img.Image.fromBytes(
    width: width,
    height: height,
    bytes: bgraBytes.buffer,
    order: img.ChannelOrder.bgra,
    numChannels: 4,
  );
  return Uint8List.fromList(img.encodePng(decoded, level: 4));
}
