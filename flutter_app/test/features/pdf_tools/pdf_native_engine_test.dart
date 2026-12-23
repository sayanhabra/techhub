import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart' as pdf_pkg;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/data/compress_pdf_service.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compress_pdf_config.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compression_preset.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_file_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_metadata_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_processing_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_validation_service.dart';
import 'package:techhub_app/features/pdf_tools/data/repositories/pdf_repository_impl.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/data/merge_pdf_service.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/domain/models/merge_pdf_config.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/data/pdf_to_images_service.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/domain/models/pdf_to_images_config.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/data/split_pdf_service.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_config.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_mode.dart';

Future<File> _buildTextPdf(
  Directory dir,
  String name,
  List<({String text, pdf_pkg.PdfPageFormat format})> pageSpecs,
) async {
  final doc = pw.Document(title: name, author: 'TechHub Suite');
  for (final spec in pageSpecs) {
    doc.addPage(
      pw.Page(
        pageFormat: spec.format,
        build: (_) => pw.Center(child: pw.Text(spec.text)),
      ),
    );
  }
  final f = File('${dir.path}${Platform.pathSeparator}$name');
  await f.writeAsBytes(await doc.save(), flush: true);
  return f;
}

Future<File> _buildPhotoHeavyPdf(Directory dir, String name) async {
  // High-resolution noisy gradient PNG so PDF stores a large raw Flate image.
  final image = img.Image(width: 900, height: 900);
  for (var y = 0; y < 900; y++) {
    for (var x = 0; x < 900; x++) {
      image.setPixelRgb(
        x,
        y,
        (x * 13) % 255,
        (y * 17) % 255,
        ((x + y) * 7) % 255,
      );
    }
  }
  final pngBytes = img.encodePng(image);
  final pdfImage = pw.MemoryImage(pngBytes);

  final doc = pw.Document(title: 'Photo Report', author: 'TechHub Camera');
  doc.addPage(
    pw.Page(
      pageFormat: pdf_pkg.PdfPageFormat.a4,
      build: (_) => pw.Column(
        children: [
          pw.Text('Searchable Caption Text'),
          pw.SizedBox(height: 12),
          pw.Image(pdfImage, width: 300, height: 300),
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
  late DefaultPdfFileService fileService;
  late PdfRepositoryImpl repository;

  setUp(() async {
    rootDir = await Directory.systemTemp.createTemp('techhub_native_pdf_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => rootDir.path,
        );
    await pdfrxFlutterInitialize();
    final tempDir = Directory('${rootDir.path}${Platform.pathSeparator}tmp');
    final outDir = Directory('${rootDir.path}${Platform.pathSeparator}out');
    const validator = DefaultPdfValidationService();
    fileService = DefaultPdfFileService(
      tempDirectoryProvider: () async => tempDir,
      appSupportDirectoryProvider: () async => outDir,
    );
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
  });

  tearDown(() async {
    if (await rootDir.exists()) {
      await rootDir.delete(recursive: true);
    }
  });

  test(
    'Native PDFium: PDF to Images renders real PNG/JPEG/WebP pages cleanly',
    () async {
      final pdfFile = await _buildTextPdf(rootDir, 'render_src.pdf', [
        (text: 'Hello Page One', format: pdf_pkg.PdfPageFormat.a4),
        (text: 'Hello Page Two', format: pdf_pkg.PdfPageFormat.letter),
      ]);

      final service = PdfToImagesService(
        pdfRepository: repository,
        pdfFileService: fileService,
      );

      final bundle = service.startConversion(
        pdfPath: pdfFile.path,
        pdfFileName: 'render_src.pdf',
        selectedPageNumbers: const [2, 1],
        config: const PdfToImagesConfig(
          format: PdfToImagesFormat.png,
          dpiPreset: PdfDpiPreset.dpi72,
          background: PdfPageBackgroundOption.transparent,
        ),
      );
      final res = await bundle.task.result;
      expect(res.isSuccess, isTrue, reason: res.errorMessage);

      final out = await bundle.getConversionOutput();
      expect(out, isNotNull);
      expect(out!.images.length, 2);
      expect(out.images[0].pageNumber, 2);
      expect(out.images[1].pageNumber, 1);
      expect(await File(out.images[0].outputFilePath).exists(), isTrue);
      final decoded = img.decodePng(
        await File(out.images[0].outputFilePath).readAsBytes(),
      );
      expect(decoded, isNotNull);
      expect(decoded!.width, greaterThan(100));
    },
  );

  test(
    'Native PDFium: Merge PDF preserves page order, mixed dimensions, and text',
    () async {
      final docA = await _buildTextPdf(rootDir, 'a.pdf', [
        (text: 'Alpha Page 1', format: pdf_pkg.PdfPageFormat.a4),
      ]);
      final docB = await _buildTextPdf(rootDir, 'b.pdf', [
        (text: 'Beta Page 1', format: pdf_pkg.PdfPageFormat.letter.landscape),
        (text: 'Beta Page 2', format: pdf_pkg.PdfPageFormat.a5),
      ]);

      final service = MergePdfService(
        pdfRepository: repository,
        pdfFileService: fileService,
      );
      final bundle = service.startMerge(
        inputs: [
          MergePdfInput(
            filePath: docA.path,
            fileName: 'a.pdf',
            expectedPageCount: 1,
          ),
          MergePdfInput(
            filePath: docB.path,
            fileName: 'b.pdf',
            expectedPageCount: 2,
          ),
        ],
        config: const MergePdfConfig(outputFileName: 'Combined_Order'),
      );
      final res = await bundle.task.result;
      expect(res.isSuccess, isTrue, reason: res.errorMessage);

      final out = await bundle.getMergeOutput();
      expect(out, isNotNull);
      expect(out!.mergedPageCount, 3);
      expect(out.outputFileName, 'Combined_Order.pdf');

      // Reopen merged PDF via PDFium and verify mixed dimensions & searchable text!
      final merged = await PdfDocument.openFile(out.outputFilePath);
      try {
        expect(merged.pages.length, 3);
        expect(
          merged.pages[0].width.round(),
          pdf_pkg.PdfPageFormat.a4.width.round(),
        );
        expect(
          merged.pages[1].width.round(),
          pdf_pkg.PdfPageFormat.letter.landscape.width.round(),
        );
        expect(
          merged.pages[2].width.round(),
          pdf_pkg.PdfPageFormat.a5.width.round(),
        );

        final t1 = await merged.pages[0].loadText();
        final t3 = await merged.pages[2].loadText();
        expect(t1?.fullText, contains('Alpha Page 1'));
        expect(t3?.fullText, contains('Beta Page 2'));
      } finally {
        await merged.dispose();
      }
    },
  );

  test(
    'Native PDFium: Split PDF produces valid independent PDFs preserving text and order',
    () async {
      final src = await _buildTextPdf(rootDir, 'book.pdf', [
        (text: 'Chapter One', format: pdf_pkg.PdfPageFormat.a4),
        (text: 'Chapter Two', format: pdf_pkg.PdfPageFormat.letter),
        (text: 'Chapter Three', format: pdf_pkg.PdfPageFormat.a4),
        (text: 'Chapter Four', format: pdf_pkg.PdfPageFormat.a4),
      ]);

      final service = SplitPdfService(
        pdfRepository: repository,
        pdfFileService: fileService,
      );
      final bundle = service.startSplit(
        pdfPath: src.path,
        pdfFileName: 'book.pdf',
        totalPages: 4,
        config: const SplitPdfConfig(
          mode: SplitPdfMode.customRanges,
          customRanges: [
            SplitPdfCustomRangeEntry(id: '1', expression: '1,3'),
            SplitPdfCustomRangeEntry(id: '2', expression: '2'),
          ],
          outputPrefix: 'Notes',
        ),
      );
      final res = await bundle.task.result;
      expect(res.isSuccess, isTrue, reason: res.errorMessage);

      final out = await bundle.getSplitOutput();
      expect(out, isNotNull);
      expect(out!.outputs.length, 2);
      expect(out.outputs[0].pageCount, 2);
      expect(out.outputs[1].pageCount, 1);

      final part1 = await PdfDocument.openFile(out.outputs[0].filePath);
      try {
        expect(part1.pages.length, 2);
        expect(
          (await part1.pages[0].loadText())?.fullText,
          contains('Chapter One'),
        );
        expect(
          (await part1.pages[1].loadText())?.fullText,
          contains('Chapter Three'),
        );
      } finally {
        await part1.dispose();
      }

      final part2 = await PdfDocument.openFile(out.outputs[1].filePath);
      try {
        expect(part2.pages.length, 1);
        expect(
          part2.pages[0].width.round(),
          pdf_pkg.PdfPageFormat.letter.width.round(),
        );
        expect(
          (await part2.pages[0].loadText())?.fullText,
          contains('Chapter Two'),
        );
      } finally {
        await part2.dispose();
      }
    },
  );

  test(
    'Native PDFium FFI: Compress PDF downsamples embedded image, shrinks bytes, and keeps searchable text',
    () async {
      final photoPdf = await _buildPhotoHeavyPdf(rootDir, 'scanned_photo.pdf');
      final origBytes = await photoPdf.length();

      final service = CompressPdfService(
        pdfRepository: repository,
        pdfFileService: fileService,
      );
      final bundle = service.startCompression(
        pdfPath: photoPdf.path,
        pdfFileName: 'scanned_photo.pdf',
        config: CompressPdfConfig.fromPreset(
          CompressionPreset.medium,
          outputFileName: 'Compressed_Photo',
        ),
      );
      final res = await bundle.task.result;
      expect(res.isSuccess, isTrue, reason: res.errorMessage);

      final out = await bundle.getCompressionResult();
      expect(out, isNotNull);
      expect(out!.originalSizeBytes, origBytes);
      expect(out.imagesInspectedCount, 1);
      expect(out.imagesOptimizedCount, 1);
      expect(out.compressedSizeBytes, lessThan(origBytes));
      expect(out.reductionPercentage, greaterThan(20.0));
      expect(out.isLargerOrUnchanged, isFalse);

      // Reopen compressed PDF via PDFium and verify text & structure preserved!
      final reopened = await PdfDocument.openFile(out.outputFilePath);
      try {
        expect(reopened.pages.length, 1);
        final text = await reopened.pages[0].loadText();
        expect(text?.fullText, contains('Searchable Caption Text'));
      } finally {
        await reopened.dispose();
      }
    },
  );
}
