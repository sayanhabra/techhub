import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:techhub_app/features/image_tools/converter/domain/models/image_conversion_matrix.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/normalized_crop_rect.dart';
import 'package:techhub_app/features/image_tools/data/services/image_validation_service.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_tools_catalog_manifest.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_validation_config.dart';
import 'package:techhub_app/features/image_tools/passport_photo/domain/models/passport_photo_preset.dart';
import 'package:techhub_app/features/image_tools/passport_photo/domain/models/passport_sheet_config.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_dimension_utils.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_filename_utils.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_format_detector.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_quality_presets.dart';

void main() {
  group('Phase 11 image foundation', () {
    test('detects formats from signatures rather than extensions', () {
      expect(
        ImageFormatDetector.detectFromBytes(
          Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]),
        ),
        ImageFormat.jpeg,
      );
      expect(
        ImageFormatDetector.detectFromBytes(
          Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
        ),
        ImageFormat.png,
      );
      expect(
        ImageFormatDetector.detectFromBytes(
          Uint8List.fromList([
            0x52,
            0x49,
            0x46,
            0x46,
            0,
            0,
            0,
            0,
            0x57,
            0x45,
            0x42,
            0x50,
          ]),
        ),
        ImageFormat.webp,
      );
      expect(
        ImageFormatDetector.detectFromBytes(
          Uint8List.fromList([
            0x42,
            0x4D,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
          ]),
        ),
        ImageFormat.bmp,
      );
      expect(
        ImageFormatDetector.detectFromBytes(
          Uint8List.fromList([
            0,
            0,
            0,
            18,
            0x66,
            0x74,
            0x79,
            0x70,
            0x68,
            0x65,
            0x69,
            0x63,
          ]),
        ),
        ImageFormat.heic,
      );
      expect(
        ImageFormatDetector.detectFromBytes(Uint8List.fromList([1, 2, 3])),
        ImageFormat.unknown,
      );
    });

    test('calculates dimensions, percentages, and aspect ratios safely', () {
      expect(ImageDimensionUtils.aspectRatio(16, 9), closeTo(16 / 9, 0.0001));
      expect(ImageDimensionUtils.formatAspectRatio(1920, 1080), '16:9');
      expect(
        ImageDimensionUtils.areValidDimensions(width: 0, height: 100),
        isFalse,
      );
      expect(
        ImageDimensionUtils.areValidDimensions(width: 100, height: 100),
        isTrue,
      );

      final locked = ImageDimensionUtils.calculateTargetDimensions(
        originalWidth: 1600,
        originalHeight: 900,
        targetWidth: 800,
        maintainAspectRatio: true,
      );
      expect((locked.width, locked.height), (800, 450));

      final unlocked = ImageDimensionUtils.calculateTargetDimensions(
        originalWidth: 1600,
        originalHeight: 900,
        targetWidth: 800,
        targetHeight: 500,
        maintainAspectRatio: false,
      );
      expect((unlocked.width, unlocked.height), (800, 500));

      final scaled = ImageDimensionUtils.scaleByPercentage(
        originalWidth: 400,
        originalHeight: 200,
        percentage: 50,
      );
      expect((scaled.width, scaled.height), (200, 100));
    });

    test(
      'normalizes names and formats and creates deterministic unique names',
      () {
        expect(
          ImageFilenameUtils.extractExtension(r'C:\photos\TEST.JPEG'),
          'jpeg',
        );
        expect(ImageFilenameUtils.normalizeExtension('jpeg'), 'jpg');
        expect(ImageFilenameUtils.normalizeExtension('.HEIF'), 'heic');
        expect(
          ImageFilenameUtils.sanitizeBaseName('bad name?.jpg'),
          'bad_name',
        );

        final timestamp = DateTime.fromMillisecondsSinceEpoch(1700000000000);
        final name = ImageFilenameUtils.buildUniqueOutputFileName(
          sourceFileName: 'holiday photo.jpeg',
          operationTag: 'converted',
          outputFormat: ImageFormat.png,
          timestamp: timestamp,
        );
        expect(name, endsWith('.png'));
        expect(name, contains('holiday_photo_converted_'));
      },
    );

    test('quality presets and conversion matrix reflect supported formats', () {
      expect(
        ImageQualityPreset.balanced.recommendedQualityFor(ImageFormat.jpeg),
        78,
      );
      expect(
        ImageQualityPreset.balanced.recommendedQualityFor(ImageFormat.webp),
        76,
      );
      expect(
        ImageQualityPreset.smallest.recommendedQualityFor(ImageFormat.png),
        35,
      );
      expect(
        ImageConversionMatrix.canConvert(
          source: ImageFormat.png,
          target: ImageFormat.jpeg,
        ),
        isTrue,
      );
      expect(
        ImageConversionMatrix.canConvert(
          source: ImageFormat.heic,
          target: ImageFormat.png,
        ),
        isFalse,
      );
      expect(
        ImageConversionMatrix.supportsLossyQuality(ImageFormat.webp),
        isTrue,
      );
    });

    test('validates crop rectangles and converts normalized crop bounds', () {
      expect(NormalizedCropRect.full.isValid, isTrue);
      expect(
        const NormalizedCropRect(
          left: 0.8,
          top: 0,
          right: 0.2,
          bottom: 1,
        ).isValid,
        isFalse,
      );

      final square = NormalizedCropRect.centeredForAspectRatio(
        imageWidth: 100,
        imageHeight: 50,
        targetRatio: 1,
      );
      expect(square.left, closeTo(0.25, 0.001));
      expect(square.width, closeTo(0.5, 0.001));
      expect(square.height, 1);

      final pixels = const NormalizedCropRect(
        left: 0.25,
        top: 0.25,
        right: 0.75,
        bottom: 0.75,
      ).toPixelRect(imageWidth: 100, imageHeight: 80);
      expect(pixels, (x: 25, y: 20, width: 50, height: 40));
    });

    test('calculates passport DPI dimensions and bounded sheet layouts', () {
      expect(
        PassportPhotoPreset.calculatePixels(
          width: 35,
          height: 45,
          unit: PhysicalUnit.millimeters,
          dpi: 300,
        ),
        (widthPx: 413, heightPx: 531),
      );
      expect(
        PassportPhotoPreset.calculatePixels(
          width: 2,
          height: 2,
          unit: PhysicalUnit.inches,
          dpi: 300,
        ),
        (widthPx: 600, heightPx: 600),
      );

      const sheet = PassportSheetConfig(
        preset: PrintableSheetPreset.a4,
        marginMm: 5,
        spacingMm: 4,
        requestedCopies: 8,
      );
      final layout = sheet.computeLayout(
        photoWidthPx: 413,
        photoHeightPx: 531,
        dpi: 300,
      );
      expect(layout.isValid, isTrue);
      expect(layout.placedCount, lessThanOrEqualTo(layout.maxCapacity));
      expect(layout.sheetWidthPx, greaterThan(layout.photoWidthPx));
      expect(layout.sheetHeightPx, greaterThan(layout.photoHeightPx));
    });

    test('registry manifest has seven unique image tools and valid routes', () {
      expect(ImageToolsCatalogManifest.all, hasLength(7));
      expect(
        ImageToolsCatalogManifest.all.map((entry) => entry.slug).toSet(),
        hasLength(7),
      );
      expect(
        ImageToolsCatalogManifest.all.map((entry) => entry.route).toSet(),
        hasLength(7),
      );
      expect(
        ImageToolsCatalogManifest.bySlug(
          'background-remover',
        )?.availability.isReady,
        isFalse,
      );
      expect(ImageToolsCatalogManifest.availableTools, hasLength(6));
    });
  });

  test(
    'empty and corrupted image files are rejected; fixture images decode',
    () async {
      final temp = await Directory.systemTemp.createTemp('techhub_phase11_');
      addTearDown(() => temp.delete(recursive: true));

      final empty = File('${temp.path}${Platform.pathSeparator}empty.bin');
      await empty.writeAsBytes(const []);
      final corrupt = File('${temp.path}${Platform.pathSeparator}corrupt.png');
      await corrupt.writeAsBytes(const [0x89, 0x50, 0x4E, 0x47, 1, 2, 3]);

      const validation = DefaultImageValidationService();
      final emptyResult = await validation.validateFile(empty.path);
      expect(emptyResult.isValid, isFalse);

      final corruptResult = await validation.validateFile(corrupt.path);
      expect(corruptResult.isValid, isFalse);

      final pngImage = img.Image(width: 20, height: 10);
      final pngBytes = img.encodePng(pngImage);
      final pngFile = File('${temp.path}${Platform.pathSeparator}fixture.png');
      await pngFile.writeAsBytes(pngBytes);
      final pngResult = await validation.validateFile(pngFile.path);
      expect(pngResult.isValid, isTrue);
      expect(pngResult.detectedFormat, ImageFormat.png);

      final pngDecoded = img.decodePng(await pngFile.readAsBytes());
      expect(pngDecoded?.width, 20);
      expect(pngDecoded?.height, 10);

      final jpegBytes = img.encodeJpg(pngImage, quality: 85);
      final jpegFile = File('${temp.path}${Platform.pathSeparator}fixture.jpg');
      await jpegFile.writeAsBytes(jpegBytes);
      final jpegResult = await validation.validateFile(
        jpegFile.path,
        config: const ImageValidationConfig(allowAnimated: false),
      );
      expect(jpegResult.isValid, isTrue);
      expect(jpegResult.detectedFormat, ImageFormat.jpeg);
    },
  );
}
