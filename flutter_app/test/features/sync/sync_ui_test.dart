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
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/storage/app_database.dart' show AppDatabase;
import 'package:techhub_app/core/storage/database_providers.dart';
import 'package:techhub_app/core/storage/secure_token_storage.dart';
import 'package:techhub_app/core/theme/theme_controller.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/features/favorites/data/drift_favorites_repository.dart';
import 'package:techhub_app/features/favorites/domain/favorite_tool.dart';
import 'package:techhub_app/features/notes/data/drift_notes_repository.dart';
import 'package:techhub_app/features/sync/data/connectivity_monitor.dart';
import 'package:techhub_app/features/sync/data/sync_queue_repository.dart';
import 'package:techhub_app/features/sync/presentation/sync_controller.dart';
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

Map<String, dynamic> _catalogWithNotes() {
  return {
    'categories': [
      {
        'id': 'cat-1',
        'slug': 'everyday-tools',
        'name': 'Everyday Tools',
        'description': 'Daily utilities',
        'icon_name': 'calculate',
        'accent_hex': '#243B80',
        'sort_order': 1,
        'is_active': true,
      },
    ],
    'tools': [
      {
        'id': 'tool-notes',
        'category_id': 'cat-1',
        'slug': 'digital-notes',
        'name': 'Digital Notes',
        'short_description': 'Keep notes synced across devices.',
        'icon_name': 'note',
        'execution_mode': 'hybrid',
        'is_premium': false,
        'is_featured': true,
        'is_active': true,
        'min_app_version': '1.0.0',
        'sort_order': 1,
        'config_json': <String, dynamic>{},
      },
    ],
    'feature_flags': <String, dynamic>{},
    'theme_palette': <String, String>{},
  };
}

Future<void> _pumpSyncApp(
  WidgetTester tester, {
  required AppDatabase db,
  required MockHttpClientAdapter adapter,
  TokenStorage? storage,
  ConnectivityMonitor connectivity = const StaticConnectivityMonitor(
    isOnline: true,
  ),
  String initialLocation = AppRoutes.profile,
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

  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        initialLocationProvider.overrideWithValue(initialLocation),
        appDatabaseProvider.overrideWithValue(db),
        connectivityMonitorProvider.overrideWithValue(connectivity),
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
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Phase 9 Sync UI & Localization Widget Tests', () {
    testWidgets(
      'Guest user sees Local only sync state with zero network sync calls',
      (WidgetTester tester) async {
        final db = AppDatabase.inMemory();
        var syncCalls = 0;
        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path.contains('/sync/')) syncCalls++;
          if (options.path == ApiEndpoints.catalogBootstrap) {
            return _json(_catalogWithNotes(), 200);
          }
          return _json(<dynamic>[], 200);
        });

        await _pumpSyncApp(tester, db: db, adapter: adapter);

        await tester.scrollUntilVisible(
          find.text('Local only'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Local only'), findsOneWidget);
        expect(find.text('Sync Now'), findsNothing);
        expect(syncCalls, 0);
      },
    );

    testWidgets(
      'Authenticated user syncs offline favorite via Sync Now and handles retry on failure',
      (WidgetTester tester) async {
        final db = AppDatabase.inMemory();
        final queue = DriftSyncQueueRepository(db);
        // Seed offline favorite while disconnected for user 'u-1'.
        await DriftFavoritesRepository(
          db,
          readOwnerUserId: () => 'u-1',
          syncQueue: queue,
        ).addFavorite(
          FavoriteTool(
            slug: 'digital-notes',
            toolName: 'Digital Notes',
            shortDescription: '',
            iconName: 'note',
            executionMode: ToolExecutionMode.hybrid,
            isPremium: false,
            createdAt: DateTime.utc(2026, 12, 18, 10, 0),
          ),
        );

        final storage = InMemoryTokenStorage();
        await storage.saveTokens(accessToken: 'jwt-1', refreshToken: 'ref-1');

        var failSync = true;
        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path == ApiEndpoints.currentUser) {
            return _json({
              'id': 'u-1',
              'email': 'u1@example.com',
              'full_name': 'Sayan',
              'role': 'user',
              'is_active': true,
              'is_premium': false,
              'last_login_at': null,
              'created_at': '2026-12-18T09:00:00Z',
            }, 200);
          }
          if (options.path == ApiEndpoints.catalogBootstrap) {
            return _json(_catalogWithNotes(), 200);
          }
          if (options.path.contains('/sync/') && failSync) {
            return _json({
              'error': {'code': 'SERVICE_UNAVAILABLE', 'message': 'Try again'},
            }, 503);
          }
          if (options.path == ApiEndpoints.syncFavorites &&
              options.method == 'PUT') {
            return _json({
              'id': 'fav-srv-1',
              'target_type': 'tool',
              'target_id': 'digital-notes',
              'label': 'Digital Notes',
              'created_at': '2026-12-18T10:00:00Z',
            }, 200);
          }
          if (options.path == ApiEndpoints.syncFavorites &&
              options.method == 'GET') {
            return _json([
              {
                'id': 'fav-srv-1',
                'target_type': 'tool',
                'target_id': 'digital-notes',
                'label': 'Digital Notes',
                'created_at': '2026-12-18T10:00:00Z',
              },
            ], 200);
          }
          return _json(<dynamic>[], 200);
        });

        await _pumpSyncApp(tester, db: db, adapter: adapter, storage: storage);

        await tester.scrollUntilVisible(
          find.text('Cloud Synchronization'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Retry Sync'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Sync failed'), findsOneWidget);

        // Fix server and tap Retry Sync -> transitions cleanly to Synced!
        failSync = false;
        await tester.ensureVisible(find.text('Retry Sync'));
        await tester.tap(find.text('Retry Sync'));
        await tester.pumpAndSettle();

        expect(find.text('Synced'), findsOneWidget);
        expect(find.textContaining('Last synced:'), findsOneWidget);
      },
    );

    testWidgets(
      'Offline connectivity shows offline notice and DigitalNotesWorkspace resolves sync conflict UI',
      (WidgetTester tester) async {
        final db = AppDatabase.inMemory();
        final queue = DriftSyncQueueRepository(db);
        final notesRepo = DriftNotesRepository(
          db: db,
          readOwnerUserId: () => 'u-1',
          syncQueue: queue,
        );
        await notesRepo.saveNote(
          id: 'c-1',
          title: 'Local Draft',
          content: 'Local content',
        );

        final storage = InMemoryTokenStorage();
        await storage.saveTokens(accessToken: 'jwt-1', refreshToken: 'ref-1');

        // Force conflict directly as detected by SyncEngine to verify UI resolution flow.
        await db.customStatement(
          "UPDATE local_notes SET sync_status = 'conflict', conflict_server_title = 'Server Newer Title', conflict_server_content = 'Server content', conflict_server_pinned = 1, conflict_server_updated_at = 1766060000 WHERE id = 'c-1'",
        );

        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path == ApiEndpoints.currentUser) {
            return _json({
              'id': 'u-1',
              'email': 'u1@example.com',
              'full_name': 'Sayan',
              'role': 'user',
              'is_active': true,
              'is_premium': false,
              'last_login_at': null,
              'created_at': '2026-12-18T09:00:00Z',
            }, 200);
          }
          if (options.path == ApiEndpoints.catalogBootstrap) {
            return _json(_catalogWithNotes(), 200);
          }
          if (options.path == ApiEndpoints.catalogTools) {
            return _json(_catalogWithNotes()['tools']!, 200);
          }
          return _json(<dynamic>[], 200);
        });

        await _pumpSyncApp(
          tester,
          db: db,
          adapter: adapter,
          storage: storage,
          connectivity: const StaticConnectivityMonitor(isOnline: false),
          initialLocation: AppRoutes.toolDetailPath('digital-notes'),
        );

        expect(find.text('Sync conflict detected'), findsOneWidget);
        expect(
          find.text('1 note conflict(s) require your review.'),
          findsOneWidget,
        );
        expect(
          find.text(
            'A newer note version exists on the server. Choose which copy to keep.',
          ),
          findsOneWidget,
        );
        expect(find.text('Server version: Server Newer Title'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Use Server'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.text('Use Server'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Use Server'));
        await tester.pumpAndSettle();

        expect(find.text('Server Newer Title'), findsOneWidget);
        expect(find.text('Local Draft'), findsNothing);
        expect(
          find.text('Offline mode — changes stay queued on this device.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('Sync UI renders cleanly in Bengali, Hindi, and Dark Theme', (
      WidgetTester tester,
    ) async {
      for (final locale in [const Locale('bn'), const Locale('hi')]) {
        final db = AppDatabase.inMemory();
        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path == ApiEndpoints.catalogBootstrap) {
            return _json(_catalogWithNotes(), 200);
          }
          return _json(<dynamic>[], 200);
        });

        await _pumpSyncApp(
          tester,
          db: db,
          adapter: adapter,
          locale: locale,
          themeMode: ThemeMode.dark,
        );

        final ctx = tester.element(find.byType(Scaffold).last);
        final l10n = AppLocalizations.of(ctx);
        await tester.scrollUntilVisible(
          find.text(l10n.syncStatusLocalOnly),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text(l10n.syncStatusLocalOnly), findsOneWidget);
        expect(Theme.of(ctx).brightness, Brightness.dark);
      }
    });
  });
}
