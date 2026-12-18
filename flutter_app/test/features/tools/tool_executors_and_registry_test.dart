import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/features/tools/data/executors/digital_notes_executor.dart';
import 'package:techhub_app/features/tools/data/executors/gst_calculator_executor.dart';
import 'package:techhub_app/features/tools/data/executors/image_compress_executor.dart';
import 'package:techhub_app/features/tools/data/executors/upi_qr_executor.dart';
import 'package:techhub_app/features/tools/data/executors/wifi_qr_executor.dart';
import 'package:techhub_app/features/tools/data/local_history_store.dart';
import 'package:techhub_app/features/tools/data/local_notes_store.dart';
import 'package:techhub_app/features/tools/data/tool_registry.dart';
import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';

CatalogTool _makeTool({
  required String slug,
  ToolExecutionMode mode = ToolExecutionMode.offline,
  bool isActive = true,
}) {
  return CatalogTool(
    id: 'id-$slug',
    categoryId: 'cat-1',
    slug: slug,
    name: slug,
    shortDescription: 'Test tool',
    iconName: 'build',
    executionMode: mode,
    isPremium: false,
    isFeatured: false,
    isActive: isActive,
    minAppVersion: '1.0.0',
    sortOrder: 1,
    configJson: const <String, dynamic>{},
  );
}

void main() {
  group('ToolRegistry capability & guard rules', () {
    late ToolRegistry registry;
    late Directory tempDir;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      tempDir = await Directory.systemTemp.createTemp('techhub_registry_test_');
      registry = ToolRegistry([
        const GstCalculatorExecutor(),
        const UpiQrExecutor(),
        const WifiQrExecutor(),
        DigitalNotesExecutor(SharedPrefsNotesStore(prefs)),
        ImageCompressExecutor(tempDirectoryProvider: () async => tempDir),
      ]);
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('resolves all five approved seeded slugs', () {
      expect(
        registry.supportedSlugs,
        unorderedEquals([
          'gst-calculator',
          'upi-qr-generator',
          'wifi-qr-generator',
          'digital-notes',
          'image-compress',
        ]),
      );

      for (final slug in [
        'gst-calculator',
        'upi-qr-generator',
        'wifi-qr-generator',
        'image-compress',
      ]) {
        final tool = _makeTool(slug: slug, mode: ToolExecutionMode.offline);
        expect(registry.capabilityFor(tool), ToolCapabilityKind.local);
        expect(registry.resolveForTool(tool)?.slug, slug);
        expect(registry.isSupportedLocally(tool), isTrue);
      }

      final notesTool = _makeTool(
        slug: 'digital-notes',
        mode: ToolExecutionMode.hybrid,
      );
      expect(registry.capabilityFor(notesTool), ToolCapabilityKind.hybrid);
      expect(registry.resolveForTool(notesTool)?.slug, 'digital-notes');
    });

    test('rejects unknown slugs and deferred offline catalog tools', () {
      expect(registry.resolveBySlug('unknown-tool'), isNull);

      for (final deferredSlug in [
        'image-to-pdf',
        'pdf-merge',
        'pdf-split',
        'pdf-compress',
        'passport-photo',
      ]) {
        final tool = _makeTool(
          slug: deferredSlug,
          mode: ToolExecutionMode.offline,
        );
        expect(registry.capabilityFor(tool), ToolCapabilityKind.unsupported);
        expect(registry.resolveForTool(tool), isNull);
        expect(registry.isSupportedLocally(tool), isFalse);
      }
    });

    test(
      'prevents backend/online tools from resolving locally even if slug matches',
      () {
        final aiTool = _makeTool(
          slug: 'ai-summarizer',
          mode: ToolExecutionMode.online,
        );
        expect(registry.capabilityFor(aiTool), ToolCapabilityKind.backend);
        expect(registry.resolveForTool(aiTool), isNull);

        final forcedOnlineTool = _makeTool(
          slug: 'gst-calculator',
          mode: ToolExecutionMode.online,
        );
        expect(
          registry.capabilityFor(forcedOnlineTool),
          ToolCapabilityKind.backend,
        );
        expect(registry.resolveForTool(forcedOnlineTool), isNull);
      },
    );
  });

  group('GstCalculatorExecutor', () {
    const executor = GstCalculatorExecutor();

    test('computes exclusive GST and CGST/SGST accurately', () async {
      final result = await executor.execute(
        const GstCalculatorInput(
          amount: 1000,
          ratePercent: 18,
          mode: GstCalculationMode.exclusive,
        ),
      );

      expect(result, isA<ToolExecutionSuccess<GstCalculatorOutput>>());
      final output =
          (result as ToolExecutionSuccess<GstCalculatorOutput>).output;
      expect(output.baseAmount, 1000.0);
      expect(output.gstAmount, 180.0);
      expect(output.cgstAmount, 90.0);
      expect(output.sgstAmount, 90.0);
      expect(output.totalAmount, 1180.0);
    });

    test('extracts inclusive GST cleanly', () async {
      final result = await executor.execute(
        const GstCalculatorInput(
          amount: 1180,
          ratePercent: 18,
          mode: GstCalculationMode.inclusive,
        ),
      );

      final output =
          (result as ToolExecutionSuccess<GstCalculatorOutput>).output;
      expect(output.baseAmount, 1000.0);
      expect(output.gstAmount, 180.0);
      expect(output.totalAmount, 1180.0);
    });

    test('supports 0% tax boundary', () async {
      final result = await executor.execute(
        const GstCalculatorInput(
          amount: 500,
          ratePercent: 0,
          mode: GstCalculationMode.exclusive,
        ),
      );
      final output =
          (result as ToolExecutionSuccess<GstCalculatorOutput>).output;
      expect(output.gstAmount, 0.0);
      expect(output.totalAmount, 500.0);
    });

    test('rejects invalid amount and invalid tax rate', () async {
      final badAmount = await executor.execute(
        const GstCalculatorInput(
          amount: 0,
          ratePercent: 18,
          mode: GstCalculationMode.exclusive,
        ),
      );
      expect(
        (badAmount as ToolExecutionFailure<GstCalculatorOutput>).code,
        ToolValidationCode.invalidAmount,
      );

      final badRate = await executor.execute(
        const GstCalculatorInput(
          amount: 100,
          ratePercent: 101,
          mode: GstCalculationMode.exclusive,
        ),
      );
      expect(
        (badRate as ToolExecutionFailure<GstCalculatorOutput>).code,
        ToolValidationCode.invalidTaxRate,
      );
    });
  });

  group('UpiQrExecutor', () {
    const executor = UpiQrExecutor();

    test(
      'builds valid encoded UPI deep-link URI with optional fields',
      () async {
        final result = await executor.execute(
          const UpiQrInput(
            payeeUpiId: 'merchant.shop@okicici',
            payeeName: 'TechHub Store',
            amount: 250.5,
            note: 'Invoice #42',
          ),
        );

        expect(result, isA<ToolExecutionSuccess<QrPayloadOutput>>());
        final output = (result as ToolExecutionSuccess<QrPayloadOutput>).output;
        final parsed = Uri.parse(output.payload);
        expect(parsed.scheme, 'upi');
        expect(parsed.host, 'pay');
        expect(parsed.queryParameters['pa'], 'merchant.shop@okicici');
        expect(parsed.queryParameters['pn'], 'TechHub Store');
        expect(parsed.queryParameters['cu'], 'INR');
        expect(parsed.queryParameters['am'], '250.50');
        expect(parsed.queryParameters['tn'], 'Invoice #42');
      },
    );

    test('omits amount and note when absent', () async {
      final result = await executor.execute(
        const UpiQrInput(payeeUpiId: 'user@upi', payeeName: 'Alice'),
      );
      final parsed = Uri.parse(
        (result as ToolExecutionSuccess<QrPayloadOutput>).output.payload,
      );
      expect(parsed.queryParameters.containsKey('am'), isFalse);
      expect(parsed.queryParameters.containsKey('tn'), isFalse);
    });

    test('rejects invalid UPI ID, payee name, amount, and long note', () async {
      expect(
        ((await executor.execute(
                  const UpiQrInput(
                    payeeUpiId: 'invalid-upi',
                    payeeName: 'Alice',
                  ),
                ))
                as ToolExecutionFailure<QrPayloadOutput>)
            .code,
        ToolValidationCode.invalidUpiId,
      );

      expect(
        ((await executor.execute(
                  const UpiQrInput(payeeUpiId: 'alice@upi', payeeName: '  '),
                ))
                as ToolExecutionFailure<QrPayloadOutput>)
            .code,
        ToolValidationCode.invalidPayeeName,
      );

      expect(
        ((await executor.execute(
                  const UpiQrInput(
                    payeeUpiId: 'alice@upi',
                    payeeName: 'Alice',
                    amount: -10,
                  ),
                ))
                as ToolExecutionFailure<QrPayloadOutput>)
            .code,
        ToolValidationCode.invalidAmount,
      );

      expect(
        ((await executor.execute(
                  UpiQrInput(
                    payeeUpiId: 'alice@upi',
                    payeeName: 'Alice',
                    note: 'x' * 81,
                  ),
                ))
                as ToolExecutionFailure<QrPayloadOutput>)
            .code,
        ToolValidationCode.invalidTransactionNote,
      );
    });
  });

  group('WifiQrExecutor', () {
    const executor = WifiQrExecutor();

    test('escapes reserved ZXing characters in SSID and password', () async {
      final result = await executor.execute(
        const WifiQrInput(
          ssid: r'Home;Net,1:2"3\',
          password: r'pass;word,1:2"3\',
          security: WifiSecurityType.wpa,
          isHidden: true,
        ),
      );

      final payload =
          (result as ToolExecutionSuccess<QrPayloadOutput>).output.payload;
      expect(
        payload,
        r'WIFI:T:WPA;S:Home\;Net\,1\:2\"3\\;P:pass\;word\,1\:2\"3\\;H:true;;',
      );
    });

    test('formats open network without password field', () async {
      final result = await executor.execute(
        const WifiQrInput(
          ssid: 'GuestWifi',
          password: '',
          security: WifiSecurityType.open,
        ),
      );
      final payload =
          (result as ToolExecutionSuccess<QrPayloadOutput>).output.payload;
      expect(payload, 'WIFI:T:nopass;S:GuestWifi;;');
    });

    test(
      'rejects invalid SSID, missing WPA password, and weak WPA password',
      () async {
        expect(
          ((await executor.execute(
                    const WifiQrInput(
                      ssid: '',
                      password: 'password123',
                      security: WifiSecurityType.wpa,
                    ),
                  ))
                  as ToolExecutionFailure<QrPayloadOutput>)
              .code,
          ToolValidationCode.invalidWifiSsid,
        );

        expect(
          ((await executor.execute(
                    const WifiQrInput(
                      ssid: 'Studio',
                      password: '',
                      security: WifiSecurityType.wpa,
                    ),
                  ))
                  as ToolExecutionFailure<QrPayloadOutput>)
              .code,
          ToolValidationCode.missingWifiPassword,
        );

        expect(
          ((await executor.execute(
                    const WifiQrInput(
                      ssid: 'Studio',
                      password: 'short',
                      security: WifiSecurityType.wpa,
                    ),
                  ))
                  as ToolExecutionFailure<QrPayloadOutput>)
              .code,
          ToolValidationCode.weakWifiPassword,
        );
      },
    );
  });

  group('DigitalNotesExecutor', () {
    late SharedPreferences prefs;
    late DigitalNotesExecutor executor;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      executor = DigitalNotesExecutor(SharedPrefsNotesStore(prefs));
    });

    test('lists, saves, updates, persists, and deletes local notes', () async {
      final initial = await executor.execute(
        const DigitalNotesInput(action: DigitalNoteAction.list),
      );
      expect(
        (initial as ToolExecutionSuccess<DigitalNotesOutput>).output.notes,
        isEmpty,
      );

      final saved = await executor.execute(
        const DigitalNotesInput(
          action: DigitalNoteAction.save,
          title: 'Shopping',
          content: 'Coffee and milk',
        ),
      );
      final savedNote = (saved as ToolExecutionSuccess<DigitalNotesOutput>)
          .output
          .activeNote!;
      expect(savedNote.title, 'Shopping');
      expect(saved.output.notes, hasLength(1));

      // Verify persistence across new executor/store instance
      final secondExecutor = DigitalNotesExecutor(SharedPrefsNotesStore(prefs));
      await secondExecutor.execute(
        DigitalNotesInput(
          action: DigitalNoteAction.save,
          id: savedNote.id,
          title: 'Shopping Updated',
          content: 'Coffee, milk, oats',
        ),
      );
      final afterUpdate = await secondExecutor.execute(
        const DigitalNotesInput(action: DigitalNoteAction.list),
      );
      final notes = (afterUpdate as ToolExecutionSuccess<DigitalNotesOutput>)
          .output
          .notes;
      expect(notes, hasLength(1));
      expect(notes.first.title, 'Shopping Updated');

      final afterDelete = await secondExecutor.execute(
        DigitalNotesInput(action: DigitalNoteAction.delete, id: savedNote.id),
      );
      expect(
        (afterDelete as ToolExecutionSuccess<DigitalNotesOutput>).output.notes,
        isEmpty,
      );
    });

    test('rejects blank note and missing delete id', () async {
      final blank = await executor.execute(
        const DigitalNotesInput(
          action: DigitalNoteAction.save,
          title: '  ',
          content: '   ',
        ),
      );
      expect(
        (blank as ToolExecutionFailure<DigitalNotesOutput>).code,
        ToolValidationCode.invalidNoteInput,
      );

      final missingId = await executor.execute(
        const DigitalNotesInput(action: DigitalNoteAction.delete),
      );
      expect(
        (missingId as ToolExecutionFailure<DigitalNotesOutput>).code,
        ToolValidationCode.invalidNoteInput,
      );
    });
  });

  group('ImageCompressExecutor', () {
    late Directory sourceDir;
    late Directory tempOutDir;
    late ImageCompressExecutor executor;

    setUp(() async {
      sourceDir = await Directory.systemTemp.createTemp('techhub_img_src_');
      tempOutDir = await Directory.systemTemp.createTemp('techhub_img_out_');
      executor = ImageCompressExecutor(
        tempDirectoryProvider: () async => tempOutDir,
      );
    });

    tearDown(() async {
      if (await sourceDir.exists()) {
        await sourceDir.delete(recursive: true);
      }
      if (await tempOutDir.exists()) {
        await tempOutDir.delete(recursive: true);
      }
    });

    test(
      'compresses real PNG to temp dir without altering source file',
      () async {
        final image = img.Image(width: 240, height: 180);
        img.fill(image, color: img.ColorRgb8(36, 59, 128));
        final pngBytes = Uint8List.fromList(img.encodePng(image));

        final sourceFile = File('${sourceDir.path}/sample.png');
        await sourceFile.writeAsBytes(pngBytes, flush: true);

        final result = await executor.execute(
          ImageCompressInput(
            filePath: sourceFile.path,
            fileName: 'sample.png',
            quality: 70,
            maxWidth: 120,
          ),
        );

        expect(result, isA<ToolExecutionSuccess<ImageCompressOutput>>());
        final output =
            (result as ToolExecutionSuccess<ImageCompressOutput>).output;
        expect(output.width, 120);
        expect(output.height, 90);
        expect(output.originalBytes, pngBytes.length);
        expect(output.compressedBytes, greaterThan(0));
        expect(File(output.outputFilePath).existsSync(), isTrue);
        // Original file remains untouched.
        expect(await sourceFile.readAsBytes(), pngBytes);

        await executor.deleteTempOutput(output.outputFilePath);
        expect(File(output.outputFilePath).existsSync(), isFalse);
      },
    );

    test(
      'rejects missing file, unsupported extension, spoofed header, and bad quality',
      () async {
        final missing = await executor.execute(
          ImageCompressInput(
            filePath: '${sourceDir.path}/does_not_exist.jpg',
            fileName: 'does_not_exist.jpg',
          ),
        );
        expect(
          (missing as ToolExecutionFailure<ImageCompressOutput>).code,
          ToolValidationCode.missingFile,
        );

        final txtFile = File('${sourceDir.path}/notes.txt');
        await txtFile.writeAsString('plain text');
        final badExt = await executor.execute(
          ImageCompressInput(filePath: txtFile.path, fileName: 'notes.txt'),
        );
        expect(
          (badExt as ToolExecutionFailure<ImageCompressOutput>).code,
          ToolValidationCode.invalidFileType,
        );

        final spoofedJpg = File('${sourceDir.path}/fake.jpg');
        await spoofedJpg.writeAsString('not-an-image-header');
        final badMagic = await executor.execute(
          ImageCompressInput(filePath: spoofedJpg.path, fileName: 'fake.jpg'),
        );
        expect(
          (badMagic as ToolExecutionFailure<ImageCompressOutput>).code,
          ToolValidationCode.invalidFileType,
        );

        final badQuality = await executor.execute(
          ImageCompressInput(
            filePath: spoofedJpg.path,
            fileName: 'fake.jpg',
            quality: 5,
          ),
        );
        expect(
          (badQuality as ToolExecutionFailure<ImageCompressOutput>).code,
          ToolValidationCode.invalidQuality,
        );
      },
    );
  });

  group('LocalHistoryController', () {
    test('records, deduplicates most recent, persists, and clears', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      expect(container.read(localHistoryControllerProvider), isEmpty);

      await container
          .read(localHistoryControllerProvider.notifier)
          .record(
            slug: 'gst-calculator',
            toolName: 'GST Calculator',
            summary: 'GST 18% • ₹1180.00',
          );
      await container
          .read(localHistoryControllerProvider.notifier)
          .record(
            slug: 'upi-qr-generator',
            toolName: 'UPI QR Generator',
            summary: 'UPI QR generated',
          );
      await container
          .read(localHistoryControllerProvider.notifier)
          .record(
            slug: 'gst-calculator',
            toolName: 'GST Calculator',
            summary: 'GST 12% • ₹1120.00',
          );

      final history = container.read(localHistoryControllerProvider);
      expect(history, hasLength(2));
      expect(history.first.slug, 'gst-calculator');
      expect(history.first.summary, 'GST 12% • ₹1120.00');

      // Verify persistence in a fresh container
      final container2 = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container2.dispose);
      expect(container2.read(localHistoryControllerProvider), hasLength(2));

      await container2.read(localHistoryControllerProvider.notifier).clear();
      expect(container2.read(localHistoryControllerProvider), isEmpty);
    });
  });
}
