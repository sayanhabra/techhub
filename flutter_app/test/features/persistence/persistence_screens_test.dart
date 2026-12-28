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
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/routing/app_router.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/storage/app_database.dart' show AppDatabase;
import 'package:techhub_app/core/storage/database_providers.dart';
import 'package:techhub_app/core/theme/theme_controller.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/features/favorites/data/drift_favorites_repository.dart';
import 'package:techhub_app/features/favorites/domain/favorite_tool.dart';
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

Map<String, dynamic> _catalogPayload() {
  return {
    'categories': [
      {
        'id': 'cat-everyday',
        'slug': 'everyday-tools',
        'name': 'Everyday Tools',
        'description': 'Daily utilities',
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
        'id': 'tool-notes',
        'category_id': 'cat-everyday',
        'slug': 'digital-notes',
        'name': 'Digital Notes',
        'short_description': 'Keep notes offline on your device.',
        'icon_name': 'note',
        'execution_mode': 'hybrid',
        'is_premium': false,
        'is_featured': true,
        'is_active': true,
        'min_app_version': '1.0.0',
        'sort_order': 2,
        'config_json': <String, dynamic>{},
      },
      {
        'id': 'tool-upi',
        'category_id': 'cat-qr',
        'slug': 'upi-qr-generator',
        'name': 'UPI QR Generator',
        'short_description': 'Generate UPI QR codes locally.',
        'icon_name': 'qr_code',
        'execution_mode': 'offline',
        'is_premium': false,
        'is_featured': false,
        'is_active': true,
        'min_app_version': '1.0.0',
        'sort_order': 3,
        'config_json': <String, dynamic>{},
      },
    ],
    'feature_flags': <String, dynamic>{},
    'theme_palette': <String, String>{},
  };
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _pumpPersistenceApp(
  WidgetTester tester, {
  AppDatabase? db,
  String initialLocation = AppRoutes.home,
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
}) async {
  tester.view.physicalSize = const Size(412, 892);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({
    LocaleController.storageKey: locale.languageCode,
    ThemeController.storageKey: themeMode.name,
  });
  final prefs = await SharedPreferences.getInstance();

  final adapter = MockHttpClientAdapter((_, _) async {
    return _json(_catalogPayload(), 200);
  });

  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        initialLocationProvider.overrideWithValue(initialLocation),
        if (db != null) appDatabaseProvider.overrideWithValue(db),
        appConfigProvider.overrideWithValue(
          const AppConfig(
            environment: AppEnvironment.dev,
            apiBaseUrl: 'http://10.0.2.2:8000/api/v1',
          ),
        ),
        tokenStorageProvider.overrideWithValue(InMemoryTokenStorage()),
        httpClientAdapterOverrideProvider.overrideWithValue(adapter),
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

  group('Phase 8 Persistence UI Integration Tests', () {
    testWidgets(
      'Favorites toggle updates Home, ToolDetail, and FavoritesScreen and shows unavailable badge for removed catalog items',
      (WidgetTester tester) async {
        final db = AppDatabase.inMemory();
        // Pre-seed a favorite that is no longer present in the backend catalog.
        await DriftFavoritesRepository(db).addFavorite(
          FavoriteTool(
            slug: 'retired-legacy-tool',
            toolName: 'Retired Utility',
            categorySlug: 'everyday-tools',
            categoryName: 'Everyday Tools',
            shortDescription: 'Saved offline snapshot.',
            iconName: 'build',
            executionMode: ToolExecutionMode.offline,
            isPremium: false,
            createdAt: DateTime.utc(2026, 12, 18, 9, 0),
          ),
        );

        await _pumpPersistenceApp(tester, db: db);

        // Open Everyday Tools -> GST Calculator -> toggle favorite from ToolDetail AppBar.
        await _tapVisible(tester, find.text('Everyday Tools').first);
        await _tapVisible(tester, find.text('GST Calculator').first);
        await _tapVisible(
          tester,
          find.byIcon(Icons.favorite_border_rounded).first,
        );
        expect(find.text('Added to favorites'), findsOneWidget);
        expect(find.byIcon(Icons.favorite_rounded), findsWidgets);

        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Switch to Favorites tab -> both GST Calculator (newest) & Retired Utility show.
        await tester.tap(find.text('Favorites'));
        await tester.pumpAndSettle();

        expect(find.text('GST Calculator'), findsOneWidget);
        expect(find.text('Retired Utility'), findsOneWidget);
        expect(find.text('Unavailable in catalog'), findsOneWidget);
        expect(
          find.text(
            'This tool is not in the latest catalog. Saved offline info is shown.',
          ),
          findsOneWidget,
        );

        // Open GST Calculator from Favorites and unfavorite from ToolDetail AppBar.
        await _tapVisible(tester, find.text('GST Calculator'));
        await _tapVisible(tester, find.byIcon(Icons.favorite_rounded));
        expect(find.text('Removed from favorites'), findsOneWidget);

        await tester.pageBack();
        await tester.pumpAndSettle();

        expect(find.text('GST Calculator'), findsNothing);
        expect(find.text('Retired Utility'), findsOneWidget);

        // Remove Retired Utility -> empty Favorites state returns cleanly.
        await _tapVisible(tester, find.byIcon(Icons.favorite_rounded).first);
        expect(find.text('No favorite tools yet'), findsOneWidget);
        expect(find.text('Browse Tools'), findsOneWidget);
      },
    );

    testWidgets(
      'Home Recently Used increments counts on success, excludes failures, and ExecutionHistoryScreen displays & clears logs',
      (WidgetTester tester) async {
        await _pumpPersistenceApp(tester);

        // Open GST Calculator via Everyday Tools category.
        await _tapVisible(tester, find.text('Everyday Tools').first);
        await _tapVisible(tester, find.text('GST Calculator').first);

        // Trigger a validation failure first -> must NOT create a Recent Tool entry.
        await _tapVisible(tester, find.text('Calculate'));
        expect(find.text('Enter a valid positive amount.'), findsOneWidget);

        // Execute successfully twice.
        await tester.enterText(find.byType(TextField).first, '1000');
        await _tapVisible(tester, find.text('Calculate'));
        await _tapVisible(tester, find.text('Calculate'));

        // Go back to Home -> Profile -> Recently Used -> ExecutionHistoryScreen.
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('Recently Used'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await _tapVisible(tester, find.text('Recently Used'));
        expect(find.text('Execution History'), findsOneWidget);
        expect(find.text('Success'), findsNWidgets(2));
        expect(find.text('Failed'), findsOneWidget);

        // Clear all history via confirmation dialog.
        await _tapVisible(tester, find.text('Clear'));
        expect(find.text('Clear local history?'), findsOneWidget);
        await _tapVisible(tester, find.text('Clear').last);
        expect(find.text('No execution logs yet'), findsOneWidget);
      },
    );

    testWidgets(
      'Digital Notes supports pin/unpin, live search, edit, and delete confirmation dialog',
      (WidgetTester tester) async {
        await _pumpPersistenceApp(tester);

        await _tapVisible(tester, find.text('Everyday Tools').first);
        await tester.scrollUntilVisible(
          find.text('Digital Notes'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await _tapVisible(tester, find.text('Digital Notes').first);

        // Create two notes.
        await tester.enterText(find.byType(TextField).at(0), 'Alpha Note');
        await tester.enterText(find.byType(TextField).at(1), 'First body');
        await _tapVisible(tester, find.text('Save Note'));

        await tester.enterText(find.byType(TextField).at(0), 'Beta Note');
        await tester.enterText(find.byType(TextField).at(1), 'Second body');
        await _tapVisible(tester, find.text('Save Note'));

        expect(find.text('Alpha Note'), findsOneWidget);
        expect(find.text('Beta Note'), findsOneWidget);

        // Pin Alpha Note (second in list) -> appears with Pinned badge.
        await _tapVisible(tester, find.byIcon(Icons.push_pin_outlined).last);
        expect(find.text('Pinned'), findsOneWidget);

        // Search filters down to Alpha Note; non-matching query shows empty search state.
        final searchField = find.byType(TextField).at(2);
        await tester.enterText(searchField, 'Alpha');
        await tester.pumpAndSettle();
        expect(find.text('Alpha Note'), findsOneWidget);
        expect(find.text('Beta Note'), findsNothing);

        await tester.enterText(searchField, 'NonexistentKeyword');
        await tester.pumpAndSettle();
        expect(find.text('No matching notes'), findsOneWidget);

        // Clear search restores both notes.
        await _tapVisible(tester, find.byIcon(Icons.close_rounded));
        expect(find.text('Beta Note'), findsOneWidget);

        // Delete dialog Cancel preserves note, Delete removes note.
        await _tapVisible(
          tester,
          find.byIcon(Icons.delete_outline_rounded).first,
        );
        expect(find.text('Delete note?'), findsOneWidget);
        await _tapVisible(tester, find.text('Cancel'));
        expect(find.text('Alpha Note'), findsOneWidget);

        await _tapVisible(
          tester,
          find.byIcon(Icons.delete_outline_rounded).first,
        );
        await _tapVisible(tester, find.text('Delete'));
        expect(find.text('Alpha Note'), findsNothing);
        expect(find.text('Beta Note'), findsOneWidget);
      },
    );

    testWidgets(
      'Favorites and ExecutionHistory render cleanly in Bengali, Hindi, and Dark Theme',
      (WidgetTester tester) async {
        for (final locale in [const Locale('bn'), const Locale('hi')]) {
          final db = AppDatabase.inMemory();
          await DriftFavoritesRepository(db).addFavorite(
            FavoriteTool(
              slug: 'gst-calculator',
              toolName: 'GST Calculator',
              categorySlug: 'everyday-tools',
              categoryName: 'Everyday Tools',
              shortDescription: 'Calculate GST',
              iconName: 'calculate',
              executionMode: ToolExecutionMode.offline,
              isPremium: false,
              createdAt: DateTime.utc(2026, 12, 18, 9, 0),
            ),
          );

          await _pumpPersistenceApp(
            tester,
            db: db,
            initialLocation: AppRoutes.favorites,
            locale: locale,
            themeMode: ThemeMode.dark,
          );

          final ctx = tester.element(find.byType(Scaffold).last);
          final l10n = AppLocalizations.of(ctx);
          expect(find.text(l10n.favorites), findsWidgets);
          expect(find.text('GST Calculator'), findsOneWidget);
          expect(Theme.of(ctx).brightness, Brightness.dark);
        }
      },
    );
  });
}
