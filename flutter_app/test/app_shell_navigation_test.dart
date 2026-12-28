import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/app.dart';
import 'package:techhub_app/core/config/app_config.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/routing/app_router.dart';
import 'package:techhub_app/features/catalog/presentation/screens/tool_detail_screen.dart';
import 'package:techhub_app/features/explore/presentation/explore_screen.dart';
import 'package:techhub_app/features/favorites/presentation/favorites_screen.dart';
import 'package:techhub_app/features/home/presentation/home_screen.dart';
import 'package:techhub_app/features/profile/presentation/profile_screen.dart';
import 'package:techhub_app/features/profile/presentation/profile_subpages.dart';
import 'package:techhub_app/features/routing/not_found_screen.dart';

import 'core/network/auth_interceptor_test.dart';

Map<String, dynamic> _sampleBootstrapPayload() {
  return {
    'categories': [
      {
        'id': 'cat-pdf',
        'slug': 'pdf-tools',
        'name': 'PDF Tools',
        'description': 'Offline PDF helpers',
        'icon_name': 'picture_as_pdf',
        'accent_hex': '#243B80',
        'sort_order': 1,
        'is_active': true,
      },
      {
        'id': 'cat-qr',
        'slug': 'qr-tools',
        'name': 'QR & Barcode',
        'description': 'QR generation and scanning',
        'icon_name': 'qr_code',
        'accent_hex': '#4263EB',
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
        'short_description': 'Combine PDFs locally on-device.',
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
        'category_id': 'cat-qr',
        'slug': 'qr-generator',
        'name': 'QR Code Generator',
        'short_description': 'Create offline QR codes fast.',
        'icon_name': 'qr_code',
        'execution_mode': 'offline',
        'is_premium': false,
        'is_featured': false,
        'is_active': true,
        'min_app_version': '1.0.0',
        'sort_order': 2,
        'config_json': <String, dynamic>{},
      },
    ],
    'feature_flags': <String, dynamic>{},
    'theme_palette': {'primary': '#243B80'},
  };
}

MockHttpClientAdapter _catalogAdapter() {
  return MockHttpClientAdapter((options, _) async {
    if (options.path == ApiEndpoints.catalogBootstrap) {
      return ResponseBody.fromString(
        jsonEncode(_sampleBootstrapPayload()),
        200,
        headers: const {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    if (options.path == ApiEndpoints.catalogTools) {
      final tools = (_sampleBootstrapPayload()['tools'] as List<dynamic>);
      final category = options.queryParameters['category'] as String?;
      final filtered = category == null
          ? tools
          : tools.where((t) {
              final map = t as Map<String, dynamic>;
              if (category == 'pdf-tools') {
                return map['category_id'] == 'cat-pdf';
              }
              if (category == 'qr-tools') {
                return map['category_id'] == 'cat-qr';
              }
              return false;
            }).toList();
      return ResponseBody.fromString(
        jsonEncode(filtered),
        200,
        headers: const {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(jsonEncode({}), 200);
  });
}

Future<SharedPreferences> _pumpApp(
  WidgetTester tester, {
  String initialLocation = '/home',
  Size viewportSize = const Size(412, 892),
}) async {
  tester.view.physicalSize = viewportSize;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        initialLocationProvider.overrideWithValue(initialLocation),
        appConfigProvider.overrideWithValue(
          const AppConfig(
            environment: AppEnvironment.dev,
            apiBaseUrl: 'http://10.0.2.2:8000/api/v1',
          ),
        ),
        tokenStorageProvider.overrideWithValue(InMemoryTokenStorage()),
        httpClientAdapterOverrideProvider.overrideWithValue(_catalogAdapter()),
      ],
      child: const TechHubApp(),
    ),
  );
  await tester.pumpAndSettle();
  return prefs;
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'Bottom navigation shows 4 destinations and switches tabs cleanly',
    (WidgetTester tester) async {
      await _pumpApp(tester);

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(HomeScreen), findsOneWidget);

      await tester.tap(find.text('Explore'));
      await tester.pumpAndSettle();
      expect(find.byType(ExploreScreen), findsOneWidget);

      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();
      expect(find.byType(FavoritesScreen), findsOneWidget);
      expect(find.text('No favorite tools yet'), findsOneWidget);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('Guest User'), findsOneWidget);
    },
  );

  testWidgets('Tablet viewport switches shell to NavigationRail', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, viewportSize: const Size(900, 800));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('Small phone viewport renders Home without overflow', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, viewportSize: const Size(320, 568));

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home screen displays approved 4-section architecture and navigates to Profile', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);

    expect(find.text('TechHub+'), findsOneWidget);
    expect(find.text('Explore Tools'), findsOneWidget);
    expect(find.text('PDF Tools'), findsOneWidget);
    expect(find.text('QR & Barcode'), findsOneWidget);
    expect(find.text('Featured Tools'), findsNothing);
    expect(find.text('Popular Tools'), findsNothing);
    expect(find.text('Recently Used'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('AI Labs'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('AI Document Lab'), findsOneWidget);
    expect(find.text('AI Writing Lab'), findsOneWidget);
    expect(find.text('AI Vision Studio'), findsOneWidget);
    expect(find.text('AI Productivity Lab'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('DailyVibe'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('DailyVibe'), findsOneWidget);
  });

  testWidgets(
    'Explore search filters tools with debounce and preserves tab state',
    (WidgetTester tester) async {
      await _pumpApp(tester);

      await tester.tap(find.text('Explore'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'QR Code');
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();
      expect(find.text('QR Code Generator'), findsOneWidget);
      expect(find.text('Merge PDF'), findsNothing);

      // Switch away and back — search state is preserved by StatefulShellRoute.
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Explore'));
      await tester.pumpAndSettle();
      expect(find.text('QR Code Generator'), findsOneWidget);

      // Empty search state + clear filters
      await tester.enterText(find.byType(TextField), 'nonexistent_xyz_tool');
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();
      expect(find.text('No results'), findsOneWidget);

      await tester.ensureVisible(find.text('Clear Filters').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear Filters').last);
      await tester.pumpAndSettle();
      expect(find.text('Merge PDF'), findsOneWidget);
    },
  );

  testWidgets('Favorites placeholder links to Explore tab', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('No favorite tools yet'), findsOneWidget);

    await tester.tap(find.text('Browse Tools'));
    await tester.pumpAndSettle();
    expect(find.byType(ExploreScreen), findsOneWidget);
  });

  testWidgets(
    'Profile supports persisted theme & language switching and subpage navigation',
    (WidgetTester tester) async {
      final prefs = await _pumpApp(tester);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      // Switch theme to Dark
      await tester.scrollUntilVisible(
        find.text('Dark'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(prefs.getString('techhub_theme_mode'), 'dark');

      // Switch language to Hindi
      await tester.scrollUntilVisible(
        find.text('हिन्दी'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('हिन्दी'));
      await tester.pumpAndSettle();
      expect(prefs.getString('techhub_locale_code'), 'hi');
      await tester.scrollUntilVisible(
        find.text('अतिथि उपयोगकर्ता'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('अतिथि उपयोगकर्ता'), findsOneWidget);

      // Navigate to Privacy Policy & back
      await tester.scrollUntilVisible(
        find.text('गोपनीयता नीति'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('गोपनीयता नीति'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('गोपनीयता नीति'));
      await tester.pumpAndSettle();
      expect(find.byType(LegalInfoScreen), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);
    },
  );

  testWidgets('Deep links and unknown routes resolve properly', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, initialLocation: '/tools/merge-pdf');
    expect(find.byType(ToolDetailScreen), findsOneWidget);
    expect(find.text('Merge PDF'), findsWidgets);

    await _pumpApp(tester, initialLocation: '/missing-route-123');
    expect(find.byType(NotFoundScreen), findsOneWidget);

    await tester.tap(find.text('Back to Home'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
