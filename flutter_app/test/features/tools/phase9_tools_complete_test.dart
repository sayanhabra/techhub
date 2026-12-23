import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image/image.dart' as img;
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/core/localization/locale_controller.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/storage/app_database.dart';
import 'package:techhub_app/core/storage/database_providers.dart';
import 'package:techhub_app/core/theme/app_theme.dart';
import 'package:techhub_app/features/history/data/safe_history_sanitizer.dart';
import 'package:techhub_app/features/notes/data/drift_notes_repository.dart';
import 'package:techhub_app/features/notes/data/note_metadata_store.dart';
import 'package:techhub_app/features/notes/domain/note_metadata.dart';
import 'package:techhub_app/features/tools/data/executors/digital_notes_executor.dart';
import 'package:techhub_app/features/tools/data/executors/gst_calculator_executor.dart';
import 'package:techhub_app/features/tools/data/executors/image_compress_executor.dart';
import 'package:techhub_app/features/tools/data/executors/upi_qr_executor.dart';
import 'package:techhub_app/features/tools/data/executors/wifi_qr_executor.dart';
import 'package:techhub_app/features/tools/data/local_notes_store.dart';
import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tool_execution_controllers.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tools_providers.dart';
import 'package:techhub_app/features/tools/presentation/utils/note_formatting_helper.dart';
import 'package:techhub_app/features/tools/presentation/widgets/digital_notes_workspace.dart';
import 'package:techhub_app/features/tools/presentation/widgets/gst_calculator_workspace.dart';
import 'package:techhub_app/features/tools/presentation/widgets/upi_qr_workspace.dart';
import 'package:techhub_app/features/tools/presentation/widgets/wifi_qr_workspace.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

Widget _wrapWorkspace(
  Widget child, {
  required SharedPreferences prefs,
  AppDatabase? db,
  List<dynamic> overrides = const [],
}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      if (db != null) appDatabaseProvider.overrideWithValue(db),
      ...overrides,
    ],
    child: MaterialApp(
      theme: AppTheme.light(const Locale('en')),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: LocaleController.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Phase 9 — Digital Notes formatting, sorting, autosave & persistence', () {
    test(
      'NoteFormattingHelper handles inline wrapping, headings, lists & undo/redo',
      () {
        const base = TextEditingValue(
          text: 'Buy groceries',
          selection: TextSelection(baseOffset: 4, extentOffset: 13),
        );
        final bolded = NoteFormattingHelper.toggleInlineMarker(
          base,
          prefix: '**',
          suffix: '**',
        );
        expect(bolded.text, 'Buy **groceries**');

        // Toggling again unwraps cleanly
        final unbolded = NoteFormattingHelper.toggleInlineMarker(
          bolded,
          prefix: '**',
          suffix: '**',
        );
        expect(unbolded.text, 'Buy groceries');

        final headed = NoteFormattingHelper.cycleHeading(unbolded);
        expect(headed.text, '# Buy groceries');

        final bulleted = NoteFormattingHelper.toggleBulletList(
          const TextEditingValue(
            text: 'One\nTwo',
            selection: TextSelection(baseOffset: 0, extentOffset: 7),
          ),
        );
        expect(bulleted.text, '- One\n- Two');

        final numbered = NoteFormattingHelper.toggleNumberedList(bulleted);
        expect(numbered.text, '1. One\n2. Two');

        final blocks = parseFormattedNoteBlocks(
          '# Heading\n- Bullet **strong** and <u>under</u>\n1. First *em*',
        );
        expect(blocks, hasLength(3));
        expect(blocks[0].kind, NoteBlockKind.heading1);
        expect(blocks[1].kind, NoteBlockKind.bullet);
        expect(blocks[2].kind, NoteBlockKind.numbered);

        final history = NoteEditHistory();
        history.reset(const NoteEditSnapshot(title: '', content: ''));
        history.record(const NoteEditSnapshot(title: 'A', content: 'v1'));
        history.record(const NoteEditSnapshot(title: 'A', content: 'v2'));
        expect(history.canUndo, isTrue);
        expect(history.undo()?.content, 'v1');
        expect(history.canRedo, isTrue);
        expect(history.redo()?.content, 'v2');
      },
    );

    test(
      'DigitalNotesExecutor supports sorting, favorites, categories, tags & persistence',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final db = AppDatabase.inMemory();
        addTearDown(db.close);

        final repo = DriftNotesRepository(db: db);
        final metaStore = NoteMetadataStore(prefs: prefs);
        final executor = DigitalNotesExecutor(
          DriftLocalNotesStore(repo),
          notesRepository: repo,
          metadataStore: metaStore,
        );

        final r1 = await executor.execute(
          const DigitalNotesInput(
            action: DigitalNoteAction.save,
            title: 'Zebra Plan',
            content: '# Agenda\n- Item **one**',
            category: NoteCategories.work,
            tags: ['project', 'q4'],
            isFavorite: true,
          ),
        );
        final note1 =
            (r1 as ToolExecutionSuccess<DigitalNotesOutput>).output.activeNote!;

        await Future<void>.delayed(const Duration(milliseconds: 5));
        await executor.execute(
          const DigitalNotesInput(
            action: DigitalNoteAction.save,
            title: 'Alpha Idea',
            content: 'Brainstorm *notes*',
            category: NoteCategories.ideas,
            tags: ['spark'],
          ),
        );

        // Search by tag matches Zebra Plan cleanly
        final byTag = await executor.execute(
          const DigitalNotesInput(action: DigitalNoteAction.list, query: 'q4'),
        );
        expect(
          (byTag as ToolExecutionSuccess<DigitalNotesOutput>)
              .output
              .notes
              .single
              .title,
          'Zebra Plan',
        );

        // Filter favorites
        final favs = await executor.execute(
          const DigitalNotesInput(
            action: DigitalNoteAction.list,
            filterMode: NoteFilterMode.favorites,
          ),
        );
        expect(
          (favs as ToolExecutionSuccess<DigitalNotesOutput>)
              .output
              .notes
              .single
              .id,
          note1.id,
        );

        // Sort alphabetically by title
        final sortedTitle = await executor.execute(
          const DigitalNotesInput(
            action: DigitalNoteAction.list,
            sortOrder: NoteSortOrder.titleAsc,
          ),
        );
        final listTitles =
            (sortedTitle as ToolExecutionSuccess<DigitalNotesOutput>)
                .output
                .notes
                .map((n) => n.title)
                .toList();
        expect(listTitles, ['Alpha Idea', 'Zebra Plan']);

        // Reopen metadata & Drift to verify formatting + tags + favorite persist
        final reopenedExecutor = DigitalNotesExecutor(
          DriftLocalNotesStore(repo),
          notesRepository: repo,
          metadataStore: NoteMetadataStore(prefs: prefs),
        );
        final reopened = await reopenedExecutor.execute(
          const DigitalNotesInput(action: DigitalNoteAction.list),
        );
        final persistedZebra =
            (reopened as ToolExecutionSuccess<DigitalNotesOutput>).output.notes
                .firstWhere((n) => n.id == note1.id);
        expect(persistedZebra.content, '# Agenda\n- Item **one**');
        expect(persistedZebra.category, NoteCategories.work);
        expect(persistedZebra.tags, ['project', 'q4']);
        expect(persistedZebra.isFavorite, isTrue);
      },
    );

    testWidgets(
      'DigitalNotesWorkspace debounced autosave persists draft without duplicating note',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final db = AppDatabase.inMemory();
        addTearDown(db.close);

        await tester.pumpWidget(
          _wrapWorkspace(
            const DigitalNotesWorkspace(toolName: 'Digital Notes'),
            prefs: prefs,
            db: db,
          ),
        );
        await tester.pumpAndSettle();

        final fields = find.byType(TextField);
        await tester.enterText(fields.at(0), 'Meeting Notes');
        await tester.enterText(fields.at(1), 'Discuss Q1 roadmap');
        await tester.pump();
        expect(find.text('Unsaved changes'), findsOneWidget);

        // Trigger debounced autosave after 1200ms
        await tester.pump(const Duration(milliseconds: 1300));
        await tester.pumpAndSettle();

        expect(find.text('Saved locally'), findsOneWidget);
        expect(find.text('Meeting Notes'), findsWidgets);

        // Updating content again edits the same note rather than creating a second copy
        await tester.enterText(fields.at(1), 'Discuss Q1 & Q2 roadmap');
        await tester.pump(const Duration(milliseconds: 1300));
        await tester.pumpAndSettle();

        final allRows = await db.select(db.localNotes).get();
        expect(allRows, hasLength(1));
        expect(allRows.single.content, 'Discuss Q1 & Q2 roadmap');
      },
    );
  });

  group('Phase 9 — GST Calculator precision, modes & workspace', () {
    const executor = GstCalculatorExecutor();

    test('computes IGST inter-state and reverse GST cleanly', () async {
      final interRes = await executor.execute(
        const GstCalculatorInput(
          amount: 2000,
          ratePercent: 18,
          mode: GstCalculationMode.exclusive,
          supplyType: GstSupplyType.interState,
        ),
      );
      final inter =
          (interRes as ToolExecutionSuccess<GstCalculatorOutput>).output;
      expect(inter.cgstAmount, 0);
      expect(inter.sgstAmount, 0);
      expect(inter.igstAmount, 360);
      expect(inter.totalAmount, 2360);

      final revRes = await executor.execute(
        const GstCalculatorInput(
          amount: 1180,
          ratePercent: 18,
          mode: GstCalculationMode.reverse,
        ),
      );
      final rev = (revRes as ToolExecutionSuccess<GstCalculatorOutput>).output;
      expect(rev.baseAmount, 1000);
      expect(rev.gstAmount, 180);
      expect(rev.cgstAmount, 90);
      expect(rev.sgstAmount, 90);
    });

    test(
      'avoids binary floating-point drift and supports rounding modes & custom precision',
      () async {
        final exact = await executor.execute(
          const GstCalculatorInput(
            amount: 19.99,
            ratePercent: 12.5,
            amountText: '19.99',
            rateText: '12.5',
            mode: GstCalculationMode.exclusive,
            decimalPlaces: 4,
          ),
        );
        final out = (exact as ToolExecutionSuccess<GstCalculatorOutput>).output;
        // 19.99 * 0.125 = 2.49875 -> 4 decimals halfUp = 2.4988
        expect(out.gstAmount, 2.4988);
        expect(out.totalAmount, 22.4888);

        final nearest = await executor.execute(
          const GstCalculatorInput(
            amount: 100.40,
            ratePercent: 18,
            amountText: '100.40',
            rateText: '18',
            mode: GstCalculationMode.exclusive,
            roundingMode: GstRoundingMode.nearestRupee,
          ),
        );
        final nearestOut =
            (nearest as ToolExecutionSuccess<GstCalculatorOutput>).output;
        // 100.40 + 18.07 = 118.47 -> nearest rupee = 118.0
        expect(nearestOut.totalAmount, 118.0);
      },
    );

    testWidgets('GstCalculatorWorkspace switches IGST & Reverse GST cleanly', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        _wrapWorkspace(
          const GstCalculatorWorkspace(toolName: 'GST Calculator'),
          prefs: prefs,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('IGST (Inter-State)'));
      await tester.tap(find.text('Reverse GST'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), '1180');
      await tester.tap(find.text('Calculate'));
      await tester.pumpAndSettle();

      expect(find.text('₹1000.00'), findsOneWidget);
      expect(find.text('₹180.00'), findsNWidgets(2));
      expect(find.text('Recent Calculations'), findsOneWidget);
    });
  });

  group('Phase 9 — UPI QR & Wi-Fi QR enhancements', () {
    test(
      'UpiQrExecutor encodes transaction reference and validates format',
      () async {
        const exec = UpiQrExecutor();
        final ok = await exec.execute(
          const UpiQrInput(
            payeeUpiId: 'store@okaxis',
            payeeName: 'Tech Store',
            amount: 499.5,
            note: 'Cable & Charger',
            transactionRef: 'INV-2026-01',
          ),
        );
        final payload =
            (ok as ToolExecutionSuccess<QrPayloadOutput>).output.payload;
        final uri = Uri.parse(payload);
        expect(uri.queryParameters['tr'], 'INV-2026-01');
        expect(uri.queryParameters['tn'], 'Cable & Charger');

        final badRef = await exec.execute(
          const UpiQrInput(
            payeeUpiId: 'store@okaxis',
            payeeName: 'Tech Store',
            transactionRef: 'bad ref with spaces!',
          ),
        );
        expect(
          (badRef as ToolExecutionFailure<QrPayloadOutput>).code,
          ToolValidationCode.invalidTransactionRef,
        );
      },
    );

    test('SafeHistorySanitizer strips Wi-Fi credentials and notes bodies', () {
      expect(
        SafeHistorySanitizer.sanitizeSuccessSummary(
          slug: WifiQrExecutor.toolSlug,
          rawSummary: 'SSID=SecretNet PASS=hunter22 (WPA)',
        ),
        'Wi-Fi QR generated (WPA)',
      );
      expect(
        SafeHistorySanitizer.sanitizeSuccessSummary(
          slug: UpiQrExecutor.toolSlug,
          rawSummary: 'pa=alice@upi&am=500',
        ),
        'UPI QR generated',
      );
    });

    testWidgets(
      'UpiQrWorkspace and WifiQrWorkspace render QR & high-contrast advanced options',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(
          _wrapWorkspace(
            const UpiQrWorkspace(toolName: 'UPI QR Generator'),
            prefs: prefs,
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField).at(0), 'shop@sbi');
        await tester.enterText(find.byType(TextField).at(1), 'Tea Shop');
        await tester.tap(find.text('Generate QR Code'));
        await tester.pumpAndSettle();

        expect(find.byType(QrImageView), findsOneWidget);
        expect(find.text('Save QR PNG'), findsOneWidget);
        expect(find.text('Share QR'), findsOneWidget);

        await tester.pumpWidget(
          _wrapWorkspace(
            const WifiQrWorkspace(toolName: 'Wi-Fi QR Generator'),
            prefs: prefs,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('WEP'));
        await tester.pumpAndSettle();
        expect(find.textContaining('WEP is a legacy protocol'), findsOneWidget);
        await tester.enterText(find.byType(TextField).at(0), 'LabNet');
        await tester.enterText(find.byType(TextField).at(1), '12345');
        await tester.tap(find.text('Generate QR Code'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('WIFI:T:WEP;S:LabNet;P:12345;;'),
          findsOneWidget,
        );
      },
    );
  });

  group('Phase 9 — Image Compressor formats, alpha, target KB, EXIF & batch', () {
    late Directory srcDir;
    late Directory outDir;
    late ImageCompressExecutor executor;

    setUp(() async {
      srcDir = await Directory.systemTemp.createTemp('techhub_p9_src_');
      outDir = await Directory.systemTemp.createTemp('techhub_p9_out_');
      executor = ImageCompressExecutor(
        tempDirectoryProvider: () async => outDir,
      );
    });

    tearDown(() async {
      if (await srcDir.exists()) await srcDir.delete(recursive: true);
      if (await outDir.exists()) await outDir.delete(recursive: true);
    });

    test(
      'converts transparent PNG to WebP preserving alpha, and warns when flattening to JPG',
      () async {
        final transparentImg = img.Image(
          width: 120,
          height: 80,
          numChannels: 4,
        );
        img.fill(transparentImg, color: img.ColorRgba8(20, 184, 166, 128));
        final pngFile = File('${srcDir.path}/logo.png');
        await pngFile.writeAsBytes(img.encodePng(transparentImg), flush: true);

        // WebP conversion preserves alpha channel
        final webpRes = await executor.execute(
          ImageCompressInput(
            filePath: pngFile.path,
            fileName: 'logo.png',
            outputFormat: ImageOutputFormat.webp,
            quality: 75,
            resizeMode: ImageResizeMode.percentage,
            scalePercent: 50,
          ),
        );
        expect(webpRes, isA<ToolExecutionSuccess<ImageCompressOutput>>());
        final webpOut =
            (webpRes as ToolExecutionSuccess<ImageCompressOutput>).output;
        expect(webpOut.formatLabel, 'WEBP');
        expect(webpOut.outputFileName, endsWith('.webp'));
        expect(webpOut.width, 60);
        expect(webpOut.height, 40);
        expect(webpOut.alphaPreserved, isTrue);

        // JPG conversion flattens transparency cleanly with explanation
        final jpgRes = await executor.execute(
          ImageCompressInput(
            filePath: pngFile.path,
            fileName: 'logo.png',
            outputFormat: ImageOutputFormat.jpg,
            quality: 80,
            resizeMode: ImageResizeMode.original,
          ),
        );
        final jpgOut =
            (jpgRes as ToolExecutionSuccess<ImageCompressOutput>).output;
        expect(jpgOut.formatLabel, 'JPG');
        expect(jpgOut.alphaPreserved, isFalse);
        expect(jpgOut.note, contains('white background'));
      },
    );

    test(
      'supports custom dimensions with aspect lock and target KB binary search',
      () async {
        final noise = img.Image(width: 600, height: 400);
        for (var y = 0; y < noise.height; y++) {
          for (var x = 0; x < noise.width; x++) {
            noise.setPixelRgb(
              x,
              y,
              (x * 7) % 256,
              (y * 11) % 256,
              (x + y) % 256,
            );
          }
        }
        final jpgFile = File('${srcDir.path}/photo.jpg');
        await jpgFile.writeAsBytes(
          img.encodeJpg(noise, quality: 95),
          flush: true,
        );

        final res = await executor.execute(
          ImageCompressInput(
            filePath: jpgFile.path,
            fileName: 'photo.jpg',
            resizeMode: ImageResizeMode.customDimensions,
            targetWidth: 300,
            targetHeight: 300,
            maintainAspectRatio: true,
            targetSizeKb: 25,
          ),
        );
        final out = (res as ToolExecutionSuccess<ImageCompressOutput>).output;
        // 600x400 locked inside 300x300 box -> 300x200
        expect(out.width, 300);
        expect(out.height, 200);
        expect(out.compressedBytes, lessThanOrEqualTo(25 * 1024));
        expect(out.targetSizeReached, isTrue);
      },
    );

    test(
      'ImageBatchController continues processing valid files when one fails and supports Save All',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final validImg = img.Image(width: 100, height: 100);
        img.fill(validImg, color: img.ColorRgb8(36, 59, 128));
        final validFile = File('${srcDir.path}/ok.jpg');
        await validFile.writeAsBytes(img.encodeJpg(validImg), flush: true);
        final invalidFile = File('${srcDir.path}/broken.jpg');
        await invalidFile.writeAsString('corrupted-bytes');

        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            imageCompressExecutorProvider.overrideWithValue(executor),
          ],
        );
        addTearDown(container.dispose);

        await container
            .read(imageBatchControllerProvider.notifier)
            .compressBatch(
              toolName: 'Image Compressor',
              items: [
                ImageCompressInput(
                  filePath: validFile.path,
                  fileName: 'ok.jpg',
                  resizeMode: ImageResizeMode.original,
                ),
                ImageCompressInput(
                  filePath: invalidFile.path,
                  fileName: 'broken.jpg',
                  resizeMode: ImageResizeMode.original,
                ),
              ],
            );

        final batch = container.read(imageBatchControllerProvider);
        expect(batch.isRunning, isFalse);
        expect(batch.completedCount, 2);
        expect(batch.results, hasLength(2));
        expect(batch.results[0].isSuccess, isTrue);
        expect(batch.results[1].isSuccess, isFalse);
        expect(batch.results[1].errorCode, ToolValidationCode.invalidFileType);

        final savedTempPath = batch.results[0].output!.outputFilePath;
        expect(File(savedTempPath).existsSync(), isTrue);
        await container.read(imageBatchControllerProvider.notifier).reset();
        expect(File(savedTempPath).existsSync(), isFalse);
      },
    );
  });
}
