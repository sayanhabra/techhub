import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/features/ai_vision_studio/data/vision_export_service.dart';
import 'package:techhub_app/features/ai_vision_studio/data/vision_history_store.dart';
import 'package:techhub_app/features/ai_vision_studio/domain/models/vision_catalog_state.dart';
import 'package:techhub_app/features/ai_vision_studio/domain/models/vision_history_item.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/providers/vision_studio_providers.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/screens/vision_color_palette_screen.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/screens/vision_history_screen.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/screens/vision_social_crop_screen.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/screens/vision_studio_dashboard_screen.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/widgets/vision_image_comparison.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/widgets/vision_receipt_card.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('VisionHistoryItem & VisionRetentionPolicy', () {
    test('sanitizes sensitive metadata keys', () {
      final safe = VisionHistoryItem.sanitizeMetadata({
        'language': 'bn',
        'api_key': 'secret',
        'base64_image': 'AAAA',
        'auth_token': 'tok',
      });
      expect(safe, {'language': 'bn'});
    });

    test('retention policies match privacy rules', () {
      expect(VisionRetentionPolicy.originalUpload.maxAge, Duration.zero);
      expect(VisionRetentionPolicy.originalUpload.persistByDefault, isFalse);
      expect(VisionRetentionPolicy.sensitiveOcr.maxAge, const Duration(days: 7));
      expect(VisionRetentionPolicy.sensitiveOcr.persistByDefault, isFalse);
      expect(VisionRetentionPolicy.textOnly.maxAge, const Duration(days: 90));
      expect(VisionRetentionPolicy.generatedImage.maxAge, const Duration(days: 30));
    });

    test('JSON round-trip preserves Bengali and Hindi Unicode', () {
      final item = VisionHistoryItem(
        id: 'id-1',
        toolId: 'smart_ocr',
        title: 'বাংলা রসিদ / हिंदी रसीद',
        createdAt: DateTime.utc(2026, 12, 26),
        resultType: VisionResultType.ocr,
        status: VisionHistoryStatus.completed,
        ownerUserId: 'user-a',
        textPreview: 'মোট মূল্য ₹১২৫ / कुल राशि ₹125',
      );
      final decoded = VisionHistoryItem.fromJson(item.toJson());
      expect(decoded.title, item.title);
      expect(decoded.textPreview, item.textPreview);
    });
  });

  group('VisionHistoryStore', () {
    test('enforces owner isolation and ref-counted safe file deletion', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = VisionHistoryStore(prefs);

      final tmpDir = await Directory.systemTemp.createTemp('vision_store_test');
      addTearDown(() async {
        if (await tmpDir.exists()) await tmpDir.delete(recursive: true);
      });
      final sharedFile = File('${tmpDir.path}/shared.png')..writeAsBytesSync([1, 2, 3]);

      final item1 = VisionHistoryItem(
        id: '1',
        toolId: 'scene_explainer',
        title: 'First',
        createdAt: DateTime.utc(2026, 12, 26),
        resultType: VisionResultType.analysis,
        status: VisionHistoryStatus.completed,
        ownerUserId: 'user-a',
        thumbnailPath: sharedFile.path,
      );
      final item2 = VisionHistoryItem(
        id: '2',
        toolId: 'alt_text_generator',
        title: 'Second',
        createdAt: DateTime.utc(2026, 12, 26),
        resultType: VisionResultType.analysis,
        status: VisionHistoryStatus.completed,
        ownerUserId: 'user-a',
        thumbnailPath: sharedFile.path,
      );

      await store.upsert('user-a', item1);
      await store.upsert('user-a', item2);
      await store.toggleFavorite('user-a', '1');
      expect(store.load('user-a').singleWhere((i) => i.id == '1').isFavorite, isTrue);

      // Cross-owner write must throw
      expect(() => store.upsert('user-b', item1), throwsStateError);
      expect(store.load('user-b'), isEmpty);

      // Deleting item1 must NOT delete sharedFile because item2 still references it
      await store.deleteItem('user-a', '1');
      expect(await sharedFile.exists(), isTrue);

      // Deleting item2 removes the last reference, so sharedFile IS deleted
      await store.deleteItem('user-a', '2');
      expect(await sharedFile.exists(), isFalse);
    });
  });

  group('VisionExportService', () {
    test('TXT and JSON exports preserve Bengali and Hindi Unicode', () async {
      final item = VisionHistoryItem(
        id: 'exp-1',
        toolId: 'visual_translator',
        title: 'Translation',
        createdAt: DateTime.utc(2026, 12, 26),
        resultType: VisionResultType.translation,
        status: VisionHistoryStatus.completed,
        ownerUserId: 'user-a',
        textPreview: 'নমস্কার · नमस्ते',
      );
      final txt = utf8.decode(
        await buildVisionExportBytes(item, VisionExportFormat.txt),
      );
      final jsonText = utf8.decode(
        await buildVisionExportBytes(item, VisionExportFormat.json),
      );
      expect(txt, contains('নমস্কার'));
      expect(txt, contains('नमस्ते'));
      expect(jsonText, contains('নমস্কার'));
    });
  });

  group('Local Vision Tools', () {
    test('extractDominantColorsFromBytes ignores transparency and finds dominant color', () {
      final canvas = img.Image(width: 20, height: 20, numChannels: 4);
      img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0)); // transparent
      img.fillRect(
        canvas,
        x1: 0,
        y1: 0,
        x2: 9,
        y2: 19,
        color: img.ColorRgba8(20, 100, 220, 255),
      );
      final bytes = img.encodePng(canvas);
      final swatches = extractDominantColorsFromBytes(bytes, maxColors: 4);
      expect(swatches, isNotEmpty);
      expect(swatches.first.b, greaterThan(200));
    });

    test('cropImageToAspectRatio crops 200x100 image to 1:1 square', () {
      final canvas = img.Image(width: 200, height: 100);
      img.fill(canvas, color: img.ColorRgb8(50, 120, 200));
      final bytes = img.encodePng(canvas);
      final croppedBytes = cropImageToAspectRatio(bytes, 1.0);
      final decoded = img.decodeImage(croppedBytes);
      expect(decoded, isNotNull);
      expect(decoded!.width, 100);
      expect(decoded.height, 100);
    });
  });

  group('Vision Studio Widgets', () {
    Future<SharedPreferences> prefsFuture() async {
      SharedPreferences.setMockInitialValues({});
      return SharedPreferences.getInstance();
    }

    for (final locale in const [Locale('en'), Locale('bn'), Locale('hi')]) {
      testWidgets('Dashboard renders cleanly in ${locale.languageCode}', (tester) async {
        final prefs = await prefsFuture();
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              visionRemoteCatalogProvider.overrideWith(
                (_) async => const VisionRemoteCatalog(
                  uploadConstraints: VisionUploadConstraints(),
                  creditsByToolId: {},
                  enabledToolIds: {},
                ),
              ),
            ],
            child: MaterialApp(
              locale: locale,
              theme: ThemeData.dark(useMaterial3: true),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const VisionStudioDashboardScreen(),
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(VisionStudioDashboardScreen), findsOneWidget);
      });
    }

    testWidgets('History screen renders tabs and empty state', (tester) async {
      final prefs = await prefsFuture();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const VisionHistoryScreen(),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(TabBar), findsOneWidget);
      expect(find.text('No saved vision results yet.'), findsOneWidget);
    });

    testWidgets('Receipt card shows warnings and localized labels', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: VisionReceiptCard(
              merchantName: 'Test Store',
              date: '2026-12-26',
              receiptNumber: 'R-100',
              discount: '5.00',
              warnings: ['Total mismatch'],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Date'), findsOneWidget);
      expect(find.text('Receipt #'), findsOneWidget);
      expect(find.text('Discount'), findsOneWidget);
      expect(find.text('Total mismatch'), findsOneWidget);
    });

    testWidgets('Image comparison switches between slider and side-by-side', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: VisionImageComparison(
              originalPath: '/nonexistent/a.png',
              resultPath: '/nonexistent/b.png',
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Slider'), findsOneWidget);
      expect(find.text('Side by Side'), findsOneWidget);
      await tester.tap(find.text('Side by Side'));
      await tester.pump();
      expect(find.byType(VisionImageComparison), findsOneWidget);
    });
  });
}
