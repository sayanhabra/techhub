import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/app.dart';
import 'package:techhub_app/core/config/app_config.dart';
import 'package:techhub_app/core/localization/locale_controller.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/routing/app_router.dart';
import 'package:techhub_app/core/theme/theme_controller.dart';
import 'package:techhub_app/features/catalog/data/catalog_local_cache.dart';
import 'package:techhub_app/features/catalog/data/catalog_models.dart';
import 'package:techhub_app/features/catalog/presentation/screens/tool_detail_screen.dart';
import 'package:techhub_app/features/home/presentation/home_screen.dart';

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

Map<String, dynamic> _sampleCatalog({bool empty = false}) {
  if (empty) {
    return {
      'categories': <dynamic>[],
      'tools': <dynamic>[],
      'feature_flags': <String, dynamic>{},
      'theme_palette': <String, String>{},
    };
  }
  return {
    'categories': [
      {
        'id': 'cat-pdf',
        'slug': 'pdf-tools',
        'name': 'PDF Tools',
        'description': 'Document utilities',
        'icon_name': 'picture_as_pdf',
        'accent_hex': '#243B80',
        'sort_order': 1,
        'is_active': true,
      },
      {
        'id': 'cat-img',
        'slug': 'image-tools',
        'name': 'Image Tools',
        'description': 'Image utilities',
        'icon_name': 'image',
        'accent_hex': '#14B8A6',
        'sort_order': 2,
        'is_active': true,
      },
    ],
    'tools': [
      {
        'id': 'tool-1',
        'category_id': 'cat-pdf',
        'slug': 'merge-pdf',
        'name': 'Merge PDF',
        'short_description': 'Combine PDFs locally.',
        'icon_name': 'call_merge',
        'execution_mode': 'offline',
        'is_premium': false,
        'is_featured': true,
        'is_active': true,
        'min_app_version': '1.0.0',
        'sort_order': 1,
        'config_json': {'max_files': 20},
      },
      {
        'id': 'tool-2',
        'category_id': 'cat-img',
        'slug': 'resize-image',
        'name': 'Image Resizer',
        'short_description': 'Resize photos offline.',
        'icon_name': 'resize',
        'execution_mode': 'offline',
        'is_premium': true,
        'is_featured': false,
        'is_active': true,
        'min_app_version': '1.2.0',
        'sort_order': 2,
        'config_json': <String, dynamic>{},
      },
    ],
    'feature_flags': <String, dynamic>{},
    'theme_palette': <String, String>{},
  };
}

Future<void> _pumpWithAdapter(
  WidgetTester tester, {
  required MockHttpClientAdapter adapter,
  String initialLocation = '/home',
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  InMemoryTokenStorage? storage,
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(412, 892);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({
    LocaleController.storageKey: locale.languageCode,
    ThemeController.storageKey: themeMode.name,
  });
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        initialLocationProvider.overrideWithValue(initialLocation),
        appConfigProvider.overrideWithValue(
          const AppConfig(
            environment: AppEnvironment.dev,
            apiBaseUrl: 'http://10.0.2.2:8000/api/v1',
          ),
        ),
        tokenStorageProvider.overrideWithValue(
          storage ?? InMemoryTokenStorage(),
        ),
        httpClientAdapterOverrideProvider.overrideWithValue(adapter),
      ],
      child: const TechHubApp(),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Home, Explore, and Tool Detail catalog widget tests', () {
    testWidgets(
      'HomeScreen displays loading state, then real catalog sections and greeting',
      (WidgetTester tester) async {
        final completer = Completer<ResponseBody>();
        final storage = InMemoryTokenStorage();
        await storage.saveTokens(
          accessToken: 'jwt-valid',
          refreshToken: 'ref-valid',
        );

        final adapter = MockHttpClientAdapter((options, _) {
          if (options.path == ApiEndpoints.currentUser) {
            return Future.value(
              _json({
                'id': 'u-1',
                'email': 'arjun@example.com',
                'full_name': 'Arjun Mehta',
                'role': 'user',
                'is_active': true,
                'is_premium': false,
                'last_login_at': null,
                'created_at': '2026-12-18T10:00:00Z',
              }, 200),
            );
          }
          return completer.future;
        });

        await _pumpWithAdapter(
          tester,
          adapter: adapter,
          storage: storage,
          settle: false,
        );
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        completer.complete(_json(_sampleCatalog(), 200));
        await tester.pumpAndSettle();

        expect(find.text('Welcome back, Arjun'), findsOneWidget);
        expect(find.text('Featured Tools'), findsOneWidget);
        expect(find.text('Merge PDF'), findsOneWidget);
        expect(find.text('Popular Tools'), findsOneWidget);
        expect(find.text('Image Resizer'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Tool Categories'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('PDF Tools'), findsOneWidget);
        expect(find.text('1 tools'), findsWidgets);
      },
    );

    testWidgets(
      'HomeScreen shows error state and recovers on Retry, plus empty catalog state',
      (WidgetTester tester) async {
        var mode = 'error';
        final adapter = MockHttpClientAdapter((options, _) async {
          if (mode == 'error') {
            return _json({
              'error': {
                'code': 'INTERNAL_SERVER_ERROR',
                'message': 'Catalog service unreachable',
                'details': null,
              },
            }, 503);
          }
          return _json(_sampleCatalog(empty: mode == 'empty'), 200);
        });

        await _pumpWithAdapter(tester, adapter: adapter);

        expect(find.text('Unable to load catalog'), findsOneWidget);
        expect(find.text('Catalog service unreachable'), findsOneWidget);

        mode = 'empty';
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();
        expect(find.text('No tools available'), findsOneWidget);

        mode = 'data';
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();
        expect(find.text('Merge PDF'), findsOneWidget);
      },
    );

    testWidgets(
      'ExploreScreen filters by backend category chip and debounced search',
      (WidgetTester tester) async {
        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path == ApiEndpoints.catalogBootstrap) {
            return _json(_sampleCatalog(), 200);
          }
          if (options.path == ApiEndpoints.catalogTools) {
            final tools = (_sampleCatalog()['tools'] as List<dynamic>);
            final cat = options.queryParameters['category'] as String?;
            final result = cat == null
                ? tools
                : tools.where((t) {
                    final map = t as Map<String, dynamic>;
                    return cat == 'image-tools'
                        ? map['category_id'] == 'cat-img'
                        : map['category_id'] == 'cat-pdf';
                  }).toList();
            return _json(result, 200);
          }
          return _json({}, 404);
        });

        await _pumpWithAdapter(
          tester,
          adapter: adapter,
          initialLocation: '/explore',
        );

        await tester.scrollUntilVisible(
          find.text('Merge PDF'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Merge PDF'), findsOneWidget);
        expect(find.text('Image Resizer'), findsOneWidget);

        await tester.ensureVisible(find.text('Image Tools').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Image Tools').first);
        await tester.pumpAndSettle();

        expect(find.text('Image Resizer'), findsOneWidget);
        expect(find.text('Merge PDF'), findsNothing);

        await tester.enterText(find.byType(TextField), 'unknown_tool_xyz');
        await tester.pump(const Duration(milliseconds: 450));
        await tester.pumpAndSettle();
        expect(find.text('No results'), findsOneWidget);
      },
    );

    testWidgets(
      'ToolDetailScreen handles loading, data, not-found, and error/retry',
      (WidgetTester tester) async {
        var fail = true;
        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path == ApiEndpoints.catalogBootstrap) {
            return _json(_sampleCatalog(), 200);
          }
          if (options.path == ApiEndpoints.catalogTools) {
            if (fail) {
              return _json({
                'error': {
                  'code': 'INTERNAL_SERVER_ERROR',
                  'message': 'Upstream timeout',
                  'details': null,
                },
              }, 503);
            }
            return _json(_sampleCatalog()['tools']!, 200);
          }
          return _json({}, 404);
        });

        await _pumpWithAdapter(
          tester,
          adapter: adapter,
          initialLocation: '/tools/merge-pdf',
        );

        expect(find.byType(ToolDetailScreen), findsOneWidget);
        expect(find.text('Unable to load catalog'), findsOneWidget);

        fail = false;
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();

        expect(find.text('Merge PDF'), findsWidgets);
        expect(find.text('1.0.0'), findsOneWidget);
        expect(find.text('max_files'), findsOneWidget);
        expect(find.text('20'), findsOneWidget);

        // Unknown slug shows Tool not found screen
        await _pumpWithAdapter(
          tester,
          adapter: adapter,
          initialLocation: '/tools/does-not-exist',
        );
        expect(find.text('Tool not found'), findsOneWidget);
      },
    );

    testWidgets('Renders Bengali, Hindi, and Dark theme on catalog screens', (
      WidgetTester tester,
    ) async {
      final adapter = MockHttpClientAdapter((options, _) async {
        if (options.path == ApiEndpoints.catalogBootstrap) {
          return _json(_sampleCatalog(), 200);
        }
        return _json(_sampleCatalog()['tools']!, 200);
      });

      await _pumpWithAdapter(
        tester,
        adapter: adapter,
        locale: const Locale('bn'),
        themeMode: ThemeMode.dark,
      );

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('বিশেষ টুলসমূহ'), findsOneWidget);
      expect(
        Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
        Brightness.dark,
      );

      await _pumpWithAdapter(
        tester,
        adapter: adapter,
        locale: const Locale('hi'),
        themeMode: ThemeMode.light,
      );

      expect(find.text('फ़ीचर्ड टूल्स'), findsOneWidget);
      expect(
        Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
        Brightness.light,
      );
    });

    testWidgets(
      'HomeScreen shows cached catalog immediately during offline failure with Retry recovery',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 892);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues({
          LocaleController.storageKey: 'en',
          ThemeController.storageKey: ThemeMode.light.name,
        });
        final prefs = await SharedPreferences.getInstance();
        await CatalogLocalCache(
          prefs,
        ).saveBootstrap(CatalogBootstrapDto.fromJson(_sampleCatalog()));

        var offline = true;
        final adapter = MockHttpClientAdapter((options, _) async {
          if (offline) {
            return _json({
              'error': {
                'code': 'INTERNAL_SERVER_ERROR',
                'message': 'Server offline',
                'details': null,
              },
            }, 500);
          }
          return _json(_sampleCatalog(), 200);
        });

        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              initialLocationProvider.overrideWithValue('/home'),
              appConfigProvider.overrideWithValue(
                const AppConfig(
                  environment: AppEnvironment.prod,
                  apiBaseUrl: 'https://techhub-api-dev.onrender.com/api/v1',
                ),
              ),
              tokenStorageProvider.overrideWithValue(InMemoryTokenStorage()),
              httpClientAdapterOverrideProvider.overrideWithValue(adapter),
            ],
            child: const TechHubApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Merge PDF'), findsOneWidget);
        expect(find.text('Showing saved catalog'), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);

        offline = false;
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();

        expect(find.text('Showing saved catalog'), findsNothing);
        expect(find.text('Merge PDF'), findsOneWidget);
      },
    );
  });
}
