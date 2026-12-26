import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image/image.dart' as img;
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/app.dart';
import 'package:techhub_app/core/config/app_config.dart';
import 'package:techhub_app/core/localization/locale_controller.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/routing/app_router.dart';
import 'package:techhub_app/core/theme/theme_controller.dart';
import 'package:techhub_app/features/tools/data/executors/image_compress_executor.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tools_providers.dart';
import 'package:techhub_app/features/image_tools/compressor/presentation/providers/image_compressor_provider.dart';
import 'package:techhub_app/features/image_tools/compressor/presentation/screens/image_compressor_screen.dart';
import 'package:techhub_app/features/image_tools/data/datasources/image_local_datasource.dart';
import 'package:techhub_app/features/image_tools/presentation/providers/image_tools_providers.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

import '../../core/network/auth_interceptor_test.dart';

ResponseBody _json(Object body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: const {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Map<String, dynamic> _seededPhase7Catalog() {
  return {
    'categories': [
      {
        'id': 'cat-everyday',
        'slug': 'everyday-tools',
        'name': 'Everyday Tools',
        'description': 'Daily calculators and utilities',
        'icon_name': 'calculate',
        'accent_hex': '#243B80',
        'sort_order': 1,
        'is_active': true,
      },
      {
        'id': 'cat-qr',
        'slug': 'qr-barcode',
        'name': 'QR & Barcode',
        'description': 'Offline QR utilities',
        'icon_name': 'qr_code',
        'accent_hex': '#14B8A6',
        'sort_order': 2,
        'is_active': true,
      },
      {
        'id': 'cat-img',
        'slug': 'image-tools',
        'name': 'Image Tools',
        'description': 'On-device image utilities',
        'icon_name': 'image',
        'accent_hex': '#4263EB',
        'sort_order': 3,
        'is_active': true,
      },
      {
        'id': 'cat-pdf',
        'slug': 'pdf-tools',
        'name': 'PDF Tools',
        'description': 'Document utilities',
        'icon_name': 'picture_as_pdf',
        'accent_hex': '#DC2626',
        'sort_order': 4,
        'is_active': true,
      },
      {
        'id': 'cat-ai',
        'slug': 'ai-utilities',
        'name': 'AI Utilities',
        'description': 'Cloud AI helpers',
        'icon_name': 'auto_awesome',
        'accent_hex': '#F59E0B',
        'sort_order': 5,
        'is_active': true,
      },
    ],
    'tools': [
      {
        'id': 'tool-gst',
        'category_id': 'cat-everyday',
        'slug': 'gst-calculator',
        'name': 'GST Calculator',
        'short_description': 'Compute exclusive and inclusive GST offline.',
        'icon_name': 'calculate',
        'execution_mode': 'offline',
        'is_premium': false,
        'is_featured': true,
        'is_active': true,
        'min_app_version': '1.0.0',
        'sort_order': 1,
        'config_json': <String, dynamic>{},
      },
      {
        'id': 'tool-upi',
        'category_id': 'cat-qr',
        'slug': 'upi-qr-generator',
        'name': 'UPI QR Generator',
        'short_description': 'Create NPCI UPI payment QR codes locally.',
        'icon_name': 'qr_code',
        'execution_mode': 'offline',
        'is_premium': false,
        'is_featured': true,
        'is_active': true,
        'min_app_version': '1.0.0',
        'sort_order': 2,
        'config_json': <String, dynamic>{},
      },
      {
        'id': 'tool-wifi',
        'category_id': 'cat-qr',
        'slug': 'wifi-qr-generator',
        'name': 'Wi-Fi QR Generator',
        'short_description': 'Share Wi-Fi credentials offline with QR.',
        'icon_name': 'wifi',
        'execution_mode': 'offline',
        'is_premium': false,
        'is_featured': false,
        'is_active': true,
        'min_app_version': '1.0.0',
        'sort_order': 3,
        'config_json': <String, dynamic>{},
      },
      {
        'id': 'tool-notes',
        'category_id': 'cat-everyday',
        'slug': 'digital-notes',
        'name': 'Digital Notes',
        'short_description': 'Keep notes offline on your device.',
        'icon_name': 'note',
        'execution_mode': 'hybrid',
        'is_premium': false,
        'is_featured': false,
        'is_active': true,
        'min_app_version': '1.0.0',
        'sort_order': 4,
        'config_json': <String, dynamic>{},
      },
      {
        'id': 'tool-img',
        'category_id': 'cat-img',
        'slug': 'image-compress',
        'name': 'Image Compressor',
        'short_description': 'Compress images privately on your phone.',
        'icon_name': 'compress',
        'execution_mode': 'offline',
        'is_premium': false,
        'is_featured': true,
        'is_active': true,
        'min_app_version': '1.0.0',
        'sort_order': 5,
        'config_json': <String, dynamic>{},
      },
      {
        'id': 'tool-pdf',
        'category_id': 'cat-pdf',
        'slug': 'pdf-merge',
        'name': 'PDF Merge',
        'short_description': 'Merge PDF documents.',
        'icon_name': 'call_merge',
        'execution_mode': 'offline',
        'is_premium': false,
        'is_featured': false,
        'is_active': true,
        'min_app_version': '1.0.0',
        'sort_order': 6,
        'config_json': <String, dynamic>{},
      },
      {
        'id': 'tool-ai',
        'category_id': 'cat-ai',
        'slug': 'ai-summarizer',
        'name': 'AI Summarizer',
        'short_description': 'Summarize text using AI credits.',
        'icon_name': 'auto_awesome',
        'execution_mode': 'online',
        'is_premium': true,
        'is_featured': false,
        'is_active': true,
        'min_app_version': '1.0.0',
        'sort_order': 7,
        'config_json': <String, dynamic>{},
      },
    ],
    'feature_flags': <String, dynamic>{},
    'theme_palette': <String, String>{},
  };
}

/// Helper that boots on `/home` using one bootstrap fetch, then switches
/// [networkEnabled] to `false` so every subsequent HTTP call throws immediately,
/// proving local tools execute completely offline for Guest users.
Future<void> _pumpAppWithCatalog({
  required WidgetTester tester,
  required bool Function() isNetworkEnabled,
  required void Function() onHttpCallWhenOffline,
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  List<dynamic> extraOverrides = const [],
}) async {
  tester.view.physicalSize = const Size(412, 892);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({
    LocaleController.storageKey: locale.languageCode,
    ThemeController.storageKey: themeMode.name,
  });
  final prefs = await SharedPreferences.getInstance();

  final adapter = MockHttpClientAdapter((options, _) async {
    if (!isNetworkEnabled()) {
      onHttpCallWhenOffline();
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'Simulated airplane mode',
      );
    }
    return _json(_seededPhase7Catalog(), 200);
  });

  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        initialLocationProvider.overrideWithValue('/home'),
        appConfigProvider.overrideWithValue(
          const AppConfig(
            environment: AppEnvironment.dev,
            apiBaseUrl: 'http://10.0.2.2:8000/api/v1',
          ),
        ),
        tokenStorageProvider.overrideWithValue(InMemoryTokenStorage()),
        httpClientAdapterOverrideProvider.overrideWithValue(adapter),
        ...extraOverrides,
      ],
      child: const TechHubApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Phase 7 Local Tools Engine — Offline Widget Tests', () {
    testWidgets(
      'GST Calculator executes completely offline, copies to clipboard, resets, and logs Recently Used',
      (WidgetTester tester) async {
        var networkEnabled = true;
        var offlineHttpAttempts = 0;

        String? copiedText;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
              if (call.method == 'Clipboard.setData') {
                copiedText = (call.arguments as Map)['text'] as String?;
              }
              return null;
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.platform, null);
        });

        await _pumpAppWithCatalog(
          tester: tester,
          isNetworkEnabled: () => networkEnabled,
          onHttpCallWhenOffline: () => offlineHttpAttempts++,
        );

        // Disable network completely from here onward.
        networkEnabled = false;

        // Open GST Calculator from Home Featured Tools.
        await tester.tap(find.text('GST Calculator').first);
        await tester.pumpAndSettle();

        expect(find.text('Works Offline'), findsOneWidget);

        // Submitting empty amount displays localized validation error.
        await _tapVisible(tester, find.text('Calculate'));
        expect(find.text('Enter a valid positive amount.'), findsOneWidget);

        // Enter valid amount 1000 with default 18% GST and calculate.
        final textFields = find.byType(TextField);
        await tester.enterText(textFields.first, '1000');
        await _tapVisible(tester, find.text('Calculate'));

        expect(find.text('₹1000.00'), findsOneWidget);
        expect(find.text('₹90.00'), findsNWidgets(2));
        expect(find.text('₹180.00'), findsOneWidget);
        expect(find.text('₹1180.00'), findsOneWidget);

        // Copy result to clipboard.
        await _tapVisible(tester, find.text('Copy'));
        expect(copiedText, contains('₹1180.00'));
        expect(find.text('Copied to clipboard.'), findsOneWidget);

        // Reset clears result.
        await _tapVisible(tester, find.text('Reset'));
        expect(find.text('₹1180.00'), findsNothing);

        // Return to HomeScreen and verify Recently Used recorded and clears cleanly.
        await tester.pageBack();
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('Clear'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.textContaining('GST 18% • ₹1180.00'), findsOneWidget);

        await _tapVisible(tester, find.text('Clear'));
        expect(find.textContaining('GST 18% • ₹1180.00'), findsNothing);
        expect(offlineHttpAttempts, 0);
      },
    );

    testWidgets(
      'UPI QR and Wi-Fi QR workspaces validate and render QrImageView offline',
      (WidgetTester tester) async {
        var networkEnabled = true;
        var offlineHttpAttempts = 0;

        await _pumpAppWithCatalog(
          tester: tester,
          isNetworkEnabled: () => networkEnabled,
          onHttpCallWhenOffline: () => offlineHttpAttempts++,
        );
        networkEnabled = false;

        // Navigate to UPI QR Generator.
        await tester.scrollUntilVisible(
          find.text('UPI QR Generator'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await _tapVisible(tester, find.text('UPI QR Generator').first);

        await _tapVisible(tester, find.text('Generate QR Code'));
        expect(
          find.text('Enter a valid UPI ID (e.g. name@bank).'),
          findsOneWidget,
        );

        final upiFields = find.byType(TextField);
        await tester.enterText(upiFields.at(0), 'shop@sbi');
        await tester.enterText(upiFields.at(1), 'Tea Corner');
        await tester.enterText(upiFields.at(2), '45');
        await _tapVisible(tester, find.text('Generate QR Code'));

        expect(find.byType(QrImageView), findsOneWidget);
        expect(find.textContaining('upi://pay?pa=shop%40sbi'), findsOneWidget);

        await tester.pageBack();
        await tester.pumpAndSettle();

        // Navigate to Wi-Fi QR Generator via Popular Tools section.
        await tester.scrollUntilVisible(
          find.text('Wi-Fi QR Generator'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await _tapVisible(tester, find.text('Wi-Fi QR Generator').first);

        final wifiFields = find.byType(TextField);
        await tester.enterText(wifiFields.at(0), 'OfficeGuest');
        await tester.enterText(wifiFields.at(1), 'secret1234');
        await _tapVisible(tester, find.text('Generate QR Code'));

        expect(find.byType(QrImageView), findsOneWidget);
        expect(
          find.textContaining('WIFI:T:WPA;S:OfficeGuest;P:secret1234;;'),
          findsOneWidget,
        );
        expect(offlineHttpAttempts, 0);
      },
    );

    testWidgets(
      'Digital Notes saves, renders local-only notice, and deletes notes offline',
      (WidgetTester tester) async {
        var networkEnabled = true;
        var offlineHttpAttempts = 0;

        await _pumpAppWithCatalog(
          tester: tester,
          isNetworkEnabled: () => networkEnabled,
          onHttpCallWhenOffline: () => offlineHttpAttempts++,
        );
        networkEnabled = false;

        await tester.scrollUntilVisible(
          find.text('Digital Notes'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await _tapVisible(tester, find.text('Digital Notes').first);

        final notesL10n = AppLocalizations.of(
          tester.element(find.byType(Scaffold).last),
        );
        expect(find.text(notesL10n.notesLocalOnlyNotice), findsOneWidget);
        expect(find.text(notesL10n.notesEmptyTitle), findsOneWidget);

        final noteFields = find.byType(TextField);
        await tester.enterText(noteFields.at(0), 'Packing List');
        await tester.enterText(noteFields.at(1), 'Passport and charger');
        await _tapVisible(tester, find.text(notesL10n.saveNoteAction));

        expect(find.text('Packing List'), findsOneWidget);
        expect(find.text('Passport and charger'), findsOneWidget);

        // Delete the note via its delete icon button and confirm dialog.
        await _tapVisible(
          tester,
          find.byIcon(Icons.delete_outline_rounded).first,
        );
        expect(find.text(notesL10n.deleteNoteConfirmTitle), findsOneWidget);
        await _tapVisible(tester, find.text(notesL10n.deleteAction));
        expect(find.text(notesL10n.notesEmptyTitle), findsOneWidget);
        expect(offlineHttpAttempts, 0);
      },
    );

    testWidgets(
      'Image Compressor picks real file via injected picker, compresses to temp dir, and resets cleanly',
      (WidgetTester tester) async {
        final srcDir = Directory.systemTemp.createTempSync('techhub_ui_src_');
        final outDir = Directory.systemTemp.createTempSync('techhub_ui_out_');
        addTearDown(() {
          if (srcDir.existsSync()) srcDir.deleteSync(recursive: true);
          if (outDir.existsSync()) outDir.deleteSync(recursive: true);
        });

        final image = img.Image(width: 160, height: 120);
        img.fill(image, color: img.ColorRgb8(20, 184, 166));
        final pngBytes = Uint8List.fromList(img.encodePng(image));
        final srcFile = File('${srcDir.path}/photo.png');
        srcFile.writeAsBytesSync(pngBytes, flush: true);

        var networkEnabled = true;
        var offlineHttpAttempts = 0;

        await _pumpAppWithCatalog(
          tester: tester,
          isNetworkEnabled: () => networkEnabled,
          onHttpCallWhenOffline: () => offlineHttpAttempts++,
          extraOverrides: [
            imageCompressExecutorProvider.overrideWithValue(
              ImageCompressExecutor(tempDirectoryProvider: () async => outDir),
            ),
            imageLocalDatasourceProvider.overrideWithValue(
              _StubImageLocalDatasource(
                path: srcFile.path,
                name: 'photo.png',
                tempDirectory: outDir,
              ),
            ),
          ],
        );
        networkEnabled = false;

        await tester.scrollUntilVisible(
          find.text('Image Compressor'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await _tapVisible(tester, find.text('Image Compressor').first);

        await tester.ensureVisible(find.text('Pick image'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Pick image'));
        await tester.pump();
        for (var i = 0; i < 40; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump();
          if (find.text('photo.png').evaluate().isNotEmpty) break;
        }
        expect(find.text('photo.png'), findsWidgets);

        await tester.ensureVisible(find.text('Compress image'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Compress image'));
        await tester.pump();
        final element = tester.element(find.byType(ImageCompressorScreen));
        final container = ProviderScope.containerOf(element);
        for (var i = 0; i < 60; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump();
          final s = container.read(imageCompressorControllerProvider);
          if (!s.isBusy && (s.hasResults || s.errorMessage != null)) {
            break;
          }
        }
        expect(
          container.read(imageCompressorControllerProvider).isBusy,
          isFalse,
          reason: 'ImageCompressorController stayed busy',
        );
        await tester.pumpAndSettle();

        expect(find.text('160 × 120 px'), findsWidgets);
        expect(find.text('Original size'), findsOneWidget);
        expect(find.text('Output size'), findsOneWidget);
        expect(find.text('Save to gallery'), findsOneWidget);
        expect(find.text('Share'), findsOneWidget);
        expect(find.text('Compress another image'), findsOneWidget);
        expect(find.byIcon(Icons.copy_rounded), findsNothing);

        await _tapVisible(tester, find.text('Compress another image'));
        expect(find.text('Original Size'), findsNothing);
        expect(offlineHttpAttempts, 0);
      },
    );

    testWidgets(
      'Image Compressor saves actual compressed image once, handles save failure, and shares compressed file',
      (WidgetTester tester) async {
        final srcDir = Directory.systemTemp.createTempSync('techhub_save_src_');
        final outDir = Directory.systemTemp.createTempSync('techhub_save_out_');
        addTearDown(() {
          if (srcDir.existsSync()) srcDir.deleteSync(recursive: true);
          if (outDir.existsSync()) outDir.deleteSync(recursive: true);
        });

        final image = img.Image(width: 140, height: 100);
        img.fill(image, color: img.ColorRgb8(36, 59, 128));
        final srcFile = File('${srcDir.path}/camera.jpg');
        srcFile.writeAsBytesSync(
          img.encodeJpg(image, quality: 95),
          flush: true,
        );

        final savedPaths = <String>[];
        final sharedPaths = <String>[];
        Completer<ImageSaveResult>? pendingSave;
        ImageSaveResult? nextSaveResult;
        ImageShareResult nextShareResult = const ImageShareSuccess();

        final stubService = _StubImageExportService(
          onSave: (filePath, suggestedName) {
            savedPaths.add(filePath);
            final currentPending = pendingSave;
            if (currentPending != null) {
              return currentPending.future;
            }
            return Future.value(
              nextSaveResult ?? ImageSaveSuccess(savedFileName: suggestedName),
            );
          },
          onShare: (filePath, text) async {
            sharedPaths.add(filePath);
            return nextShareResult;
          },
        );

        await _pumpAppWithCatalog(
          tester: tester,
          isNetworkEnabled: () => true,
          onHttpCallWhenOffline: () {},
          extraOverrides: [
            imageCompressExecutorProvider.overrideWithValue(
              ImageCompressExecutor(tempDirectoryProvider: () async => outDir),
            ),
            imageLocalDatasourceProvider.overrideWithValue(
              _StubImageLocalDatasource(
                path: srcFile.path,
                name: 'camera.jpg',
                tempDirectory: outDir,
              ),
            ),
            imageExportServiceProvider.overrideWithValue(stubService),
          ],
        );

        await tester.scrollUntilVisible(
          find.text('Image Compressor'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await _tapVisible(tester, find.text('Image Compressor').first);
        await tester.ensureVisible(find.text('Pick image'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Pick image'));
        await tester.pump();
        for (var i = 0; i < 40; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump();
          if (find.text('camera.jpg').evaluate().isNotEmpty) break;
        }

        await tester.ensureVisible(find.text('Compress image'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Compress image'));
        await tester.pump();
        final element = tester.element(find.byType(ImageCompressorScreen));
        final container = ProviderScope.containerOf(element);
        for (var i = 0; i < 60; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump();
          final s = container.read(imageCompressorControllerProvider);
          if (!s.isBusy && (s.hasResults || s.errorMessage != null)) {
            break;
          }
        }
        await tester.pumpAndSettle();

        final compressedOutput = container
            .read(imageCompressorControllerProvider)
            .singleResult!
            .outputFile!;
        expect(compressedOutput.filePath, isNot(equals(srcFile.path)));
        expect(compressedOutput.fileName, endsWith('.jpg'));

        // Start a pending save and tap again to prove duplicate save prevention.
        pendingSave = Completer<ImageSaveResult>();
        await tester.ensureVisible(find.text('Save to gallery'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save to gallery'));
        await tester.pump();
        for (var i = 0; i < 20 && savedPaths.isEmpty; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 25)),
          );
          await tester.pump();
        }

        expect(
          container.read(imageCompressorControllerProvider).isExporting,
          isTrue,
        );
        expect(savedPaths, hasLength(1));
        expect(savedPaths.single, compressedOutput.filePath);

        // Second tap while saving is ignored (button disabled + controller guard).
        await tester.tap(find.text('Save to gallery'), warnIfMissed: false);
        await tester.pump();
        expect(savedPaths, hasLength(1));

        pendingSave.complete(
          ImageSaveSuccess(savedFileName: compressedOutput.fileName),
        );
        pendingSave = null;
        await tester.pumpAndSettle();
        expect(
          find.text('Saved to gallery as ${compressedOutput.fileName}.'),
          findsOneWidget,
        );

        // Test save failure feedback.
        nextSaveResult = const ImageSaveFailure(
          type: ImageSaveErrorType.permissionDenied,
        );
        await tester.ensureVisible(find.text('Save to gallery'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save to gallery'));
        await tester.pump();
        for (var i = 0; i < 20; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 25)),
          );
          await tester.pump();
          if (!container.read(imageCompressorControllerProvider).isExporting) {
            break;
          }
        }
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Gallery permission was denied. Enable photo permissions to save images.',
          ),
          findsOneWidget,
        );

        // Test share compressed image & cancellation feedback.
        nextShareResult = const ImageShareCancelled();
        ScaffoldMessenger.of(
          tester.element(find.byType(ImageCompressorScreen)),
        ).clearSnackBars();
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Share'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Share'));
        await tester.pump();
        for (var i = 0; i < 20 && sharedPaths.isEmpty; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 25)),
          );
          await tester.pump();
        }
        expect(sharedPaths, [compressedOutput.filePath]);
        await tester.pumpAndSettle();
        expect(find.text('Share cancelled.'), findsOneWidget);
      },
    );

    testWidgets(
      'Unsupported offline tool and backend tool show honest coming-soon state without execution UI',
      (WidgetTester tester) async {
        var networkEnabled = true;
        await _pumpAppWithCatalog(
          tester: tester,
          isNetworkEnabled: () => networkEnabled,
          onHttpCallWhenOffline: () {},
        );
        networkEnabled = false;

        // Open deferred offline tool (`pdf-merge`).
        await tester.scrollUntilVisible(
          find.text('PDF Merge'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await _tapVisible(tester, find.text('PDF Merge').first);

        final pdfL10n = AppLocalizations.of(
          tester.element(find.byType(Scaffold).last),
        );
        // `pdf-merge` is now implemented (Phase 10.4) instead of coming-soon.
        expect(find.text(pdfL10n.previewNoticeTitle), findsNothing);
        expect(find.text(pdfL10n.calculateAction), findsNothing);

        await tester.pageBack();
        await tester.pumpAndSettle();

        // Open online/backend tool (`ai-summarizer`).
        await tester.scrollUntilVisible(
          find.text('AI Summarizer'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await _tapVisible(tester, find.text('AI Summarizer').first);

        final detailL10n = AppLocalizations.of(
          tester.element(find.byType(Scaffold).last),
        );
        expect(find.text(detailL10n.previewNoticeTitle), findsOneWidget);
        expect(find.text(detailL10n.onlineRequired), findsWidgets);
        expect(find.text(detailL10n.localExecutionReadyBadge), findsNothing);
      },
    );

    testWidgets(
      'Local tools render cleanly in Bengali, Hindi, and Dark Theme',
      (WidgetTester tester) async {
        for (final locale in [const Locale('bn'), const Locale('hi')]) {
          var networkEnabled = true;
          await _pumpAppWithCatalog(
            tester: tester,
            isNetworkEnabled: () => networkEnabled,
            onHttpCallWhenOffline: () {},
            locale: locale,
            themeMode: ThemeMode.dark,
          );
          networkEnabled = false;

          await tester.tap(find.text('GST Calculator').first);
          await tester.pumpAndSettle();

          final context = tester.element(find.byType(Scaffold).last);
          final l10n = AppLocalizations.of(context);
          expect(find.text(l10n.calculateAction), findsOneWidget);
          expect(find.text(l10n.localExecutionReadyBadge), findsOneWidget);
          expect(Theme.of(context).brightness, Brightness.dark);
        }
      },
    );
  });
}

class _StubImageLocalDatasource implements ImageLocalDatasource {
  const _StubImageLocalDatasource({
    required this.path,
    required this.name,
    required this.tempDirectory,
  });

  final String path;
  final String name;
  final Directory tempDirectory;

  @override
  Future<PickedImageSource?> pickSingle({
    List<String>? allowedExtensions,
  }) async {
    return PickedImageSource(path: path, name: name);
  }

  @override
  Future<List<PickedImageSource>> pickMultiple({
    List<String>? allowedExtensions,
  }) async {
    return [PickedImageSource(path: path, name: name)];
  }

  @override
  Future<Directory> getTemporaryRoot() async => tempDirectory;

  @override
  Future<Directory> getDocumentsRoot() async => tempDirectory;
}

class _StubImageExportService implements ImageExportService {
  _StubImageExportService({required this.onSave, required this.onShare});

  final Future<ImageSaveResult> Function(
    String filePath,
    String suggestedFileName,
  )
  onSave;
  final Future<ImageShareResult> Function(String filePath, String? text)
  onShare;

  @override
  Future<ImageSaveResult> saveCompressedImage({
    required String filePath,
    required String suggestedFileName,
  }) => onSave(filePath, suggestedFileName);

  @override
  Future<ImageShareResult> shareCompressedImage({
    required String filePath,
    String? text,
  }) => onShare(filePath, text);
}
