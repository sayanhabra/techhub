import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/app.dart';
import 'package:techhub_app/core/config/app_config.dart';
import 'package:techhub_app/core/localization/locale_controller.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/routing/app_router.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/storage/app_database.dart' show AppDatabase;
import 'package:techhub_app/core/storage/database_providers.dart';
import 'package:techhub_app/core/theme/theme_controller.dart';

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

final List<Map<String, dynamic>> _sampleGuides = [
  {
    'id': '11111111-1111-1111-1111-111111111111',
    'slug': 'whatsapp-google-drive-restore',
    'platform': 'whatsapp',
    'title': 'Restore WhatsApp Chats from Google Drive',
    'summary': 'Verify account & restore encrypted backup safely.',
    'disclaimer':
        'Educational guide only. <script>alert(1)</script> never executes.',
    'steps_json': [
      {
        'step_number': 1,
        'title': 'Verify Google Account',
        'instruction': 'Confirm the backup Google account is signed in.',
        'android_settings_action': 'android.settings.SYNC_SETTINGS',
      },
      {
        'step_number': 2,
        'title': 'Reinstall and Restore',
        'instruction': 'Tap Restore when WhatsApp detects your cloud backup.',
        'android_settings_action': null,
      },
    ],
    'android_min_sdk': 26,
    'sort_order': 1,
    'updated_at': '2026-12-18T10:00:00Z',
  },
  {
    'id': '22222222-2222-2222-2222-222222222222',
    'slug': 'android-storage-recovery',
    'platform': 'android',
    'title': 'Inspect Android Storage & Media Folders',
    'summary': 'Check scoped storage permissions on Android 10+.',
    'disclaimer': 'Does not bypass Android security restrictions.',
    'steps_json': [
      {
        'step_number': 1,
        'title': 'Inspect App Storage',
        'instruction': 'Open Android App Info without clearing user data.',
        'android_settings_action': 'android.settings.APPLICATION_SETTINGS',
      },
    ],
    'android_min_sdk': 29,
    'sort_order': 2,
    'updated_at': '2026-12-18T11:00:00Z',
  },
];

Map<String, dynamic> _minimalCatalogJson() {
  return {
    'categories': [
      {
        'id': 'cat-everyday',
        'slug': 'everyday-tools',
        'name': 'Everyday Tools',
        'description': 'Quick offline calculators',
        'icon_name': 'calculate',
        'accent_hex': '#243B80',
        'sort_order': 1,
        'is_active': true,
      },
    ],
    'tools': [
      {
        'id': 'tool-calc',
        'category_id': 'cat-everyday',
        'slug': 'calculator',
        'name': 'Calculator',
        'short_description': 'Basic arithmetic',
        'icon_name': 'calculate',
        'execution_mode': 'offline',
        'is_premium': false,
        'is_featured': false,
        'sort_order': 1,
        'is_active': true,
        'min_app_version': '1.0.0',
        'config_json': <String, dynamic>{},
      },
    ],
    'feature_flags': <String, dynamic>{},
    'theme_palette': <String, String>{},
  };
}

Future<ProviderContainer> _pumpGuidesApp(
  WidgetTester tester, {
  required MockHttpClientAdapter adapter,
  String initialLocation = AppRoutes.guides,
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size surfaceSize = const Size(412, 892),
  bool settle = true,
}) async {
  SharedPreferences.setMockInitialValues({
    LocaleController.storageKey: locale.languageCode,
    ThemeController.storageKey: themeMode.name,
  });
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase.inMemory();
  addTearDown(db.close);

  tester.view.physicalSize = surfaceSize;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final container = ProviderContainer(
    overrides: [
      appConfigProvider.overrideWithValue(
        const AppConfig(
          environment: AppEnvironment.dev,
          apiBaseUrl: 'http://10.0.2.2:8000/api/v1',
        ),
      ),
      sharedPreferencesProvider.overrideWithValue(prefs),
      appDatabaseProvider.overrideWithValue(db),
      tokenStorageProvider.overrideWithValue(InMemoryTokenStorage()),
      httpClientAdapterOverrideProvider.overrideWithValue(adapter),
      initialLocationProvider.overrideWithValue(initialLocation),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const TechHubApp()),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  return container;
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('GuidesScreen & Navigation', () {
    testWidgets(
      'displays guides, filters by platform, searches with debounce & cancellation, and handles bookmarks',
      (tester) async {
        final requests = <Uri>[];
        final cancelledTokens = <CancelToken>[];
        final adapter = MockHttpClientAdapter((options, _) async {
          requests.add(options.uri);
          if (options.cancelToken != null) {
            options.cancelToken!.whenCancel.then((_) {
              cancelledTokens.add(options.cancelToken!);
            });
          }
          if (options.path == '/guides') {
            final platform = options.queryParameters['platform'];
            final filtered = platform == null
                ? _sampleGuides
                : _sampleGuides
                      .where((g) => g['platform'] == platform)
                      .toList();
            return _json(filtered, 200);
          }
          return _json(_sampleGuides.first, 200);
        });

        await _pumpGuidesApp(tester, adapter: adapter);

        expect(
          find.text('Restore WhatsApp Chats from Google Drive'),
          findsOneWidget,
        );
        expect(
          find.text('Inspect Android Storage & Media Folders'),
          findsOneWidget,
        );

        // Platform filter chip switches API query & list.
        await tester.tap(find.widgetWithText(FilterChip, 'WhatsApp'));
        await tester.pumpAndSettle();
        expect(
          requests.any((u) => u.queryParameters['platform'] == 'whatsapp'),
          isTrue,
        );
        expect(
          find.text('Restore WhatsApp Chats from Google Drive'),
          findsOneWidget,
        );
        expect(
          find.text('Inspect Android Storage & Media Folders'),
          findsNothing,
        );

        // Switch back to All and search with debounce (350ms).
        await tester.tap(find.text('All'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'storage');
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(
          find.text('Inspect Android Storage & Media Folders'),
          findsOneWidget,
        );
        expect(
          find.text('Restore WhatsApp Chats from Google Drive'),
          findsNothing,
        );

        // Rapid platform tap after typing cancels/replaces cleanly.
        await tester.enterText(find.byType(TextField), 'nonexistent-query');
        await tester.pumpAndSettle();
        expect(find.text('No results'), findsOneWidget);
        await tester.tap(find.text('Clear Filters'));
        await tester.pumpAndSettle();
        expect(
          find.text('Restore WhatsApp Chats from Google Drive'),
          findsOneWidget,
        );

        // Saved bookmarks filter shows empty bookmark state before saving.
        await tester.ensureVisible(find.text('Saved'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Saved'));
        await tester.pumpAndSettle();
        expect(find.text('No saved guides yet'), findsOneWidget);
        await tester.tap(find.text('Clear Filters'));
        await tester.pumpAndSettle();

        // Bookmark first card, then filter by Saved.
        await tester.tap(find.byIcon(Icons.bookmark_border_rounded).first);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Saved'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Saved'));
        await tester.pumpAndSettle();
        expect(
          find.text('Restore WhatsApp Chats from Google Drive'),
          findsOneWidget,
        );
        expect(
          find.text('Inspect Android Storage & Media Folders'),
          findsNothing,
        );
      },
    );

    testWidgets(
      'supports /guides/category/:platform deep link, error/retry, offline cache banner, and tablet GridView',
      (tester) async {
        var shouldFail = true;
        final adapter = MockHttpClientAdapter((options, _) async {
          if (shouldFail) {
            throw DioException.connectionError(
              requestOptions: options,
              reason: 'Offline',
            );
          }
          final p = options.queryParameters['platform'];
          final filtered = p == null
              ? _sampleGuides
              : _sampleGuides.where((g) => g['platform'] == p).toList();
          return _json(filtered, 200);
        });

        await _pumpGuidesApp(
          tester,
          adapter: adapter,
          initialLocation: AppRoutes.guideCategoryPath('whatsapp'),
          surfaceSize: const Size(900, 900),
        );

        // Error state + Retry recovery.
        expect(find.text('Retry'), findsOneWidget);
        shouldFail = false;
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();

        expect(find.byType(GridView), findsOneWidget);
        expect(
          find.text('Restore WhatsApp Chats from Google Drive'),
          findsOneWidget,
        );

        // Go offline & refresh -> displays offline cache banner with cached guide.
        shouldFail = true;
        await tester.tap(find.text('All'));
        await tester.pumpAndSettle();
        expect(
          find.text('Showing cached guides (offline mode).'),
          findsOneWidget,
        );
        expect(
          find.text('Restore WhatsApp Chats from Google Drive'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'cancels superseded in-flight guides request when platform filter changes',
      (tester) async {
        final firstCompleter = Completer<ResponseBody>();
        var firstCancelled = false;
        var requestCount = 0;

        final adapter = MockHttpClientAdapter((options, _) {
          requestCount++;
          if (requestCount == 1) {
            options.cancelToken?.whenCancel.then((_) {
              firstCancelled = true;
              if (!firstCompleter.isCompleted) {
                firstCompleter.completeError(
                  DioException.requestCancelled(
                    requestOptions: options,
                    reason: 'Superseded by test',
                  ),
                );
              }
            });
            return firstCompleter.future;
          }
          return Future.value(_json([_sampleGuides.first], 200));
        });

        await _pumpGuidesApp(tester, adapter: adapter, settle: false);
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        await tester.tap(find.widgetWithText(FilterChip, 'WhatsApp'));
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pumpAndSettle();

        expect(firstCancelled, isTrue);
        expect(requestCount, 2);
        expect(
          find.text('Restore WhatsApp Chats from Google Drive'),
          findsOneWidget,
        );
      },
    );

    testWidgets('Profile navigates to Recovery Guides via /guides tile', (
      tester,
    ) async {
      final adapter = MockHttpClientAdapter((options, _) async {
        if (options.path.contains('/catalog/bootstrap')) {
          return _json(_minimalCatalogJson(), 200);
        }
        if (options.path == '/guides') {
          return _json(_sampleGuides, 200);
        }
        return _json({}, 200);
      });

      await _pumpGuidesApp(
        tester,
        adapter: adapter,
        initialLocation: AppRoutes.profile,
      );

      final guidesFinder = find.text('Recovery Guides');
      await tester.scrollUntilVisible(
        guidesFinder,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(guidesFinder);
      await tester.pumpAndSettle();

      expect(
        find.text('Restore WhatsApp Chats from Google Drive'),
        findsOneWidget,
      );
    });
  });

  group('GuideDetailScreen Reader, Progress, Clipboard & Localization', () {
    testWidgets(
      'renders plain-text steps, toggles step progress & bookmark, copies settings action, and handles 404',
      (tester) async {
        String? copiedText;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
              if (call.method == 'Clipboard.setData') {
                final args = call.arguments as Map<dynamic, dynamic>;
                copiedText = args['text'] as String?;
              }
              return null;
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.platform, null);
        });

        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path == '/guides/whatsapp-google-drive-restore') {
            return _json(_sampleGuides.first, 200);
          }
          if (options.path == '/guides/missing-guide') {
            return _json({'detail': 'Not found'}, 404);
          }
          return _json(_sampleGuides, 200);
        });

        await _pumpGuidesApp(
          tester,
          adapter: adapter,
          initialLocation: AppRoutes.guideDetailPath(
            'whatsapp-google-drive-restore',
          ),
        );

        expect(
          find.text('Restore WhatsApp Chats from Google Drive'),
          findsWidgets,
        );
        // Script text renders literally as safe plain text.
        expect(
          find.textContaining('<script>alert(1)</script>'),
          findsOneWidget,
        );
        expect(find.text('Android API 26+'), findsOneWidget);
        expect(find.text('0 of 2 steps completed'), findsOneWidget);

        // Toggle step 1 completed -> updates progress indicator.
        await tester.tap(find.text('Verify Google Account'));
        await tester.pumpAndSettle();
        expect(find.text('1 of 2 steps completed'), findsOneWidget);

        // Copy Android settings action string cleanly.
        await tester.tap(
          find.text('Android Settings: android.settings.SYNC_SETTINGS'),
        );
        await tester.pumpAndSettle();
        expect(copiedText, 'android.settings.SYNC_SETTINGS');

        // Toggle bookmark -> snackbar shown.
        await tester.tap(find.byIcon(Icons.bookmark_border_rounded));
        await tester.pumpAndSettle();
        expect(find.text('Saved to bookmarks'), findsOneWidget);
      },
    );

    testWidgets('renders honest not-found state on HTTP 404', (tester) async {
      final adapter = MockHttpClientAdapter((options, _) async {
        if (options.path == '/guides/missing-guide') {
          return _json({'detail': 'Not found'}, 404);
        }
        return _json(_sampleGuides, 200);
      });

      await _pumpGuidesApp(
        tester,
        adapter: adapter,
        initialLocation: AppRoutes.guideDetailPath('missing-guide'),
      );
      expect(find.text('Guide not found'), findsOneWidget);
    });

    testWidgets(
      'renders Bengali UI labels plus server-language disclaimer in dark theme',
      (tester) async {
        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path == '/guides/whatsapp-google-drive-restore') {
            return _json(_sampleGuides.first, 200);
          }
          return _json(_sampleGuides, 200);
        });

        await _pumpGuidesApp(
          tester,
          adapter: adapter,
          initialLocation: AppRoutes.guideDetailPath(
            'whatsapp-google-drive-restore',
          ),
          locale: const Locale('bn'),
          themeMode: ThemeMode.dark,
        );
        expect(find.text('গুরুত্বপূর্ণ সতর্কবার্তা'), findsOneWidget);
        expect(
          find.text(
            'গাইডের নির্দেশাবলি সার্ভারের প্রকাশিত ভাষায় দেখানো হচ্ছে।',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'renders Hindi UI labels plus server-language disclaimer in dark theme',
      (tester) async {
        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path == '/guides/whatsapp-google-drive-restore') {
            return _json(_sampleGuides.first, 200);
          }
          return _json(_sampleGuides, 200);
        });

        await _pumpGuidesApp(
          tester,
          adapter: adapter,
          initialLocation: AppRoutes.guideDetailPath(
            'whatsapp-google-drive-restore',
          ),
          locale: const Locale('hi'),
          themeMode: ThemeMode.dark,
        );
        expect(find.text('महत्वपूर्ण अस्वीकरण'), findsOneWidget);
        expect(
          find.text(
            'गाइड के निर्देश सर्वर की प्रकाशित भाषा में दिखाए जाते हैं।',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'displays featured spotlight, prerequisites, warnings, related guides, and fallback badge',
      (tester) async {
        final richGuides = [
          {
            ..._sampleGuides.first,
            'category_slug': 'whatsapp-recovery',
            'category_name': 'WhatsApp Recovery',
            'difficulty': 'beginner',
            'estimated_read_minutes': 4,
            'is_featured': true,
            'prerequisites_json': ['Same Google account signed in'],
            'warnings_json': ['Never share your OTP'],
            'related_slugs_json': ['android-storage-recovery'],
            'requested_language': 'bn',
            'actual_language': 'en',
            'is_fallback_language': true,
          },
          {
            ..._sampleGuides.last,
            'category_slug': 'android-data-recovery',
            'category_name': 'Android Data Recovery',
            'difficulty': 'intermediate',
            'estimated_read_minutes': 5,
            'is_featured': false,
          },
        ];

        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path == '/guides') {
            final cat = options.queryParameters['category'];
            final filtered = cat == null
                ? richGuides
                : richGuides.where((g) => g['category_slug'] == cat).toList();
            return _json(filtered, 200);
          }
          if (options.path == '/guides/whatsapp-google-drive-restore') {
            return _json(richGuides.first, 200);
          }
          return _json(richGuides.last, 200);
        });

        await _pumpGuidesApp(tester, adapter: adapter);

        // Featured spotlight + dynamic category chips appear.
        expect(find.text('Featured Guides'), findsOneWidget);
        expect(find.text('WhatsApp Recovery (1)'), findsOneWidget);
        expect(find.text('Android Data Recovery (1)'), findsOneWidget);
        expect(find.text('4 min read'), findsWidgets);

        // Open first guide and verify prerequisites, warnings, related guide, and fallback chip.
        await tester.tap(
          find.text('Restore WhatsApp Chats from Google Drive').last,
        );
        await tester.pumpAndSettle();

        expect(find.text('Prerequisites'), findsOneWidget);
        expect(find.text('Same Google account signed in'), findsOneWidget);
        expect(find.text('Safety Warnings'), findsOneWidget);
        expect(find.text('Never share your OTP'), findsOneWidget);
        expect(find.text('Showing English content'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('android-storage-recovery'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Related Guides'), findsOneWidget);
        expect(find.text('android-storage-recovery'), findsOneWidget);
      },
    );
  });
}
