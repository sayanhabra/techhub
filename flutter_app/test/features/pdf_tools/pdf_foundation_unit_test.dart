import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compress_pdf_config.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compress_pdf_result_model.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compression_preset.dart';
import 'package:techhub_app/features/pdf_tools/core/enums/pdf_operation_type.dart';
import 'package:techhub_app/features/pdf_tools/core/exceptions/pdf_processing_exception.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_file_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_validation_service.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/domain/models/image_to_pdf_config.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/domain/models/pdf_to_images_config.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_config.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_mode.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_file_utils.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_page_range_utils.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_size_utils.dart';

Future<File> _writeValidPdf(Directory dir, String name, {int pages = 2}) async {
  final doc = pw.Document(title: 'Test Document', author: 'TechHub QA');
  for (var i = 0; i < pages; i++) {
    doc.addPage(
      pw.Page(build: (_) => pw.Center(child: pw.Text('Page ${i + 1}'))),
    );
  }
  final bytes = await doc.save();
  final file = File('${dir.path}${Platform.pathSeparator}$name');
  await file.writeAsBytes(bytes, flush: true);
  return file;
}

void main() {
  late Directory rootTemp;

  setUp(() async {
    rootTemp = await Directory.systemTemp.createTemp('techhub_pdf_unit_');
  });

  tearDown(() async {
    if (await rootTemp.exists()) {
      await rootTemp.delete(recursive: true);
    }
  });

  group('Phase 10.1 PDF Validation & Binary Probing', () {
    const validator = DefaultPdfValidationService(
      maxFileSizeBytes: 1024 * 1024,
    );

    test(
      'accepts a valid PDF and extracts header, EOF, and metadata',
      () async {
        final file = await _writeValidPdf(rootTemp, 'sample.pdf', pages: 3);
        final report = await validator.validateFile(file.path);

        expect(report.fileName, 'sample.pdf');
        expect(report.fileSizeBytes, greaterThan(100));
        expect(report.probe.hasValidHeader, isTrue);
        expect(report.probe.hasEofMarker, isTrue);
        expect(report.probe.pdfVersion, isNotNull);
      },
    );

    test('rejects empty path and missing files', () async {
      await expectLater(
        validator.validateFile('   '),
        throwsA(
          isA<PdfProcessingException>().having(
            (e) => e.code,
            'code',
            PdfErrorCode.fileNotFound,
          ),
        ),
      );

      await expectLater(
        validator.validateFile(
          '${rootTemp.path}${Platform.pathSeparator}missing.pdf',
        ),
        throwsA(
          isA<PdfProcessingException>().having(
            (e) => e.code,
            'code',
            PdfErrorCode.fileNotFound,
          ),
        ),
      );
    });

    test('rejects non-pdf extension', () async {
      final txt = File('${rootTemp.path}${Platform.pathSeparator}notes.txt');
      await txt.writeAsString('%PDF-1.4\n%%EOF');

      await expectLater(
        validator.validateFile(txt.path),
        throwsA(
          isA<PdfProcessingException>().having(
            (e) => e.code,
            'code',
            PdfErrorCode.unsupportedFormat,
          ),
        ),
      );
    });

    test('rejects empty 0-byte PDF', () async {
      final empty = File('${rootTemp.path}${Platform.pathSeparator}empty.pdf');
      await empty.create();

      await expectLater(
        validator.validateFile(empty.path),
        throwsA(
          isA<PdfProcessingException>().having(
            (e) => e.code,
            'code',
            PdfErrorCode.corruptedPdf,
          ),
        ),
      );
    });

    test('rejects file without %PDF- signature', () async {
      final fake = File('${rootTemp.path}${Platform.pathSeparator}fake.pdf');
      await fake.writeAsBytes(List<int>.filled(100, 65));

      await expectLater(
        validator.validateFile(fake.path),
        throwsA(
          isA<PdfProcessingException>().having(
            (e) => e.code,
            'code',
            PdfErrorCode.invalidPdf,
          ),
        ),
      );
    });

    test('rejects truncated small PDF missing %%EOF trailer', () async {
      final truncated = File(
        '${rootTemp.path}${Platform.pathSeparator}truncated.pdf',
      );
      await truncated.writeAsString('%PDF-1.7\n1 0 obj\n<< /Type /Catalog >>');

      await expectLater(
        validator.validateFile(truncated.path),
        throwsA(
          isA<PdfProcessingException>().having(
            (e) => e.code,
            'code',
            PdfErrorCode.corruptedPdf,
          ),
        ),
      );
    });

    test('rejects files exceeding configured size limit', () async {
      const tinyLimit = DefaultPdfValidationService(maxFileSizeBytes: 64);
      final file = await _writeValidPdf(rootTemp, 'large.pdf', pages: 1);

      await expectLater(
        tinyLimit.validateFile(file.path),
        throwsA(
          isA<PdfProcessingException>().having(
            (e) => e.code,
            'code',
            PdfErrorCode.unsupportedFormat,
          ),
        ),
      );
    });

    test(
      'detects /Encrypt marker and decodes PDF dates with timezone/apostrophe',
      () async {
        final enc = File('${rootTemp.path}${Platform.pathSeparator}locked.pdf');
        await enc.writeAsString(
          '%PDF-1.6\n1 0 obj\n<< /Encrypt 2 0 R >>\n%%EOF',
        );
        final report = await validator.validateFile(enc.path);
        expect(report.probe.isEncrypted, isTrue);

        final parsed = PdfFileUtils.decodePdfDate("D:20261223154510+05'30'");
        expect(parsed, DateTime.utc(2026, 12, 23, 10, 15, 10));
        expect(PdfFileUtils.decodePdfDate('invalid'), isNull);
      },
    );
  });

  group('Phase 10.3 & 10.5 Page Range Utilities', () {
    test(
      'PdfPageRangeUtils.parseStrict parses valid expressions in user order',
      () {
        expect(PdfPageRangeUtils.parseStrict('1-3', 10).pageNumbers, [1, 2, 3]);
        expect(PdfPageRangeUtils.parseStrict('1,3,5', 10).pageNumbers, [
          1,
          3,
          5,
        ]);
        expect(PdfPageRangeUtils.parseStrict('2-6,9,12-14', 15).pageNumbers, [
          2,
          3,
          4,
          5,
          6,
          9,
          12,
          13,
          14,
        ]);
      },
    );

    test(
      'PdfPageRangeUtils.parseStrict rejects invalid syntax, bounds, and duplicates',
      () {
        expect(PdfPageRangeUtils.parseStrict('', 10).isValid, isFalse);
        expect(PdfPageRangeUtils.parseStrict('abc', 10).isValid, isFalse);
        expect(PdfPageRangeUtils.parseStrict('1,,3', 10).isValid, isFalse);
        expect(PdfPageRangeUtils.parseStrict('1-2-3', 10).isValid, isFalse);
        expect(PdfPageRangeUtils.parseStrict('5-2', 10).isValid, isFalse);
        expect(PdfPageRangeUtils.parseStrict('0', 10).isValid, isFalse);
        expect(PdfPageRangeUtils.parseStrict('-1', 10).isValid, isFalse);
        expect(PdfPageRangeUtils.parseStrict('11', 10).isValid, isFalse);
        expect(PdfPageRangeUtils.parseStrict('1-3, 2', 10).isValid, isFalse);
      },
    );

    test(
      'evaluateCustomGroups detects cross-group overlaps and omitted gap pages',
      () {
        final overlap = PdfPageRangeUtils.evaluateCustomGroups(const [
          '1-5',
          '4-8',
        ], 10);
        expect(overlap.isValid, isFalse);
        expect(overlap.overlappingPages, [4, 5]);

        final gapped = PdfPageRangeUtils.evaluateCustomGroups(const [
          '1-3',
          '7-8',
        ], 10);
        expect(gapped.isValid, isTrue);
        expect(gapped.gapPages, [4, 5, 6, 9, 10]);
        expect(
          PdfPageRangeUtils.formatPageSummary(gapped.gapPages),
          '4–6, 9–10',
        );
      },
    );

    test(
      'PdfPageRangeParser (Phase 10.3) validates bounds and deduplicates cleanly',
      () {
        final ok = PdfPageRangeParser.parse('3, 1-3, 5', 6);
        expect(ok.isValid, isTrue);
        expect(ok.pageNumbers, [3, 1, 2, 5]);

        expect(PdfPageRangeParser.parse('6-2', 10).isValid, isFalse);
        expect(PdfPageRangeParser.parse('11', 10).isValid, isFalse);
      },
    );
  });

  group('Phase 10.2–10.6 Configuration & Split Planning', () {
    test('ImageToPdfConfig clamps custom margins cleanly', () {
      const cfg = ImageToPdfConfig(
        marginOption: PdfMarginOption.custom,
        customMarginPt: 120,
      );
      expect(cfg.effectiveMarginPt, 72);
    });

    test(
      'PdfToImagesConfig disables transparency on JPEG and computes DPI pixels',
      () {
        const jpg = PdfToImagesConfig(
          format: PdfToImagesFormat.jpeg,
          background: PdfPageBackgroundOption.transparent,
          dpiPreset: PdfDpiPreset.dpi150,
        );
        expect(jpg.supportsTransparency, isFalse);
        expect(jpg.effectiveBackground, PdfPageBackgroundOption.white);
        expect(jpg.usesLossyQuality, isTrue);
        expect(jpg.expectedPixelSize(72, 144), (width: 150, height: 300));

        const png = PdfToImagesConfig(format: PdfToImagesFormat.png);
        expect(png.supportsTransparency, isTrue);
        expect(png.usesLossyQuality, isFalse);
      },
    );

    test('SplitPdfConfig.buildPlan handles all 4 modes accurately', () {
      const every = SplitPdfConfig(mode: SplitPdfMode.everyPage);
      final everyPlan = every.buildPlan(3);
      expect(everyPlan.isValid, isTrue);
      expect(everyPlan.groups.map((g) => g.suggestedFileName), [
        'Page_001.pdf',
        'Page_002.pdf',
        'Page_003.pdf',
      ]);

      const fixed = SplitPdfConfig(
        mode: SplitPdfMode.fixedPageCount,
        fixedPagesPerFile: 4,
        outputPrefix: 'Book',
      );
      final fixedPlan = fixed.buildPlan(10);
      expect(fixedPlan.isValid, isTrue);
      expect(fixedPlan.groups.length, 3);
      expect(fixedPlan.groups[0].pageNumbers, [1, 2, 3, 4]);
      expect(fixedPlan.groups[2].pageNumbers, [9, 10]);

      const invalidFixed = SplitPdfConfig(
        mode: SplitPdfMode.fixedPageCount,
        fixedPagesPerFile: 12,
      );
      expect(invalidFixed.buildPlan(10).isValid, isFalse);

      const extract = SplitPdfConfig(
        mode: SplitPdfMode.extractSelected,
        selectedPageNumbers: [5, 1, 3, 3, 99],
      );
      final extractPlan = extract.buildPlan(10);
      expect(extractPlan.isValid, isTrue);
      expect(extractPlan.groups.single.pageNumbers, [1, 3, 5]);
    });

    test('CompressPdfConfig.fromPreset applies preset DPI/JPEG defaults', () {
      final low = CompressPdfConfig.fromPreset(CompressionPreset.low);
      final med = CompressPdfConfig.fromPreset(CompressionPreset.medium);
      final high = CompressPdfConfig.fromPreset(CompressionPreset.high);

      expect(low.targetDpi, PdfCompressDpiPreset.dpi300);
      expect(low.jpegQuality, PdfCompressJpegQuality.high);
      expect(med.targetDpi, PdfCompressDpiPreset.dpi150);
      expect(med.jpegQuality, PdfCompressJpegQuality.medium);
      expect(high.targetDpi, PdfCompressDpiPreset.dpi96);
      expect(high.jpegQuality, PdfCompressJpegQuality.low);
    });
  });

  group('Phase 10.1 File Management & 10.6 Compression Calculations', () {
    test(
      'DefaultPdfFileService avoids filename collisions and cleans temp cache',
      () async {
        final tempBase = Directory(
          '${rootTemp.path}${Platform.pathSeparator}temp',
        );
        final outBase = Directory(
          '${rootTemp.path}${Platform.pathSeparator}out',
        );
        final service = DefaultPdfFileService(
          tempDirectoryProvider: () async => tempBase,
          appSupportDirectoryProvider: () async => outBase,
        );

        final path1 = await service.createUniqueOutputPath(
          sourceName: 'my doc.pdf',
          operation: PdfOperationType.mergePdf,
        );
        final path2 = await service.createUniqueOutputPath(
          sourceName: 'my doc.pdf',
          operation: PdfOperationType.mergePdf,
        );
        expect(path1, isNot(path2));

        final tmpPath = await service.createUniqueOutputPath(
          sourceName: 'stage.pdf',
          operation: PdfOperationType.splitPdf,
          temporary: true,
        );
        await File(tmpPath).writeAsString('staging');
        expect(await File(tmpPath).exists(), isTrue);

        await service.clearWorkingTempCache();
        expect(await File(tmpPath).exists(), isFalse);
      },
    );

    test(
      'CompressPdfResultModel calculates savings, zero reduction, and negative growth',
      () {
        const saved = CompressPdfResultModel(
          outputFilePath: '/tmp/out.pdf',
          outputFileName: 'out.pdf',
          outputDirectoryPath: '/tmp',
          sourceFileName: 'in.pdf',
          originalSizeBytes: 1000,
          compressedSizeBytes: 400,
          imagesInspectedCount: 2,
          imagesOptimizedCount: 2,
          transparentImagesSkipped: 0,
          preset: CompressionPreset.medium,
          durationMs: 120,
        );
        expect(saved.savingsBytes, 600);
        expect(saved.reductionPercentage, closeTo(60.0, 0.001));
        expect(saved.isLargerOrUnchanged, isFalse);

        const equal = CompressPdfResultModel(
          outputFilePath: '/tmp/out.pdf',
          outputFileName: 'out.pdf',
          outputDirectoryPath: '/tmp',
          sourceFileName: 'in.pdf',
          originalSizeBytes: 1000,
          compressedSizeBytes: 1000,
          imagesInspectedCount: 0,
          imagesOptimizedCount: 0,
          transparentImagesSkipped: 0,
          preset: CompressionPreset.low,
          durationMs: 50,
        );
        expect(equal.savingsBytes, 0);
        expect(equal.reductionPercentage, 0.0);
        expect(equal.isLargerOrUnchanged, isTrue);
        expect(equal.isStrictlyLarger, isFalse);

        const larger = CompressPdfResultModel(
          outputFilePath: '/tmp/out.pdf',
          outputFileName: 'out.pdf',
          outputDirectoryPath: '/tmp',
          sourceFileName: 'in.pdf',
          originalSizeBytes: 1000,
          compressedSizeBytes: 1250,
          imagesInspectedCount: 1,
          imagesOptimizedCount: 0,
          transparentImagesSkipped: 0,
          preset: CompressionPreset.high,
          durationMs: 90,
        );
        expect(larger.savingsBytes, -250);
        expect(larger.reductionPercentage, closeTo(-25.0, 0.001));
        expect(larger.isLargerOrUnchanged, isTrue);
        expect(larger.isStrictlyLarger, isTrue);

        expect(PdfSizeUtils.formatBytes(-5), '0 B');
        expect(PdfSizeUtils.formatBytes(512), '512 B');
        expect(PdfSizeUtils.formatBytes(2048), '2.0 KB');
        expect(PdfSizeUtils.formatBytes(2 * 1024 * 1024), '2.00 MB');
      },
    );
  });
}
