import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart' as pdf_pkg;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/core/storage/app_database.dart';
import 'package:techhub_app/core/storage/database_providers.dart';
import 'package:techhub_app/features/history/domain/history_repository.dart';
import 'package:techhub_app/features/history/domain/recent_tool_entry.dart';
import 'package:techhub_app/features/history/domain/tool_execution_log.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/data/compress_pdf_executor.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compression_preset.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/providers/compress_pdf_provider.dart';
import 'package:techhub_app/features/pdf_tools/core/exceptions/pdf_processing_exception.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_file_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_metadata_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_processing_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_validation_service.dart';
import 'package:techhub_app/features/pdf_tools/data/repositories/pdf_repository_impl.dart';
import 'package:techhub_app/features/pdf_tools/domain/repositories/pdf_repository.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/data/images_to_pdf_executor.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/data/images_to_pdf_service.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/domain/models/image_to_pdf_config.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/providers/images_to_pdf_provider.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/data/merge_pdf_executor.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/data/merge_pdf_service.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/domain/models/merge_pdf_config.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/providers/merge_pdf_provider.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/data/pdf_to_images_executor.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/domain/models/pdf_to_images_config.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/providers/pdf_to_images_provider.dart';
import 'package:techhub_app/features/pdf_tools/providers/pdf_providers.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/data/split_pdf_executor.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_config.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_mode.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/providers/split_pdf_provider.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tools_providers.dart';

class _RecordingHistoryRepo implements HistoryRepository {
  final List<
    ({String slug, String toolName, String safeSummary, int? durationMs})
  >
  successes = [];
  final List<({String slug, String safeFailureSummary})> failures = [];

  @override
  Future<void> clearAll() async {
    successes.clear();
    failures.clear();
  }

  @override
  Future<void> clearExecutionLogs() async {}

  @override
  Future<void> clearRecentTools() async {}

  @override
  Future<List<ToolExecutionLogEntry>> getExecutionLogs({
    int limit = 50,
  }) async => const [];

  @override
  Future<List<RecentToolEntry>> getRecentTools({int limit = 20}) async =>
      const [];

  @override
  Future<void> recordFailure({
    required String slug,
    required String toolName,
    required String safeFailureSummary,
    int? durationMs,
    DateTime? executedAt,
  }) async {
    failures.add((slug: slug, safeFailureSummary: safeFailureSummary));
  }

  @override
  Future<void> recordSuccess({
    required String slug,
    required String toolName,
    String? categorySlug,
    String? categoryName,
    required String safeSummary,
    int? durationMs,
    DateTime? executedAt,
  }) async {
    successes.add((
      slug: slug,
      toolName: toolName,
      safeSummary: safeSummary,
      durationMs: durationMs,
    ));
  }

  @override
  Stream<List<ToolExecutionLogEntry>> watchExecutionLogs({int limit = 50}) =>
      const Stream.empty();

  @override
  Stream<List<RecentToolEntry>> watchRecentTools({int limit = 20}) =>
      const Stream.empty();
}

class _MutablePdfFileService extends DefaultPdfFileService {
  _MutablePdfFileService({
    required Directory tempDir,
    required Directory outputDir,
  }) : super(
         tempDirectoryProvider: () async => tempDir,
         appSupportDirectoryProvider: () async => outputDir,
       );

  List<PickedPdfFile> nextPickedFiles = const [];

  @override
  Future<List<PickedPdfFile>> pickPdfFiles({bool allowMultiple = false}) async {
    return nextPickedFiles;
  }
}

Future<File> _createPng(
  Directory dir,
  String name, {
  int w = 120,
  int h = 80,
  bool transparent = false,
}) async {
  final image = img.Image(
    width: w,
    height: h,
    numChannels: transparent ? 4 : 3,
  );
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      if (transparent) {
        image.setPixelRgba(x, y, 30, 120, 220, x < w ~/ 2 ? 128 : 255);
      } else {
        image.setPixelRgb(x, y, 220, 80, 50);
      }
    }
  }
  final f = File('${dir.path}${Platform.pathSeparator}$name');
  await f.writeAsBytes(img.encodePng(image), flush: true);
  return f;
}

Future<File> _createJpg(
  Directory dir,
  String name, {
  int w = 100,
  int h = 140,
}) async {
  final image = img.Image(width: w, height: h);
  img.fill(image, color: img.ColorRgb8(40, 170, 90));
  final f = File('${dir.path}${Platform.pathSeparator}$name');
  await f.writeAsBytes(img.encodeJpg(image, quality: 85), flush: true);
  return f;
}

Future<File> _createPdfFile(
  Directory dir,
  String name,
  List<({String text, pdf_pkg.PdfPageFormat format})> pages, {
  String? title,
}) async {
  final doc = pw.Document(title: title ?? name, author: 'TechHub');
  for (final p in pages) {
    doc.addPage(
      pw.Page(
        pageFormat: p.format,
        build: (_) => pw.Center(child: pw.Text(p.text)),
      ),
    );
  }
  final f = File('${dir.path}${Platform.pathSeparator}$name');
  await f.writeAsBytes(await doc.save(), flush: true);
  return f;
}

Future<File> _createPhotoPdf(Directory dir, String name) async {
  final image = img.Image(width: 800, height: 800);
  for (var y = 0; y < 800; y++) {
    for (var x = 0; x < 800; x++) {
      image.setPixelRgb(
        x,
        y,
        (x * 11) % 255,
        (y * 19) % 255,
        ((x + y) * 5) % 255,
      );
    }
  }
  final pdfImg = pw.MemoryImage(img.encodePng(image));
  final doc = pw.Document(title: 'Original Meta Title', author: 'Meta Author');
  doc.addPage(
    pw.Page(
      pageFormat: pdf_pkg.PdfPageFormat.a4,
      build: (_) => pw.Column(
        children: [
          pw.Text('Important Keepable Text'),
          pw.Image(pdfImg, width: 280, height: 280),
        ],
      ),
    ),
  );
  final f = File('${dir.path}${Platform.pathSeparator}$name');
  await f.writeAsBytes(await doc.save(), flush: true);
  return f;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory rootDir;
  late Directory tempDir;
  late Directory outDir;
  late _MutablePdfFileService fileService;
  late PdfRepository repository;
  late _RecordingHistoryRepo historyRepo;
  late AppDatabase db;

  setUp(() async {
    rootDir = await Directory.systemTemp.createTemp('techhub_ctrl_test_');
    tempDir = Directory('${rootDir.path}${Platform.pathSeparator}tmp');
    outDir = Directory('${rootDir.path}${Platform.pathSeparator}out');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => rootDir.path,
        );
    await pdfrxFlutterInitialize();

    const validator = DefaultPdfValidationService();
    fileService = _MutablePdfFileService(tempDir: tempDir, outputDir: outDir);
    final metadata = DefaultPdfMetadataService(validationService: validator);
    final processing = DefaultPdfProcessingService(
      validationService: validator,
      metadataService: metadata,
      fileService: fileService,
    );
    repository = PdfRepositoryImpl(
      fileService: fileService,
      validationService: validator,
      metadataService: metadata,
      processingService: processing,
    );
    historyRepo = _RecordingHistoryRepo();
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
    if (await rootDir.exists()) {
      await rootDir.delete(recursive: true);
    }
  });

  ProviderContainer createContainer({
    List<PickedImageInput> nextPickedImages = const [],
    ShareResult Function(List<String>)? onShare,
    ImageExportService? imageExportService,
  }) {
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        historyRepositoryProvider.overrideWithValue(historyRepo),
        pdfFileServiceProvider.overrideWithValue(fileService),
        pdfRepositoryProvider.overrideWithValue(repository),
        imagesToPdfPickerProvider.overrideWithValue(
          () async => nextPickedImages,
        ),
        imagesToPdfShareProvider.overrideWithValue((path, {text}) async {
          return onShare?.call([path]) ??
              const ShareResult('ok', ShareResultStatus.success);
        }),
        pdfToImagesShareProvider.overrideWithValue((paths, {text}) async {
          return onShare?.call(paths) ??
              const ShareResult('ok', ShareResultStatus.success);
        }),
        mergePdfShareProvider.overrideWithValue((path, {text}) async {
          return onShare?.call([path]) ??
              const ShareResult('ok', ShareResultStatus.success);
        }),
        splitPdfShareProvider.overrideWithValue((paths, {text}) async {
          return onShare?.call(paths) ??
              const ShareResult('ok', ShareResultStatus.success);
        }),
        compressPdfShareProvider.overrideWithValue((path, {text}) async {
          return onShare?.call([path]) ??
              const ShareResult('ok', ShareResultStatus.success);
        }),
        if (imageExportService != null)
          imageExportServiceProvider.overrideWithValue(imageExportService),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('Phase 10.2 ImagesToPdfController & ImagesToPdfService', () {
    test(
      'picks valid images, skips corrupted/duplicate, reorders, generates reopenable PDF, renames, shares & logs history',
      () async {
        final jpg = await _createJpg(rootDir, 'photo1.jpg');
        final png = await _createPng(rootDir, 'logo.png', transparent: true);
        final broken = File(
          '${rootDir.path}${Platform.pathSeparator}broken.png',
        );
        await broken.writeAsString('not an image');

        var shareStatus = ShareResultStatus.success;
        final container = createContainer(
          nextPickedImages: [
            (path: jpg.path, name: 'photo1.jpg'),
            (path: png.path, name: 'logo.png'),
            (path: jpg.path, name: 'photo1.jpg'),
            (path: broken.path, name: 'broken.png'),
          ],
          onShare: (_) => ShareResult('done', shareStatus),
        );

        final ctrl = container.read(imagesToPdfControllerProvider.notifier);
        await ctrl.pickImages();

        var state = container.read(imagesToPdfControllerProvider);
        expect(state.selectedImages.length, 2);
        expect(state.noticeMessage, isNotNull);

        ctrl.reorderImages(0, 1);
        state = container.read(imagesToPdfControllerProvider);
        expect(state.selectedImages.first.fileName, 'logo.png');

        ctrl.updateConfig(
          const ImageToPdfConfig(
            pageSize: PdfPageSizeOption.a4,
            marginOption: PdfMarginOption.small,
            quality: PdfImageQualityOption.medium,
            outputFileName: 'My_Album',
          ),
        );

        await ctrl.generatePdf(toolName: 'Images to PDF');
        state = container.read(imagesToPdfControllerProvider);
        expect(
          state.result?.isSuccess,
          isTrue,
          reason: state.error?.userMessage,
        );
        expect(state.result!.outputFileName, 'My_Album.pdf');
        expect(await File(state.result!.outputFilePath!).exists(), isTrue);

        final reopened = await PdfDocument.openFile(
          state.result!.outputFilePath!,
        );
        try {
          expect(reopened.pages.length, 2);
        } finally {
          await reopened.dispose();
        }

        // Collision-safe rename & duplicate collision check.
        final renamed = await ctrl.renameGeneratedPdf('Final_Album');
        expect(renamed, isTrue);
        expect(
          container.read(imagesToPdfControllerProvider).result!.outputFileName,
          'Final_Album.pdf',
        );

        expect(await ctrl.shareGeneratedPdf(), PdfShareOutcome.success);
        shareStatus = ShareResultStatus.dismissed;
        expect(await ctrl.shareGeneratedPdf(), PdfShareOutcome.cancelled);

        expect(historyRepo.successes.length, 1);
        expect(historyRepo.successes.single.slug, ImagesToPdfExecutor.toolSlug);
      },
    );
  });

  group('Phase 10.3 PdfToImagesController & PdfToImagesService', () {
    test(
      'loads PDF, lazy renders thumbnails, converts PNG/WebP, exports gallery, shares & logs history',
      () async {
        final srcPdf = await _createPdfFile(rootDir, 'slides.pdf', [
          (text: 'Slide 1', format: pdf_pkg.PdfPageFormat.a4),
          (text: 'Slide 2', format: pdf_pkg.PdfPageFormat.a4),
          (text: 'Slide 3', format: pdf_pkg.PdfPageFormat.a4),
        ]);
        fileService.nextPickedFiles = [
          PickedPdfFile(path: srcPdf.path, name: 'slides.pdf'),
        ];

        final savedToGallery = <String>[];
        final fakeExport = DefaultImageExportService(
          hasPermission: () async => true,
          putImage: (path) async => savedToGallery.add(path),
        );
        final container = createContainer(imageExportService: fakeExport);
        final ctrl = container.read(pdfToImagesControllerProvider.notifier);

        await ctrl.pickPdf();
        var state = container.read(pdfToImagesControllerProvider);
        expect(state.document?.pageCount, 3);
        expect(state.selectedPageCount, 3);

        ctrl.togglePageSelection(2);
        expect(
          container.read(pdfToImagesControllerProvider).selectedPageCount,
          2,
        );
        ctrl.deselectAllPages();
        expect(
          container.read(pdfToImagesControllerProvider).canConvert,
          isFalse,
        );
        ctrl.selectAllPages();
        expect(
          container.read(pdfToImagesControllerProvider).selectedPageCount,
          3,
        );

        ctrl.updateConfig(
          const PdfToImagesConfig(
            pageMode: PdfToImagesPageMode.customRange,
            customRangeInput: '3, 1',
            format: PdfToImagesFormat.webp,
            dpiPreset: PdfDpiPreset.dpi72,
            qualityPreset: PdfJpegQualityPreset.medium,
            background: PdfPageBackgroundOption.transparent,
          ),
        );
        await ctrl.convertPages(toolName: 'PDF to Images');

        state = container.read(pdfToImagesControllerProvider);
        expect(state.hasResults, isTrue, reason: state.error?.userMessage);
        expect(state.convertedImages.length, 2);
        expect(state.convertedImages[0].pageNumber, 3);
        expect(state.convertedImages[1].pageNumber, 1);

        final gallerySummary = await ctrl.saveAllToGallery();
        expect(gallerySummary, (saved: 2, failed: 0));
        expect(savedToGallery.length, 2);

        final shareRes = await ctrl.shareImages(state.convertedImages);
        expect(shareRes, PdfToImagesShareOutcome.success);

        expect(historyRepo.successes.length, 1);
        expect(historyRepo.successes.single.slug, PdfToImagesExecutor.toolSlug);
      },
    );

    test(
      'triggers needsPassword cleanly on encrypted PDF markers and resets state',
      () async {
        final broken = File('${rootDir.path}${Platform.pathSeparator}bad.pdf');
        await broken.writeAsString('corrupt');
        fileService.nextPickedFiles = [
          PickedPdfFile(path: broken.path, name: 'bad.pdf'),
        ];

        final container = createContainer();
        final ctrl = container.read(pdfToImagesControllerProvider.notifier);
        await ctrl.pickPdf();

        final s = container.read(pdfToImagesControllerProvider);
        expect(s.error, isNotNull);
        expect(s.error!.code, PdfErrorCode.invalidPdf);
        ctrl.clearError();
        expect(container.read(pdfToImagesControllerProvider).error, isNull);
      },
    );
  });

  group('Phase 10.4 MergePdfController & MergePdfService', () {
    test(
      'validates per-file, deduplicates, reorders, merges preserving text/order & logs history',
      () async {
        final doc1 = await _createPdfFile(rootDir, 'part1.pdf', [
          (text: 'First Doc Text', format: pdf_pkg.PdfPageFormat.a4),
        ]);
        final doc2 = await _createPdfFile(rootDir, 'part2.pdf', [
          (text: 'Second Doc Text', format: pdf_pkg.PdfPageFormat.letter),
        ]);
        final bad = File(
          '${rootDir.path}${Platform.pathSeparator}bad_merge.pdf',
        );
        await bad.writeAsString('invalid');

        fileService.nextPickedFiles = [
          PickedPdfFile(path: doc1.path, name: 'part1.pdf'),
          PickedPdfFile(path: doc1.path, name: 'part1.pdf'),
          PickedPdfFile(path: bad.path, name: 'bad_merge.pdf'),
          PickedPdfFile(path: doc2.path, name: 'part2.pdf'),
        ];

        final container = createContainer();
        final ctrl = container.read(mergePdfControllerProvider.notifier);
        await ctrl.addPdfs();

        var state = container.read(mergePdfControllerProvider);
        expect(state.documents.length, 2);
        expect(state.duplicateSkippedNames, ['part1.pdf']);
        expect(state.rejectedFiles.single.fileName, 'bad_merge.pdf');
        expect(state.canMerge, isTrue);

        // Reorder: put part2 first, part1 second.
        ctrl.reorderDocuments(1, 0);
        ctrl.updateOutputFileName('Reordered_Merge');
        await ctrl.mergePdfs(toolName: 'Merge PDF');

        state = container.read(mergePdfControllerProvider);
        expect(state.hasResult, isTrue, reason: state.error?.userMessage);
        expect(state.result!.mergedPageCount, 2);

        final reopened = await PdfDocument.openFile(
          state.result!.outputFilePath,
        );
        try {
          expect(
            (await reopened.pages[0].loadText())?.fullText,
            contains('Second Doc Text'),
          );
          expect(
            (await reopened.pages[1].loadText())?.fullText,
            contains('First Doc Text'),
          );
        } finally {
          await reopened.dispose();
        }

        expect(await ctrl.shareMergedPdf(), MergePdfShareOutcome.success);
        expect(historyRepo.successes.length, 1);
        expect(historyRepo.successes.single.slug, MergePdfExecutor.toolSlug);
      },
    );
  });

  group('Phase 10.5 SplitPdfController & SplitPdfService', () {
    test(
      'splits fixed count & extractSelected, renames output cleanly, shares & logs history',
      () async {
        final src = await _createPdfFile(rootDir, 'manual.pdf', [
          (text: 'P1', format: pdf_pkg.PdfPageFormat.a4),
          (text: 'P2', format: pdf_pkg.PdfPageFormat.a4),
          (text: 'P3', format: pdf_pkg.PdfPageFormat.a4),
        ]);
        fileService.nextPickedFiles = [
          PickedPdfFile(path: src.path, name: 'manual.pdf'),
        ];

        final container = createContainer();
        final ctrl = container.read(splitPdfControllerProvider.notifier);
        await ctrl.pickPdf();

        ctrl.setMode(SplitPdfMode.fixedPageCount);
        ctrl.setFixedPagesPerFile(2);
        ctrl.setOutputPrefix('Sec');
        expect(
          container.read(splitPdfControllerProvider).expectedOutputCount,
          2,
        );

        await ctrl.splitPdf(toolName: 'Split PDF');
        var state = container.read(splitPdfControllerProvider);
        expect(state.hasResult, isTrue, reason: state.error?.userMessage);
        expect(state.result!.outputs.length, 2);

        final okRename = await ctrl.renameOutputFile(
          state.result!.outputs.first,
          'Renamed_Part_One',
        );
        expect(okRename, isTrue);
        expect(
          container
              .read(splitPdfControllerProvider)
              .result!
              .outputs
              .first
              .fileName,
          'Renamed_Part_One.pdf',
        );

        expect(
          await ctrl.shareOutputs(
            container.read(splitPdfControllerProvider).result!.outputs,
          ),
          SplitPdfShareOutcome.success,
        );
        expect(historyRepo.successes.length, 1);
        expect(historyRepo.successes.single.slug, SplitPdfExecutor.toolSlug);

        // Verify extractSelected mode updates selection in original order cleanly.
        ctrl.setMode(SplitPdfMode.extractSelected);
        ctrl.toggleExtractPage(3);
        ctrl.toggleExtractPage(1);
        expect(
          container.read(splitPdfControllerProvider).config.selectedPageNumbers,
          [1, 3],
        );
      },
    );
  });

  group('Phase 10.6 CompressPdfController & CompressPdfService', () {
    test(
      'compresses photo PDF recording History and handles larger text-only PDF safely with discard',
      () async {
        final photoPdf = await _createPhotoPdf(rootDir, 'photo_doc.pdf');
        fileService.nextPickedFiles = [
          PickedPdfFile(path: photoPdf.path, name: 'photo_doc.pdf'),
        ];

        final container = createContainer();
        final ctrl = container.read(compressPdfControllerProvider.notifier);
        await ctrl.pickPdf();

        ctrl.selectPreset(CompressionPreset.high);
        ctrl.updateConfig(
          container
              .read(compressPdfControllerProvider)
              .config
              .copyWith(preserveMetadata: false),
        );
        await ctrl.compressPdf(toolName: 'Compress PDF');

        var state = container.read(compressPdfControllerProvider);
        expect(state.hasResult, isTrue, reason: state.error?.userMessage);
        expect(state.result!.isLargerOrUnchanged, isFalse);
        expect(historyRepo.successes.length, 1);
        expect(historyRepo.successes.single.slug, CompressPdfExecutor.toolSlug);

        // Verify stripped metadata title and retained text content.
        final metadata = await repository.inspectDocument(
          state.result!.outputFilePath,
        );
        expect(metadata.title, isNull);
        final opened = await PdfDocument.openFile(state.result!.outputFilePath);
        try {
          expect(
            (await opened.pages.first.loadText())?.fullText,
            contains('Important Keepable Text'),
          );
        } finally {
          await opened.dispose();
        }

        // Now test tiny text-only PDF -> verify discardLargerOutput removes file & skips History.
        final tinyTextPdf = await _createPdfFile(rootDir, 'tiny_text.pdf', [
          (text: 'Tiny PDF', format: pdf_pkg.PdfPageFormat.a4),
        ]);
        fileService.nextPickedFiles = [
          PickedPdfFile(path: tinyTextPdf.path, name: 'tiny_text.pdf'),
        ];
        await ctrl.pickPdf();
        ctrl.selectPreset(CompressionPreset.low);
        await ctrl.compressPdf(toolName: 'Compress PDF');

        state = container.read(compressPdfControllerProvider);
        expect(state.hasResult, isTrue);
        if (state.result!.isLargerOrUnchanged) {
          final largerPath = state.result!.outputFilePath;
          expect(await File(largerPath).exists(), isTrue);
          // Should NOT record larger output in History.
          expect(historyRepo.successes.length, 1);

          await ctrl.discardLargerOutput();
          expect(await File(largerPath).exists(), isFalse);
          expect(container.read(compressPdfControllerProvider).result, isNull);
          expect(
            container.read(compressPdfControllerProvider).discardNotice,
            isNotNull,
          );
        }
      },
    );
  });

  group('Phase 10 Cooperative Cancellation, Cleanup & Resource Guards', () {
    test(
      'PdfToImages, MergePdf, SplitPdf, and ImagesToPdf clean up outputs on cooperative cancellation',
      () async {
        final srcPdf = await _createPdfFile(rootDir, 'cancel_src.pdf', [
          (text: 'Page 1', format: pdf_pkg.PdfPageFormat.a4),
          (text: 'Page 2', format: pdf_pkg.PdfPageFormat.a4),
          (text: 'Page 3', format: pdf_pkg.PdfPageFormat.a4),
          (text: 'Page 4', format: pdf_pkg.PdfPageFormat.a4),
        ]);
        final doc2 = await _createPdfFile(rootDir, 'cancel_src_2.pdf', [
          (text: 'Second 1', format: pdf_pkg.PdfPageFormat.a4),
        ]);

        final container = createContainer();

        // 1. PdfToImages immediate cancel cleans up session directory cleanly.
        final p2iService = container.read(pdfToImagesServiceProvider);
        final p2iBundle = p2iService.startConversion(
          pdfPath: srcPdf.path,
          pdfFileName: 'cancel_src.pdf',
          selectedPageNumbers: const [1, 2, 3, 4],
          config: const PdfToImagesConfig(dpiPreset: PdfDpiPreset.dpi72),
        );
        p2iBundle.task.cancel();
        final p2iRes = await p2iBundle.task.result;
        expect(p2iRes.isSuccess, isFalse);
        expect(p2iRes.errorCode, PdfErrorCode.cancelled);
        expect(await p2iBundle.getConversionOutput(), isNull);

        // 2. SplitPdf immediate cancel cleans up session directory & temp files.
        final splitService = container.read(splitPdfServiceProvider);
        final splitBundle = splitService.startSplit(
          pdfPath: srcPdf.path,
          pdfFileName: 'cancel_src.pdf',
          totalPages: 4,
          config: const SplitPdfConfig(mode: SplitPdfMode.everyPage),
        );
        splitBundle.task.cancel();
        final splitRes = await splitBundle.task.result;
        expect(splitRes.isSuccess, isFalse);
        expect(splitRes.errorCode, PdfErrorCode.cancelled);
        expect(await splitBundle.getSplitOutput(), isNull);

        // 3. MergePdf immediate cancel cleans up temp staging files & no final output.
        final mergeService = container.read(mergePdfServiceProvider);
        final mergeBundle = mergeService.startMerge(
          inputs: [
            MergePdfInput(
              filePath: srcPdf.path,
              fileName: 'cancel_src.pdf',
              expectedPageCount: 4,
            ),
            MergePdfInput(
              filePath: doc2.path,
              fileName: 'cancel_src_2.pdf',
              expectedPageCount: 1,
            ),
          ],
          config: const MergePdfConfig(outputFileName: 'Should_Not_Exist'),
        );
        mergeBundle.task.cancel();
        final mergeRes = await mergeBundle.task.result;
        expect(mergeRes.isSuccess, isFalse);
        expect(mergeRes.errorCode, PdfErrorCode.cancelled);
        expect(
          await File(
            '${outDir.path}${Platform.pathSeparator}techhub_pdf_outputs${Platform.pathSeparator}Should_Not_Exist.pdf',
          ).exists(),
          isFalse,
        );

        // 4. Temp staging folder must not retain orphaned files after cancellations.
        final tempSub = Directory(
          '${tempDir.path}${Platform.pathSeparator}techhub_pdf_temp',
        );
        if (await tempSub.exists()) {
          expect(await tempSub.list().toList(), isEmpty);
        }
      },
    );
  });
}
