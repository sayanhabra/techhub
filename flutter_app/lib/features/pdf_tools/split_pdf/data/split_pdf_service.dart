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
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_config.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_output_item.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_result_model.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_file_utils.dart';

typedef PdfSplitDocumentOpener =
    Future<PdfDocument> Function(
      String filePath, {
      String? password,
      bool useProgressiveLoading,
    });

typedef PdfSplitNewDocumentFactory =
    Future<PdfDocument> Function({required String sourceName});

/// Native page-preserving PDF splitting service built on Phase 10.1 (`PdfRepository`,
/// `PdfFileService`) and the verified Phase 10.4 `pdfrx` PDFium page-import engine.
class SplitPdfService {
  SplitPdfService({
    required this._pdfRepository,
    required this._pdfFileService,
    PdfSplitDocumentOpener? documentOpener,
    PdfSplitNewDocumentFactory? newDocumentFactory,
    Future<void> Function()? initializer,
  }) : _documentOpener = documentOpener ?? _defaultOpenDocument,
       _newDocumentFactory = newDocumentFactory ?? _defaultCreateDocument,
       _initializer = initializer ?? pdfrxFlutterInitialize;

  final PdfRepository _pdfRepository;
  final PdfFileService _pdfFileService;
  final PdfSplitDocumentOpener _documentOpener;
  final PdfSplitNewDocumentFactory _newDocumentFactory;
  final Future<void> Function() _initializer;

  static Future<PdfDocument> _defaultOpenDocument(
    String filePath, {
    String? password,
    bool useProgressiveLoading = false,
  }) {
    return PdfDocument.openFile(
      filePath,
      passwordProvider: password == null
          ? null
          : createSimplePasswordProvider(password),
      firstAttemptByEmptyPassword: password == null,
      useProgressiveLoading: useProgressiveLoading,
    );
  }

  static Future<PdfDocument> _defaultCreateDocument({
    required String sourceName,
  }) {
    return PdfDocument.createNew(sourceName: sourceName);
  }

  /// Opens a progressive PDFium document handle for lazy page thumbnails.
  Future<PdfDocument> openDocumentForPreview(
    String filePath, {
    String? password,
  }) async {
    await _initializer();
    return _documentOpener(
      filePath,
      password: password,
      useProgressiveLoading: true,
    );
  }

  /// Renders one lightweight thumbnail PNG (`~180 px` wide) and disposes `PdfImage`.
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

    return _runEncodeThumbnailPngInIsolate(
      bgraBytes: bgraCopy,
      width: outW,
      height: outH,
    );
  }

  /// Safely renames one output PDF inside [sessionDirectoryPath] without
  /// overwriting any existing file.
  Future<({String path, String fileName})> renameOutputFile({
    required String sessionDirectoryPath,
    required String currentPath,
    required String desiredName,
  }) async {
    final currentFile = File(currentPath);
    if (!await currentFile.exists()) {
      throw PdfProcessingException.fileNotFound(
        'Output PDF no longer exists: $currentPath',
      );
    }

    final resolved = await _resolveUniqueFileInDirectory(
      Directory(sessionDirectoryPath),
      desiredName,
    );
    try {
      await currentFile.rename(resolved.path);
    } catch (_) {
      await currentFile.copy(resolved.path);
      await currentFile.delete();
    }
    return resolved;
  }

  /// Splits [pdfPath] sequentially according to [config] into a dedicated
  /// `techhub_pdf_outputs/split_pdf/<session>/` folder.
  ///
  /// Each output part allocates one temporary `PdfDocument`, imports the exact
  /// source pages natively (`assemble()` -> `reloadPages`), writes via a temp
  /// staging file, and disposes the target document immediately before starting
  /// the next part.
  ({
    PdfOperationTask task,
    Future<SplitPdfResultModel?> Function() getSplitOutput,
  })
  startSplit({
    required String pdfPath,
    required String pdfFileName,
    required int totalPages,
    required SplitPdfConfig config,
    String? password,
    void Function(bool isFinalizingPart)? onFinalizingPartChanged,
  }) {
    final opId = 'pdf_split_${DateTime.now().microsecondsSinceEpoch}';
    SplitPdfResultModel? splitOutput;

    final operation = PdfOperationModel(
      operationId: opId,
      type: PdfOperationType.splitPdf,
      inputPaths: [pdfPath],
      outputFileNameHint: config.outputPrefix,
      options: {
        'mode': config.mode.name,
        'fixedPagesPerFile': config.fixedPagesPerFile,
      },
      createdAt: DateTime.now().toUtc(),
    );

    final task = _pdfRepository.startOperation(
      operation: operation,
      validatePdfInputs: true,
      executor: (token, reportProgress) async {
        final plan = config.buildPlan(totalPages);
        if (!plan.isValid || plan.groups.isEmpty) {
          throw PdfProcessingException.processingFailed(
            plan.errorMessage ?? 'Invalid split configuration.',
          );
        }

        final sessionDir = await _createUniqueSessionDirectory(pdfFileName);
        final generatedOutputs = <SplitPdfOutputItem>[];
        PdfDocument? srcDoc;
        var totalOutputBytes = 0;

        try {
          await _initializer();
          srcDoc = await _documentOpener(
            pdfPath,
            password: password,
            useProgressiveLoading: false,
          );
          if (srcDoc.pages.isEmpty) {
            throw PdfProcessingException.corruptedPdf(
              '$pdfFileName contains zero readable pages.',
            );
          }

          final actualPageCount = srcDoc.pages.length;
          final groups = plan.groups;

          for (var i = 0; i < groups.length; i++) {
            token.throwIfCancelled();
            final group = groups[i];
            if (group.pageNumbers.isEmpty) {
              throw PdfProcessingException.processingFailed(
                'Output group ${group.partNumber} has no pages.',
              );
            }

            reportProgress(
              PdfProcessingProgress(
                operationId: opId,
                progress: 0.1 + (0.86 * (i / groups.length)),
                totalSteps: groups.length,
                completedSteps: i,
                status: PdfProcessingStatus.processing,
                statusMessage:
                    'Building part ${i + 1} of ${groups.length} (${group.pageRangeLabel})...',
              ),
            );

            final resolvedTarget = await _resolveUniqueFileInDirectory(
              sessionDir,
              group.suggestedFileName,
            );
            final stagingPath = await _pdfRepository.createOutputPath(
              sourceName: resolvedTarget.fileName,
              operation: PdfOperationType.splitPdf,
              extension: 'tmp',
              temporary: true,
            );

            PdfDocument? targetDoc;
            try {
              targetDoc = await _newDocumentFactory(
                sourceName: resolvedTarget.fileName,
              );

              final pickedPages = <PdfPage>[];
              for (final pageNum in group.pageNumbers) {
                if (pageNum < 1 || pageNum > actualPageCount) {
                  throw PdfProcessingException.processingFailed(
                    'Requested page $pageNum is outside 1–$actualPageCount.',
                  );
                }
                pickedPages.add(srcDoc.pages[pageNum - 1]);
              }

              // Import pages natively preserving vectors, fonts, text, and sizes.
              targetDoc.pages = pickedPages;
              final assembled = await targetDoc.assemble();
              if (!assembled) {
                throw PdfProcessingException.processingFailed(
                  'Unable to assemble pages for ${resolvedTarget.fileName}.',
                );
              }
              await targetDoc.reloadPages(
                pageNumbersToReload: List<int>.generate(
                  pickedPages.length,
                  (idx) => idx + 1,
                  growable: false,
                ),
              );

              token.throwIfCancelled();
              onFinalizingPartChanged?.call(true);
              reportProgress(
                PdfProcessingProgress(
                  operationId: opId,
                  progress: 0.1 + (0.86 * ((i + 0.5) / groups.length)),
                  totalSteps: groups.length,
                  completedSteps: i,
                  status: PdfProcessingStatus.processing,
                  statusMessage:
                      'Writing ${resolvedTarget.fileName} (${group.pageRangeLabel})...',
                ),
              );

              final encodedBytes = await targetDoc.encodePdf(
                incremental: false,
                removeSecurity: false,
              );
              onFinalizingPartChanged?.call(false);

              token.throwIfCancelled();
              if (encodedBytes.isEmpty) {
                throw PdfProcessingException.processingFailed(
                  'PDF encoder returned empty output for ${resolvedTarget.fileName}.',
                );
              }

              final stagingFile = File(stagingPath);
              await stagingFile.writeAsBytes(encodedBytes, flush: true);

              token.throwIfCancelled();
              final finalFile = File(resolvedTarget.path);
              try {
                await stagingFile.rename(finalFile.path);
              } catch (_) {
                await stagingFile.copy(finalFile.path);
                await _pdfFileService.deleteFileIfExists(stagingPath);
              }

              final byteLen = await finalFile.length();
              totalOutputBytes += byteLen;

              generatedOutputs.add(
                SplitPdfOutputItem(
                  partNumber: group.partNumber,
                  filePath: finalFile.path,
                  fileName: resolvedTarget.fileName,
                  fileSizeBytes: byteLen,
                  pageCount: group.pageNumbers.length,
                  pageNumbers: group.pageNumbers,
                  pageRangeSummary: group.pageRangeLabel,
                ),
              );

              reportProgress(
                PdfProcessingProgress(
                  operationId: opId,
                  progress: 0.1 + (0.86 * ((i + 1) / groups.length)),
                  totalSteps: groups.length,
                  completedSteps: i + 1,
                  status: PdfProcessingStatus.processing,
                  statusMessage:
                      'Saved ${resolvedTarget.fileName} (${i + 1}/${groups.length})',
                ),
              );
            } finally {
              onFinalizingPartChanged?.call(false);
              await _pdfFileService.deleteFileIfExists(stagingPath);
              await targetDoc?.dispose();
            }
          }

          splitOutput = SplitPdfResultModel(
            mode: config.mode,
            sourceFileName: pdfFileName,
            sourcePageCount: actualPageCount,
            sessionDirectoryPath: sessionDir.path,
            outputs: List<SplitPdfOutputItem>.unmodifiable(generatedOutputs),
            totalOutputBytes: totalOutputBytes,
            durationMs: 0,
          );

          return PdfProcessingResult.success(
            outputFilePath: sessionDir.path,
            outputFileName: PdfFileUtils.extractFileName(sessionDir.path),
            outputFileSizeBytes: totalOutputBytes,
            outputFilePaths: generatedOutputs
                .map((e) => e.filePath)
                .toList(growable: false),
          );
        } catch (error) {
          await _cleanupIncompleteSession(sessionDir, generatedOutputs);
          rethrow;
        } finally {
          onFinalizingPartChanged?.call(false);
          await srcDoc?.dispose();
        }
      },
    );

    return (task: task, getSplitOutput: () async => splitOutput);
  }

  Future<Directory> _createUniqueSessionDirectory(String pdfFileName) async {
    final outputRoot = await _pdfFileService.getOutputDirectory();
    final splitRoot = Directory(
      '${outputRoot.path}${Platform.pathSeparator}split_pdf',
    );
    if (!await splitRoot.exists()) {
      await splitRoot.create(recursive: true);
    }

    final base = PdfFileUtils.sanitizeBaseName(pdfFileName);
    final ts = DateTime.now().microsecondsSinceEpoch;
    final dir = Directory(
      '${splitRoot.path}${Platform.pathSeparator}${base}_$ts',
    );
    await dir.create(recursive: true);
    return dir;
  }

  Future<({String path, String fileName})> _resolveUniqueFileInDirectory(
    Directory dir,
    String desiredName,
  ) async {
    final base = PdfFileUtils.sanitizeBaseName(desiredName);
    var candidateName = '$base.pdf';
    var candidateFile = File(
      '${dir.path}${Platform.pathSeparator}$candidateName',
    );
    var suffix = 1;
    while (await candidateFile.exists()) {
      candidateName = '${base}_$suffix.pdf';
      candidateFile = File(
        '${dir.path}${Platform.pathSeparator}$candidateName',
      );
      suffix++;
    }
    return (path: candidateFile.path, fileName: candidateName);
  }

  Future<void> _cleanupIncompleteSession(
    Directory sessionDir,
    List<SplitPdfOutputItem> createdOutputs,
  ) async {
    for (final item in createdOutputs) {
      await _pdfFileService.deleteFileIfExists(item.filePath);
    }
    try {
      if (await sessionDir.exists()) {
        await sessionDir.delete(recursive: true);
      }
    } catch (_) {}
  }
}

Future<Uint8List> _runEncodeThumbnailPngInIsolate({
  required Uint8List bgraBytes,
  required int width,
  required int height,
}) {
  return Isolate.run(
    () =>
        _encodeThumbnailPng(bgraBytes: bgraBytes, width: width, height: height),
  );
}

Uint8List _encodeThumbnailPng({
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
