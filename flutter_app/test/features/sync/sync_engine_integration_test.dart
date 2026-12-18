import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:techhub_app/core/storage/app_database.dart'
    show AppDatabase, guestOwnerUserId;
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/features/favorites/data/drift_favorites_repository.dart';
import 'package:techhub_app/features/favorites/domain/favorite_tool.dart';
import 'package:techhub_app/features/history/data/drift_history_repository.dart';
import 'package:techhub_app/features/notes/data/drift_notes_repository.dart';
import 'package:techhub_app/features/sync/data/connectivity_monitor.dart';
import 'package:techhub_app/features/sync/data/sync_api.dart';
import 'package:techhub_app/features/sync/data/sync_engine.dart';
import 'package:techhub_app/features/sync/data/sync_queue_repository.dart';
import 'package:techhub_app/features/sync/domain/sync_status.dart';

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

class _MutableConnectivity implements ConnectivityMonitor {
  _MutableConnectivity({this.online = true});

  bool online;

  @override
  Future<bool> checkIsOnline() async => online;

  @override
  Stream<bool> watchIsOnline() => Stream<bool>.value(online);
}

SyncApi _createSyncApi(MockHttpClientAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'http://10.0.2.2:8000/api/v1'));
  dio.httpClientAdapter = adapter;
  return SyncApi(dio);
}

void main() {
  group('SyncEngine integration tests', () {
    test(
      'persists offline favorite across SQLite reopen and syncs when back online',
      () async {
        final tempDir = Directory.systemTemp.createTempSync(
          'techhub_sync_restart_',
        );
        addTearDown(() {
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        });
        final dbFile = File('${tempDir.path}/sync_restart.sqlite');

        // Session 1: authenticated user adds favorite while offline.
        final db1 = AppDatabase(NativeDatabase(dbFile));
        final queue1 = DriftSyncQueueRepository(db1);
        final favRepo1 = DriftFavoritesRepository(
          db1,
          readOwnerUserId: () => 'user-1',
          syncQueue: queue1,
        );

        await favRepo1.addFavorite(
          FavoriteTool(
            slug: 'gst-calculator',
            toolName: 'GST Calculator',
            shortDescription: 'Tax calculator',
            iconName: 'calculate',
            executionMode: ToolExecutionMode.offline,
            isPremium: false,
            createdAt: DateTime.utc(2026, 12, 18, 10, 0),
          ),
        );
        expect(
          await queue1.getPendingOperations(ownerUserId: 'user-1'),
          hasLength(1),
        );
        await db1.close();

        // App restart (reopen SQLite file) while still offline first, then reconnect.
        final db2 = AppDatabase(NativeDatabase(dbFile));
        addTearDown(db2.close);
        final queue2 = DriftSyncQueueRepository(db2);
        final connectivity = _MutableConnectivity(online: false);
        final calls = <String>[];

        final adapter = MockHttpClientAdapter((options, _) async {
          calls.add('${options.method} ${options.path}');
          if (options.path.endsWith('/sync/notes')) {
            return _json(<dynamic>[], 200);
          }
          if (options.path.endsWith('/sync/favorites') &&
              options.method == 'PUT') {
            return _json({
              'id': 'fav-srv-1',
              'target_type': 'tool',
              'target_id': 'gst-calculator',
              'label': 'GST Calculator',
              'created_at': '2026-12-18T10:00:00Z',
            }, 200);
          }
          if (options.path.endsWith('/sync/favorites') &&
              options.method == 'GET') {
            return _json([
              {
                'id': 'fav-srv-1',
                'target_type': 'tool',
                'target_id': 'gst-calculator',
                'label': 'GST Calculator',
                'created_at': '2026-12-18T10:00:00Z',
              },
            ], 200);
          }
          return _json(<dynamic>[], 200);
        });

        final engine = SyncEngine(
          db: db2,
          queue: queue2,
          api: _createSyncApi(adapter),
          connectivity: connectivity,
          readActiveOwnerUserId: () => 'user-1',
        );

        final offlineResult = await engine.synchronize();
        expect(offlineResult.status, SyncCycleStatus.offline);
        expect(calls, isEmpty);
        expect(
          await queue2.getPendingOperations(ownerUserId: 'user-1'),
          hasLength(1),
        );

        // Network returns -> sync pushes and clears queue.
        connectivity.online = true;
        final onlineResult = await engine.synchronize();
        expect(onlineResult.status, SyncCycleStatus.synced);
        expect(onlineResult.syncedCount, 1);
        expect(calls, contains('PUT /sync/favorites'));
        expect(
          await queue2.getPendingOperations(ownerUserId: 'user-1'),
          isEmpty,
        );

        final syncedFavs = await DriftFavoritesRepository(
          db2,
          readOwnerUserId: () => 'user-1',
        ).getFavorites();
        expect(syncedFavs.single.syncStatus, RecordSyncState.synced);
      },
    );

    test(
      'handles note conflicts without silent overwrite and syncs tombstones cleanly',
      () async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        final queue = DriftSyncQueueRepository(db);
        final notesRepo = DriftNotesRepository(
          db: db,
          readOwnerUserId: () => 'user-1',
          syncQueue: queue,
        );

        var serverTitle = 'Initial Server Note';
        var serverUpdatedAt = '2026-12-18T10:00:00Z';
        var serverDeleted = false;
        final batchPayloads = <List<dynamic>>[];

        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path.endsWith('/sync/notes') && options.method == 'GET') {
            return _json([
              {
                'id': 'srv-note-1',
                'client_id': 'note-1',
                'title': serverTitle,
                'content': 'Server body',
                'color_hex': '#FFFFFF',
                'is_pinned': false,
                'is_archived': false,
                'is_deleted': serverDeleted,
                'created_at': '2026-12-18T09:50:00Z',
                'updated_at': serverUpdatedAt,
              },
            ], 200);
          }
          if (options.path.endsWith('/sync/notes/batch')) {
            final body = options.data as Map<String, dynamic>;
            final list = body['notes'] as List<dynamic>;
            batchPayloads.add(list);
            final first = list.first as Map<String, dynamic>;
            serverTitle = first['title'] as String;
            serverDeleted = first['is_deleted'] as bool? ?? false;
            serverUpdatedAt = '2026-12-18T10:20:00Z';
            return _json([
              {
                'id': 'srv-note-1',
                'client_id': first['client_id'],
                'title': serverTitle,
                'content': first['content'],
                'color_hex': '#FFFFFF',
                'is_pinned': first['is_pinned'] ?? false,
                'is_archived': false,
                'is_deleted': serverDeleted,
                'created_at': '2026-12-18T09:50:00Z',
                'updated_at': serverUpdatedAt,
              },
            ], 200);
          }
          return _json(<dynamic>[], 200);
        });

        final engine = SyncEngine(
          db: db,
          queue: queue,
          api: _createSyncApi(adapter),
          connectivity: _MutableConnectivity(online: true),
          readActiveOwnerUserId: () => 'user-1',
        );

        // 1. Initial sync pulls Initial Server Note from server.
        await engine.synchronize();
        var notes = await notesRepo.getNotes();
        expect(notes.single.title, 'Initial Server Note');
        expect(notes.single.syncStatus, RecordSyncState.synced);

        // 2. Edit locally while another device also updated the server newer!
        await notesRepo.saveNote(
          id: 'note-1',
          title: 'Local Offline Edit',
          content: 'Local body',
        );
        serverTitle = 'Newer Remote Note';
        serverUpdatedAt = '2026-12-18T10:10:00Z';

        final conflictOutcome = await engine.synchronize();
        expect(conflictOutcome.conflictCount, 1);
        // Verify newer server note was NOT overwritten!
        expect(batchPayloads, isEmpty);

        notes = await notesRepo.getNotes();
        expect(notes.single.syncStatus, RecordSyncState.conflict);
        expect(notes.single.conflictServerTitle, 'Newer Remote Note');

        // 3. Resolve choosing Keep Local -> pushes cleanly on next sync!
        await notesRepo.resolveConflictKeepLocal('note-1');
        final resolvedOutcome = await engine.synchronize();
        expect(resolvedOutcome.status, SyncCycleStatus.synced);
        expect(batchPayloads, hasLength(1));
        expect(serverTitle, 'Local Offline Edit');

        // 4. Delete synced note -> tombstone synced via batch with is_deleted=true!
        await notesRepo.deleteNote('note-1');
        expect(await notesRepo.getNotes(), isEmpty);
        final deleteOutcome = await engine.synchronize();
        expect(deleteOutcome.status, SyncCycleStatus.synced);
        expect(serverDeleted, isTrue);
      },
    );

    test(
      'retries transient 503 with backoff, marks 422 permanent, pauses on 401, and aborts on account change',
      () async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        final queue = DriftSyncQueueRepository(db);
        final favRepo = DriftFavoritesRepository(
          db,
          readOwnerUserId: () => 'user-1',
          syncQueue: queue,
        );

        await favRepo.addFavorite(
          FavoriteTool(
            slug: 'gst-calculator',
            toolName: 'GST Calculator',
            shortDescription: '',
            iconName: 'calculate',
            executionMode: ToolExecutionMode.offline,
            isPremium: false,
            createdAt: DateTime.utc(2026, 12, 18, 10, 0),
          ),
        );

        var statusCode = 503;
        var activeOwner = 'user-1';
        var httpCalls = 0;

        final adapter = MockHttpClientAdapter((options, _) async {
          httpCalls++;
          if (options.path.endsWith('/sync/notes') && options.method == 'GET') {
            if (statusCode == 401) {
              return _json({
                'error': {'code': 'UNAUTHORIZED', 'message': 'Expired'},
              }, 401);
            }
            if (activeOwner == 'switch-during-call') {
              activeOwner = 'user-2';
            }
            return _json(<dynamic>[], 200);
          }
          if (options.path.endsWith('/sync/favorites') &&
              options.method == 'PUT') {
            if (statusCode != 200) {
              return _json({
                'error': {'code': 'ERR_$statusCode', 'message': 'Failed'},
              }, statusCode);
            }
            return _json({
              'id': 'fav-1',
              'target_type': 'tool',
              'target_id': 'gst-calculator',
              'label': 'GST Calculator',
              'created_at': '2026-12-18T10:00:00Z',
            }, 200);
          }
          return _json(<dynamic>[], 200);
        });

        final engine = SyncEngine(
          db: db,
          queue: queue,
          api: _createSyncApi(adapter),
          connectivity: _MutableConnectivity(online: true),
          readActiveOwnerUserId: () => activeOwner,
        );

        // Transient 503 -> retryCount increments to 1 and schedules future nextRetryAt.
        final fail503 = await engine.synchronize();
        expect(fail503.status, SyncCycleStatus.partialFailure);
        final deferred = await queue.getPendingOperations(
          ownerUserId: 'user-1',
          includeDeferredRetries: true,
        );
        expect(deferred.single.retryCount, 1);
        expect(deferred.single.nextRetryAt, isNotNull);

        // 401 -> authRequired pause without discarding operation!
        statusCode = 401;
        final authPaused = await engine.synchronize(
          includeDeferredRetries: true,
        );
        expect(authPaused.status, SyncCycleStatus.authRequired);
        expect(
          await queue.getPendingOperations(
            ownerUserId: 'user-1',
            includeDeferredRetries: true,
          ),
          hasLength(1),
        );

        // Guest guard -> 0 HTTP requests!
        final priorCalls = httpCalls;
        activeOwner = guestOwnerUserId;
        final guestOutcome = await engine.synchronize();
        expect(guestOutcome.status, SyncCycleStatus.localOnly);
        expect(httpCalls, priorCalls);

        // Mid-flight account change aborts safely without writing into user-2.
        statusCode = 200;
        activeOwner = 'switch-during-call';
        // Ensure user-1 has op or use existing queue for 'switch-during-call':
        final abortOutcome = await engine.synchronize();
        expect(abortOutcome.status, SyncCycleStatus.abortedAccountChanged);

        // 422 permanent failure -> moves to failedPermanent, then retryFailed recovers on 200.
        activeOwner = 'user-1';
        statusCode = 422;
        final fail422 = await engine.synchronize(includeDeferredRetries: true);
        expect(fail422.status, SyncCycleStatus.partialFailure);
        expect(
          await queue.getPendingOperations(
            ownerUserId: 'user-1',
            includeDeferredRetries: true,
          ),
          isEmpty,
        );

        await queue.resetFailedOperations(ownerUserId: 'user-1');
        statusCode = 200;
        final recovered = await engine.synchronize();
        expect(recovered.status, SyncCycleStatus.synced);
      },
    );

    test(
      'isolates partial item failure, pulls remote history, tracks cursor & lastAttemptAt, and syncs preferences',
      () async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        final queue = DriftSyncQueueRepository(db);
        final favRepo = DriftFavoritesRepository(
          db,
          readOwnerUserId: () => 'user-1',
          syncQueue: queue,
        );
        final historyRepo = DriftHistoryRepository(
          db: db,
          readOwnerUserId: () => 'user-1',
          syncQueue: queue,
        );

        await favRepo.addFavorite(
          FavoriteTool(
            slug: 'bad-tool-fav',
            toolName: 'Bad Tool',
            shortDescription: '',
            iconName: 'build',
            executionMode: ToolExecutionMode.offline,
            isPremium: false,
            createdAt: DateTime.utc(2026, 12, 18, 9, 0),
          ),
        );
        await favRepo.addFavorite(
          FavoriteTool(
            slug: 'good-tool-fav',
            toolName: 'Good Tool',
            shortDescription: '',
            iconName: 'build',
            executionMode: ToolExecutionMode.offline,
            isPremium: false,
            createdAt: DateTime.utc(2026, 12, 18, 9, 1),
          ),
        );

        String? appliedTheme;
        String? appliedLang;
        final sinceParamsSeen = <String, String?>{};

        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path.endsWith('/sync/notes') && options.method == 'GET') {
            sinceParamsSeen['notes'] = options.queryParameters['since']
                ?.toString();
            return _json(<dynamic>[], 200);
          }
          if (options.path.endsWith('/sync/favorites') &&
              options.method == 'PUT') {
            final body = options.data as Map<String, dynamic>;
            if (body['target_id'] == 'bad-tool-fav') {
              return _json({
                'error': {
                  'code': 'VALIDATION_ERROR',
                  'message': 'Invalid slug',
                },
              }, 422);
            }
            return _json({
              'id': 'fav-good',
              'target_type': 'tool',
              'target_id': body['target_id'],
              'label': body['label'],
              'created_at': '2026-12-18T09:01:00Z',
              'updated_at': '2026-12-18T09:01:00Z',
            }, 200);
          }
          if (options.path.endsWith('/sync/favorites') &&
              options.method == 'GET') {
            return _json([
              {
                'id': 'fav-good',
                'target_type': 'tool',
                'target_id': 'good-tool-fav',
                'label': 'Good Tool',
                'created_at': '2026-12-18T09:01:00Z',
                'updated_at': '2026-12-18T09:01:00Z',
              },
            ], 200);
          }
          if (options.path.endsWith('/sync/history') &&
              options.method == 'GET') {
            sinceParamsSeen['history'] = options.queryParameters['since']
                ?.toString();
            return _json({
              'items': [
                {
                  'id': 'hist-remote-1',
                  'client_op_id': 'remote-op-99',
                  'tool_slug': 'upi-qr-generator',
                  'action_label': 'Generated UPI QR',
                  'file_count': 1,
                  'bytes_processed': 0,
                  'bytes_saved': 0,
                  'duration_ms': 42,
                  'metadata_json': <String, dynamic>{},
                  'created_at': '2026-12-18T11:30:00Z',
                },
              ],
              'total': 1,
              'limit': 50,
              'offset': 0,
            }, 200);
          }
          if (options.path.endsWith('/users/me/preferences') &&
              options.method == 'GET') {
            return _json({
              'theme_mode': 'dark',
              'language_code': 'bn',
              'default_pdf_quality': 'balanced',
              'default_image_quality': 85,
              'notifications_enabled': true,
              'analytics_opt_in': true,
              'updated_at': '2026-12-18T11:35:00Z',
            }, 200);
          }
          return _json(<dynamic>[], 200);
        });

        final engine = SyncEngine(
          db: db,
          queue: queue,
          api: _createSyncApi(adapter),
          connectivity: _MutableConnectivity(online: true),
          readActiveOwnerUserId: () => 'user-1',
          onRemotePreferencesPulled: (prefs) async {
            appliedTheme = prefs.themeMode;
            appliedLang = prefs.languageCode;
          },
        );

        final first = await engine.synchronize();
        // Item #1 (422) failed permanently, BUT item #2, history pull, and prefs pull STILL succeeded!
        expect(first.status, SyncCycleStatus.partialFailure);
        expect(first.syncedCount, 1);
        expect(appliedTheme, 'dark');
        expect(appliedLang, 'bn');

        final logs = await historyRepo.getExecutionLogs();
        expect(logs, hasLength(1));
        expect(logs.single.slug, 'upi-qr-generator');

        // Verify bad-tool-fav op recorded lastAttemptAt.
        final failedRows = await db.select(db.syncOperations).get();
        expect(failedRows.single.lastAttemptAt, isNotNull);

        // Cancel bad item and run clean sync -> saves lastSyncCursor and sends ?since= next time.
        await queue.clearOwnerOperations('user-1');
        final clean = await engine.synchronize();
        expect(clean.status, SyncCycleStatus.synced);
        expect(await queue.getSyncCursor('user-1'), isNotNull);

        await engine.synchronize();
        expect(sinceParamsSeen['notes'], isNotNull);
        expect(sinceParamsSeen['history'], isNotNull);
      },
    );
  });
}
