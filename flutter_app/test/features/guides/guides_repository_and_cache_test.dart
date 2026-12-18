import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/storage/app_database.dart';
import 'package:techhub_app/features/catalog/data/catalog_models.dart';
import 'package:techhub_app/features/guides/data/datasources/guides_api.dart';
import 'package:techhub_app/features/guides/data/datasources/guides_local_data_source.dart';
import 'package:techhub_app/features/guides/data/repositories/guides_repository_impl.dart';
import 'package:techhub_app/features/guides/domain/entities/guide_entity.dart';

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

Map<String, dynamic> _whatsappGuideJson({
  String title = 'Restore WhatsApp Chats from Google Drive',
  String updatedAt = '2026-12-18T10:00:00Z',
}) {
  return {
    'id': '11111111-1111-1111-1111-111111111111',
    'slug': 'whatsapp-google-drive-restore',
    'platform': 'whatsapp',
    'title': title,
    'summary': 'Verify your phone number and restore encrypted cloud backups.',
    'disclaimer':
        'Informational guide only. Always verify the correct Google account.',
    'steps_json': [
      {
        'step_number': 2,
        'title': 'Check Google Account Backup',
        'instruction':
            'Open WhatsApp Settings > Chats > Chat backup before reinstalling.',
        'android_settings_action': null,
      },
      {
        'step_number': 1,
        'title': 'Verify Android Google Play Services',
        'instruction':
            'Ensure your Google account is signed in on this Android phone.',
        'android_settings_action': 'android.settings.SYNC_SETTINGS',
      },
    ],
    'android_min_sdk': 26,
    'sort_order': 1,
    'updated_at': updatedAt,
  };
}

Map<String, dynamic> _androidGuideJson() {
  return {
    'id': '22222222-2222-2222-2222-222222222222',
    'slug': 'android-storage-recovery',
    'platform': 'android',
    'title': 'Inspect Android App Cache & Permissions',
    'summary': 'Safely review storage and notification permissions.',
    'disclaimer': 'No root access required.',
    'steps_json': [
      {
        'step_number': 1,
        'title': 'Open App Info',
        'instruction': 'Review Storage & cache without clearing app data.',
        'android_settings_action': 'android.settings.APPLICATION_SETTINGS',
      },
    ],
    'android_min_sdk': 28,
    'sort_order': 2,
    'updated_at': '2026-12-18T11:00:00Z',
  };
}

Dio _buildMockDio(MockHttpClientAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com/api/v1'));
  dio.httpClientAdapter = adapter;
  dio.interceptors.add(
    InterceptorsWrapper(
      onError: (err, handler) {
        handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            response: err.response,
            type: err.type,
            error: ApiException.fromDioException(err),
          ),
        );
      },
    ),
  );
  return dio;
}

void main() {
  group('RecoveryGuideDto & GuideEntity mapping', () {
    test('deserializes FastAPI RecoveryGuideOut and sorts steps ascending', () {
      final dto = RecoveryGuideDto.fromJson(_whatsappGuideJson());
      final entity = GuideEntity.fromDto(dto);

      expect(entity.id, '11111111-1111-1111-1111-111111111111');
      expect(entity.slug, 'whatsapp-google-drive-restore');
      expect(entity.platform, GuidePlatform.whatsapp);
      expect(entity.androidMinSdk, 26);
      expect(entity.steps, hasLength(2));
      expect(entity.steps.first.stepNumber, 1);
      expect(
        entity.steps.first.androidSettingsAction,
        'android.settings.SYNC_SETTINGS',
      );
      expect(entity.steps.last.stepNumber, 2);
      expect(entity.steps.last.androidSettingsAction, isNull);
    });
  });

  group('GuidesRepositoryImpl offline cache, reconciliation, & error handling', () {
    test(
      'caches fetched guides, updates in place without duplicates, and reconciles removed slugs',
      () async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);

        var serverGuides = [_whatsappGuideJson(), _androidGuideJson()];
        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path == '/guides') {
            final platformFilter = options.queryParameters['platform'];
            final filtered = platformFilter == null
                ? serverGuides
                : serverGuides
                      .where((g) => g['platform'] == platformFilter)
                      .toList();
            return _json(filtered, 200);
          }
          return _json({'detail': 'Not found'}, 404);
        });

        final repo = GuidesRepositoryImpl(
          api: GuidesApi(_buildMockDio(adapter)),
          local: GuidesLocalDataSource(db),
        );

        final firstFetch = await repo.fetchGuides();
        expect(firstFetch.isFromCache, isFalse);
        expect(firstFetch.guides, hasLength(2));
        expect(await db.select(db.cachedGuides).get(), hasLength(2));

        // Server updates WhatsApp title and unpublishes Android guide.
        serverGuides = [
          _whatsappGuideJson(
            title: 'Restore WhatsApp Chats (Updated)',
            updatedAt: '2026-12-18T12:00:00Z',
          ),
        ];
        final secondFetch = await repo.fetchGuides();
        expect(secondFetch.guides, hasLength(1));
        expect(
          secondFetch.guides.single.title,
          'Restore WhatsApp Chats (Updated)',
        );

        final stored = await db.select(db.cachedGuides).get();
        expect(stored, hasLength(1));
        expect(stored.single.title, 'Restore WhatsApp Chats (Updated)');
      },
    );

    test(
      'platform-scoped fetch keeps guides from other platforms in cache',
      () async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);

        final adapter = MockHttpClientAdapter((options, _) async {
          final p = options.queryParameters['platform'];
          if (p == 'whatsapp') {
            return _json([_whatsappGuideJson()], 200);
          }
          return _json([_whatsappGuideJson(), _androidGuideJson()], 200);
        });

        final repo = GuidesRepositoryImpl(
          api: GuidesApi(_buildMockDio(adapter)),
          local: GuidesLocalDataSource(db),
        );

        await repo.fetchGuides();
        expect(await db.select(db.cachedGuides).get(), hasLength(2));

        final waOnly = await repo.fetchGuides(platform: GuidePlatform.whatsapp);
        expect(waOnly.guides, hasLength(1));
        expect(await db.select(db.cachedGuides).get(), hasLength(2));
      },
    );

    test(
      'falls back to Drift cache offline and throws ApiException when cache is empty',
      () async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);

        var isOffline = true;
        final adapter = MockHttpClientAdapter((options, _) async {
          if (isOffline) {
            throw DioException.connectionError(
              requestOptions: options,
              reason: 'No internet connection',
            );
          }
          return _json([_whatsappGuideJson(), _androidGuideJson()], 200);
        });

        final repo = GuidesRepositoryImpl(
          api: GuidesApi(_buildMockDio(adapter)),
          local: GuidesLocalDataSource(db),
        );

        await expectLater(repo.fetchGuides(), throwsA(isA<ApiException>()));

        isOffline = false;
        final onlineResult = await repo.fetchGuides();
        expect(onlineResult.isFromCache, isFalse);
        expect(onlineResult.guides, hasLength(2));

        isOffline = true;
        final offlineResult = await repo.fetchGuides(
          platform: GuidePlatform.whatsapp,
        );
        expect(offlineResult.isFromCache, isTrue);
        expect(offlineResult.guides, hasLength(1));
        expect(offlineResult.guides.single.platform, GuidePlatform.whatsapp);
      },
    );

    test(
      'fetchGuideBySlug purges stale cached guide on 404 and falls back offline',
      () async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);

        var mode = 'online';
        final adapter = MockHttpClientAdapter((options, _) async {
          if (mode == 'offline') {
            throw DioException.connectionError(
              requestOptions: options,
              reason: 'Offline',
            );
          }
          if (mode == 'not_found') {
            return _json({'detail': 'Recovery guide not found.'}, 404);
          }
          return _json(_whatsappGuideJson(), 200);
        });

        final repo = GuidesRepositoryImpl(
          api: GuidesApi(_buildMockDio(adapter)),
          local: GuidesLocalDataSource(db),
        );

        final online = await repo.fetchGuideBySlug(
          'whatsapp-google-drive-restore',
        );
        expect(online, isNotNull);
        expect(online!.isFromCache, isFalse);

        mode = 'offline';
        final offline = await repo.fetchGuideBySlug(
          'whatsapp-google-drive-restore',
        );
        expect(offline, isNotNull);
        expect(offline!.isFromCache, isTrue);
        expect(offline.guide.steps, hasLength(2));

        mode = 'not_found';
        final deleted = await repo.fetchGuideBySlug(
          'whatsapp-google-drive-restore',
        );
        expect(deleted, isNull);
        expect(await db.select(db.cachedGuides).get(), isEmpty);
      },
    );

    test(
      'persists cached guides, bookmarks, and completed steps across SQLite reopen and isolates accounts',
      () async {
        final tempDir = Directory.systemTemp.createTempSync(
          'techhub_guides_reopen_',
        );
        addTearDown(() {
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        });
        final dbFile = File('${tempDir.path}/guides_cache.sqlite');

        final db1 = AppDatabase(NativeDatabase(dbFile));
        var activeOwner = 'user-a';
        final local1 = GuidesLocalDataSource(
          db1,
          readOwnerUserId: () => activeOwner,
        );
        final adapter = MockHttpClientAdapter(
          (options, _) async => _json([_whatsappGuideJson()], 200),
        );
        final repo1 = GuidesRepositoryImpl(
          api: GuidesApi(_buildMockDio(adapter)),
          local: local1,
        );

        final fetched = await repo1.fetchGuides();
        final guide = fetched.guides.single;
        expect(await repo1.toggleBookmark(guide), isTrue);
        final stepsAfterToggle = await repo1.toggleStepCompleted(guide.slug, 1);
        expect(stepsAfterToggle, equals({1}));

        // User B has isolated bookmarks and step progress.
        activeOwner = 'user-b';
        expect(await local1.watchBookmarkedSlugs().first, isEmpty);
        expect(await local1.watchCompletedSteps(guide.slug).first, isEmpty);
        await db1.close();

        // Reopen DB instance and verify User A data and offline cached guide survive.
        final db2 = AppDatabase(NativeDatabase(dbFile));
        addTearDown(db2.close);
        final local2 = GuidesLocalDataSource(
          db2,
          readOwnerUserId: () => 'user-a',
        );
        final offlineGuides = await local2.getCachedGuides();
        expect(offlineGuides, hasLength(1));
        expect(offlineGuides.single.slug, 'whatsapp-google-drive-restore');
        expect(
          await local2.watchBookmarkedSlugs().first,
          equals({'whatsapp-google-drive-restore'}),
        );
        expect(
          await local2
              .watchCompletedSteps('whatsapp-google-drive-restore')
              .first,
          equals({1}),
        );
      },
    );

    test(
      'caches English and Bengali translations independently and falls back cleanly offline',
      () async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);

        var offline = false;
        final adapter = MockHttpClientAdapter((options, _) async {
          if (offline) {
            throw DioException.connectionError(
              requestOptions: options,
              reason: 'Offline',
            );
          }
          final lang = options.queryParameters['lang']?.toString() ?? 'en';
          final base = _whatsappGuideJson();
          if (lang == 'bn') {
            base['title'] = 'WhatsApp চ্যাট রিস্টোর';
            base['requested_language'] = 'bn';
            base['actual_language'] = 'bn';
          }
          return _json(base, 200);
        });

        final repo = GuidesRepositoryImpl(
          api: GuidesApi(_buildMockDio(adapter)),
          local: GuidesLocalDataSource(db),
        );

        final en = await repo.fetchGuideBySlug(
          'whatsapp-google-drive-restore',
          languageCode: 'en',
        );
        final bn = await repo.fetchGuideBySlug(
          'whatsapp-google-drive-restore',
          languageCode: 'bn',
        );
        expect(en!.guide.actualLanguage, 'en');
        expect(bn!.guide.actualLanguage, 'bn');
        expect(await db.select(db.cachedGuides).get(), hasLength(2));

        // Offline Hindi lookup falls back cleanly to cached English row.
        offline = true;
        final fallbackHi = await repo.fetchGuideBySlug(
          'whatsapp-google-drive-restore',
          languageCode: 'hi',
        );
        expect(fallbackHi, isNotNull);
        expect(fallbackHi!.isFromCache, isTrue);
        expect(fallbackHi.guide.actualLanguage, 'en');
        expect(fallbackHi.guide.isFallbackLanguage, isTrue);
      },
    );

    test(
      'supports pagination (limit + 1) and authenticated remote bookmark/progress sync',
      () async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        final calls = <String>[];

        final adapter = MockHttpClientAdapter((options, _) async {
          calls.add('${options.method} ${options.path}');
          if (options.path == '/guides' && options.method == 'GET') {
            final limit = (options.queryParameters['limit'] as num?)?.toInt();
            // Return 2 items when limit=2 (limit=1 + 1 sentinel) -> hasMore=true.
            if (limit == 2) {
              return _json([_whatsappGuideJson(), _androidGuideJson()], 200);
            }
            return _json([_androidGuideJson()], 200);
          }
          if (options.path == '/guides/me/bookmarks') {
            return _json([
              {
                'id': 'bm-1',
                'guide_slug': 'whatsapp-google-drive-restore',
                'created_at': '2026-12-18T10:00:00Z',
              },
            ], 200);
          }
          if (options.path == '/guides/me/progress') {
            return _json([
              {
                'guide_slug': 'whatsapp-google-drive-restore',
                'completed_steps': [1, 2],
                'updated_at': '2026-12-18T10:00:00Z',
              },
            ], 200);
          }
          if (options.path.endsWith('/bookmark')) {
            return _json({
              'id': 'bm-2',
              'guide_slug': 'android-storage-recovery',
              'created_at': '2026-12-18T12:00:00Z',
            }, 200);
          }
          if (options.path.endsWith('/progress')) {
            return _json({
              'guide_slug': 'android-storage-recovery',
              'completed_steps': [1],
              'updated_at': '2026-12-18T12:00:00Z',
            }, 200);
          }
          return _json({}, 200);
        });

        final local = GuidesLocalDataSource(
          db,
          readOwnerUserId: () => 'user-1',
        );
        final repo = GuidesRepositoryImpl(
          api: GuidesApi(_buildMockDio(adapter)),
          local: local,
          isAuthenticated: () => true,
        );

        final page1 = await repo.fetchGuides(limit: 1, offset: 0);
        expect(page1.guides, hasLength(1));
        expect(page1.hasMore, isTrue);

        await repo.syncUserGuideStateIfAuthenticated();
        expect(
          await local.watchBookmarkedSlugs().first,
          contains('whatsapp-google-drive-restore'),
        );
        expect(
          await local
              .watchCompletedSteps('whatsapp-google-drive-restore')
              .first,
          equals({1, 2}),
        );

        final stepRes = await repo.toggleStepCompleted(
          'android-storage-recovery',
          1,
        );
        expect(stepRes, equals({1}));
        expect(
          calls,
          contains('PUT /guides/android-storage-recovery/progress'),
        );
      },
    );
  });
}
