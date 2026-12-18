import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gal/gal.dart';
import 'package:image/image.dart' as img;
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/features/tools/data/executors/image_compress_executor.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tool_execution_controllers.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tools_providers.dart';

Uint8List _encodeTestJpg({int width = 120, int height = 90}) {
  final image = img.Image(width: width, height: height);
  img.fill(image, color: img.ColorRgb8(36, 59, 128));
  return Uint8List.fromList(img.encodeJpg(image, quality: 95));
}

Uint8List _encodeTestPng({int width = 120, int height = 90}) {
  final image = img.Image(width: width, height: height);
  img.fill(image, color: img.ColorRgb8(20, 184, 166));
  return Uint8List.fromList(img.encodePng(image));
}

void main() {
  group('ImageCompressExecutor output formats & extensions', () {
    late Directory srcDir;
    late Directory outDir;
    late ImageCompressExecutor executor;

    setUp(() async {
      srcDir = await Directory.systemTemp.createTemp('techhub_img_src_');
      outDir = await Directory.systemTemp.createTemp('techhub_img_out_');
      executor = ImageCompressExecutor(
        tempDirectoryProvider: () async => outDir,
      );
    });

    tearDown(() async {
      if (await srcDir.exists()) await srcDir.delete(recursive: true);
      if (await outDir.exists()) await outDir.delete(recursive: true);
    });

    test(
      'produces existing compressed JPG file for .jpg/.jpeg inputs with unique filenames',
      () async {
        final srcFile = File('${srcDir.path}/Sample Photo.jpg');
        await srcFile.writeAsBytes(_encodeTestJpg(), flush: true);

        final r1 = await executor.execute(
          ImageCompressInput(
            filePath: srcFile.path,
            fileName: 'Sample Photo.jpg',
            quality: 60,
          ),
        );
        final r2 = await executor.execute(
          ImageCompressInput(
            filePath: srcFile.path,
            fileName: 'Sample Photo.jpg',
            quality: 60,
          ),
        );

        expect(r1, isA<ToolExecutionSuccess<ImageCompressOutput>>());
        expect(r2, isA<ToolExecutionSuccess<ImageCompressOutput>>());
        final out1 = (r1 as ToolExecutionSuccess<ImageCompressOutput>).output;
        final out2 = (r2 as ToolExecutionSuccess<ImageCompressOutput>).output;

        expect(out1.formatLabel, 'JPG');
        expect(out1.outputFileName, endsWith('.jpg'));
        expect(await File(out1.outputFilePath).exists(), isTrue);
        expect(await File(out1.outputFilePath).length(), greaterThan(0));
        expect(out1.outputFileName, isNot(equals(out2.outputFileName)));
      },
    );

    test('produces existing compressed PNG file for .png inputs', () async {
      final srcFile = File('${srcDir.path}/diagram.png');
      await srcFile.writeAsBytes(_encodeTestPng(), flush: true);

      final res = await executor.execute(
        ImageCompressInput(
          filePath: srcFile.path,
          fileName: 'diagram.png',
          quality: 70,
        ),
      );
      expect(res, isA<ToolExecutionSuccess<ImageCompressOutput>>());
      final out = (res as ToolExecutionSuccess<ImageCompressOutput>).output;
      expect(out.formatLabel, 'PNG');
      expect(out.outputFileName, endsWith('.png'));
      expect(await File(out.outputFilePath).exists(), isTrue);
    });
  });

  group('DefaultImageExportService Save & Share', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('techhub_export_svc_');
    });

    tearDown(() async {
      if (await tempDir.exists()) await tempDir.delete(recursive: true);
    });

    test(
      'saves actual compressed bytes preserving extension and cleans up staging file',
      () async {
        final compressedFile = File('${tempDir.path}/photo_compressed_1.jpg');
        final expectedBytes = _encodeTestJpg();
        await compressedFile.writeAsBytes(expectedBytes, flush: true);

        String? capturedPath;
        Uint8List? capturedBytes;
        final service = DefaultImageExportService(
          hasPermission: () async => false,
          requestPermission: () async => true,
          putImage: (path) async {
            capturedPath = path;
            capturedBytes = await File(path).readAsBytes();
          },
        );

        final res = await service.saveCompressedImage(
          filePath: compressedFile.path,
          suggestedFileName: 'photo_compressed_1.jpg',
        );

        expect(res, isA<ImageSaveSuccess>());
        final savedName = (res as ImageSaveSuccess).savedFileName;
        expect(savedName, endsWith('.jpg'));
        expect(capturedPath, isNotNull);
        expect(capturedPath, endsWith(savedName));
        expect(capturedBytes, equals(expectedBytes));
        // Staged temporary export copy was cleaned up, compressed output stays intact.
        expect(await File(capturedPath!).exists(), isFalse);
        expect(await compressedFile.exists(), isTrue);
      },
    );

    test(
      'returns permissionDenied when permission request is declined',
      () async {
        final compressedFile = File('${tempDir.path}/pic.png');
        await compressedFile.writeAsBytes(_encodeTestPng(), flush: true);

        var putCalled = false;
        final service = DefaultImageExportService(
          hasPermission: () async => false,
          requestPermission: () async => false,
          putImage: (_) async => putCalled = true,
        );

        final res = await service.saveCompressedImage(
          filePath: compressedFile.path,
          suggestedFileName: 'pic.png',
        );

        expect(putCalled, isFalse);
        expect(res, isA<ImageSaveFailure>());
        expect(
          (res as ImageSaveFailure).type,
          ImageSaveErrorType.permissionDenied,
        );
      },
    );

    test(
      'returns missingFile when compressed file is absent or empty',
      () async {
        final service = DefaultImageExportService(
          hasPermission: () async => true,
          putImage: (_) async {},
        );

        final missing = await service.saveCompressedImage(
          filePath: '${tempDir.path}/does_not_exist.jpg',
          suggestedFileName: 'does_not_exist.jpg',
        );
        expect(missing, isA<ImageSaveFailure>());
        expect(
          (missing as ImageSaveFailure).type,
          ImageSaveErrorType.missingFile,
        );

        final emptyFile = File('${tempDir.path}/empty.jpg');
        await emptyFile.writeAsBytes(const [], flush: true);
        final emptyRes = await service.saveCompressedImage(
          filePath: emptyFile.path,
          suggestedFileName: 'empty.jpg',
        );
        expect(emptyRes, isA<ImageSaveFailure>());
        expect(
          (emptyRes as ImageSaveFailure).type,
          ImageSaveErrorType.missingFile,
        );
      },
    );

    test('maps GalException variants cleanly', () async {
      final file = File('${tempDir.path}/pic.jpg');
      await file.writeAsBytes(_encodeTestJpg(), flush: true);

      for (final entry in {
        GalExceptionType.permissionDenied: ImageSaveErrorType.permissionDenied,
        GalExceptionType.notEnoughSpace: ImageSaveErrorType.notEnoughSpace,
        GalExceptionType.notSupportedFormat:
            ImageSaveErrorType.unsupportedFormat,
        GalExceptionType.unexpected: ImageSaveErrorType.saveFailed,
      }.entries) {
        final service = DefaultImageExportService(
          hasPermission: () async => true,
          putImage: (_) async => throw GalException(
            type: entry.key,
            platformException: PlatformException(code: entry.key.code),
            stackTrace: StackTrace.current,
          ),
        );

        final res = await service.saveCompressedImage(
          filePath: file.path,
          suggestedFileName: 'pic.jpg',
        );
        expect(res, isA<ImageSaveFailure>());
        expect((res as ImageSaveFailure).type, entry.value);
      }
    });

    test(
      'shareCompressedImage passes compressed file and handles success, cancel, and error',
      () async {
        final file = File('${tempDir.path}/compressed.jpg');
        await file.writeAsBytes(_encodeTestJpg(), flush: true);

        List<XFile>? sharedFiles;
        var statusToReturn = ShareResultStatus.success;
        var shouldThrow = false;

        final service = DefaultImageExportService(
          shareFiles: (files, {text}) async {
            sharedFiles = files;
            if (shouldThrow) throw Exception('OS share error');
            return ShareResult('', statusToReturn);
          },
        );

        final ok = await service.shareCompressedImage(filePath: file.path);
        expect(ok, isA<ImageShareSuccess>());
        expect(sharedFiles, hasLength(1));
        expect(sharedFiles!.single.path, file.path);

        statusToReturn = ShareResultStatus.dismissed;
        final cancelled = await service.shareCompressedImage(
          filePath: file.path,
        );
        expect(cancelled, isA<ImageShareCancelled>());

        shouldThrow = true;
        final failed = await service.shareCompressedImage(filePath: file.path);
        expect(failed, isA<ImageShareFailure>());

        final missing = await service.shareCompressedImage(
          filePath: '${tempDir.path}/missing.jpg',
        );
        expect(missing, isA<ImageShareFailure>());
      },
    );
  });

  group('ImageExportController duplicate-save guard', () {
    test(
      'ignores concurrent duplicate save calls while first save is running',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        final completer = Completer<ImageSaveResult>();
        var saveCalls = 0;

        final service = _FakeExportService(
          onSave: ({required filePath, required suggestedFileName}) {
            saveCalls++;
            return completer.future;
          },
        );

        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            imageExportServiceProvider.overrideWithValue(service),
          ],
        );
        addTearDown(container.dispose);

        const output = ImageCompressOutput(
          outputFilePath: '/tmp/out.jpg',
          outputFileName: 'out.jpg',
          originalBytes: 1000,
          compressedBytes: 300,
          width: 100,
          height: 100,
          formatLabel: 'JPG',
        );

        final notifier = container.read(imageExportControllerProvider.notifier);
        final firstFuture = notifier.saveToDevice(output);
        expect(container.read(imageExportControllerProvider).isSaving, isTrue);

        final duplicate = await notifier.saveToDevice(output);
        expect(duplicate, isNull);
        expect(saveCalls, 1);

        completer.complete(const ImageSaveSuccess(savedFileName: 'out_1.jpg'));
        final firstResult = await firstFuture;
        expect(firstResult, isA<ImageSaveSuccess>());
        expect(container.read(imageExportControllerProvider).isSaving, isFalse);
        expect(
          container.read(imageExportControllerProvider).savedFileName,
          'out_1.jpg',
        );
      },
    );
  });
}

class _FakeExportService implements ImageExportService {
  _FakeExportService({required this.onSave});

  final Future<ImageSaveResult> Function({
    required String filePath,
    required String suggestedFileName,
  })
  onSave;

  @override
  Future<ImageSaveResult> saveCompressedImage({
    required String filePath,
    required String suggestedFileName,
  }) => onSave(filePath: filePath, suggestedFileName: suggestedFileName);

  @override
  Future<ImageShareResult> shareCompressedImage({
    required String filePath,
    String? text,
  }) async => const ImageShareSuccess();
}
