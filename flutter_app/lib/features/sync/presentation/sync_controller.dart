import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:techhub_app/core/localization/locale_controller.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/core/storage/app_database.dart'
    show guestOwnerUserId;
import 'package:techhub_app/core/storage/database_providers.dart';
import 'package:techhub_app/core/theme/theme_controller.dart';
import 'package:techhub_app/features/auth/domain/auth_state.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/catalog_bootstrap_controller.dart';
import 'package:techhub_app/features/sync/data/connectivity_monitor.dart';
import 'package:techhub_app/features/sync/data/sync_engine.dart';
import 'package:techhub_app/features/sync/data/sync_queue_repository.dart';
import 'package:techhub_app/features/sync/domain/sync_operation.dart';
import 'package:techhub_app/features/sync/domain/sync_repository.dart';
import 'package:techhub_app/features/sync/domain/sync_status.dart';

part 'sync_controller.g.dart';

@Riverpod(keepAlive: true)
ConnectivityMonitor connectivityMonitor(Ref ref) {
  final isFlutterTest =
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
  return isFlutterTest
      ? const StaticConnectivityMonitor(isOnline: true)
      : ConnectivityPlusMonitor();
}

@Riverpod(keepAlive: true)
SyncQueueRepository syncQueueRepository(Ref ref) {
  return DriftSyncQueueRepository(ref.watch(appDatabaseProvider));
}

/// Active local storage scope (`user.id` when authenticated, `'guest'` otherwise).
@Riverpod(keepAlive: true)
String activeOwnerUserId(Ref ref) {
  final authState = ref.watch(authControllerProvider);
  if (authState.isAuthenticated && authState.user != null) {
    return authState.user!.id;
  }
  return guestOwnerUserId;
}

@Riverpod(keepAlive: true)
SyncEngine syncEngine(Ref ref) {
  return SyncEngine(
    db: ref.watch(appDatabaseProvider),
    queue: ref.watch(syncQueueRepositoryProvider),
    api: ref.watch(syncApiProvider),
    connectivity: ref.watch(connectivityMonitorProvider),
    readActiveOwnerUserId: () => ref.read(activeOwnerUserIdProvider),
    readCatalogBootstrap: () =>
        ref.read(catalogBootstrapControllerProvider).asData?.value,
    onRemotePreferencesPulled: (remote) async {
      if (!ref.mounted) return;
      final syncNotifier = ref.read(syncControllerProvider.notifier);
      await syncNotifier.applyRemotePreferences(
        themeMode: remote.themeMode,
        languageCode: remote.languageCode,
      );
    },
  );
}

@Riverpod(keepAlive: true)
class SyncController extends _$SyncController {
  bool _isSyncing = false;
  bool _isOnline = true;
  bool _suppressPreferenceEnqueue = false;
  Timer? _retryTimer;
  SyncCycleOutcome? _lastOutcome;
  SyncQueueSummary _latestSummary = const SyncQueueSummary(
    pendingCount: 0,
    failedCount: 0,
    conflictCount: 0,
  );

  @override
  SyncState build() {
    final authState = ref.watch(authControllerProvider);
    final connectivity = ref.watch(connectivityMonitorProvider);
    final queueRepo = ref.watch(syncQueueRepositoryProvider);

    _isSyncing = false;
    _lastOutcome = null;
    _retryTimer?.cancel();
    _retryTimer = null;
    _latestSummary = const SyncQueueSummary(
      pendingCount: 0,
      failedCount: 0,
      conflictCount: 0,
    );

    final connectivitySub = connectivity.watchIsOnline().listen((online) {
      final wasOffline = !_isOnline;
      _isOnline = online;
      _recomputeState();
      if (wasOffline && online) {
        unawaited(syncNow());
      }
    });

    unawaited(
      connectivity.checkIsOnline().then((online) {
        if (!ref.mounted) return;
        _isOnline = online;
        _recomputeState();
      }),
    );

    final owner = authState.isAuthenticated && authState.user != null
        ? authState.user!.id
        : guestOwnerUserId;

    final queueSummarySub = queueRepo.watchSummary(owner).listen((summary) {
      if (!ref.mounted) return;
      final hadPendingIncrease =
          summary.pendingCount > _latestSummary.pendingCount;
      _latestSummary = summary;
      _recomputeState();
      if (hadPendingIncrease &&
          authState.isAuthenticated &&
          _isOnline &&
          !_isSyncing) {
        unawaited(syncNow());
      } else if (summary.pendingCount > 0 && authState.isAuthenticated) {
        unawaited(_scheduleNextDeferredRetry(owner));
      }
    });

    ref.listen<ThemeMode>(themeControllerProvider, (prev, next) {
      if (prev != next && !_suppressPreferenceEnqueue) {
        unawaited(_enqueuePreferenceChange(owner, themeMode: next.name));
      }
    });

    ref.listen<Locale>(localeControllerProvider, (prev, next) {
      if (prev?.languageCode != next.languageCode &&
          !_suppressPreferenceEnqueue) {
        unawaited(
          _enqueuePreferenceChange(owner, languageCode: next.languageCode),
        );
      }
    });

    final lifecycleListener = AppLifecycleListener(
      onResume: () {
        if (ref.mounted && ref.read(authControllerProvider).isAuthenticated) {
          unawaited(syncNow());
        }
      },
    );

    ref.onDispose(() {
      _retryTimer?.cancel();
      connectivitySub.cancel();
      queueSummarySub.cancel();
      lifecycleListener.dispose();
    });

    if (authState.isAuthenticated) {
      Future.microtask(() {
        if (ref.mounted) {
          unawaited(syncNow());
        }
      });
    }

    return _deriveState(authState);
  }

  Future<void> _enqueuePreferenceChange(
    String owner, {
    String? themeMode,
    String? languageCode,
  }) async {
    if (owner == guestOwnerUserId || owner.trim().isEmpty || !ref.mounted) {
      return;
    }
    final activeTheme = themeMode ?? ref.read(themeControllerProvider).name;
    final activeLang =
        languageCode ?? ref.read(localeControllerProvider).languageCode;
    await ref
        .read(syncQueueRepositoryProvider)
        .enqueueOperation(
          SyncOperationRecord(
            operationId: SyncUuid.v4(),
            ownerUserId: owner,
            entityType: SyncEntityType.preference,
            entityId: 'user-preferences',
            operationType: SyncOperationType.update,
            payloadJson: jsonEncode({
              'theme_mode': activeTheme,
              'language_code': activeLang,
            }),
            createdAt: DateTime.now().toUtc(),
            retryCount: 0,
            status: SyncOperationStatus.pending,
          ),
        );
  }

  /// Applies server preferences safely without triggering a redundant outgoing sync op.
  Future<void> applyRemotePreferences({
    required String themeMode,
    required String languageCode,
  }) async {
    if (!ref.mounted) return;
    _suppressPreferenceEnqueue = true;
    try {
      final parsedTheme = switch (themeMode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
      await ref
          .read(themeControllerProvider.notifier)
          .setThemeMode(parsedTheme);
      await ref
          .read(localeControllerProvider.notifier)
          .setLocale(Locale(languageCode));
    } finally {
      _suppressPreferenceEnqueue = false;
    }
  }

  Future<void> _scheduleNextDeferredRetry(String owner) async {
    if (!ref.mounted) return;
    final nextRetry = await ref
        .read(syncQueueRepositoryProvider)
        .getNextRetryAt(owner);
    if (!ref.mounted || nextRetry == null) return;

    final delay = nextRetry.toUtc().difference(DateTime.now().toUtc());
    _retryTimer?.cancel();
    if (delay <= Duration.zero) {
      if (_isOnline && !_isSyncing) {
        unawaited(syncNow());
      }
      return;
    }
    // Cap active timer safely to avoid excessive wait scheduling in tests/idle sessions.
    final clampedDelay = delay > const Duration(minutes: 10)
        ? const Duration(minutes: 10)
        : delay;
    _retryTimer = Timer(clampedDelay, () {
      if (ref.mounted &&
          ref.read(authControllerProvider).isAuthenticated &&
          _isOnline &&
          !_isSyncing) {
        unawaited(syncNow());
      }
    });
  }

  Future<SyncCycleOutcome> syncNow({
    bool includeDeferredRetries = false,
  }) async {
    final authState = ref.read(authControllerProvider);
    if (authState.status == AuthStatus.sessionExpired) {
      _recomputeState();
      return const SyncCycleOutcome(status: SyncCycleStatus.authRequired);
    }
    if (!authState.isAuthenticated || authState.user == null) {
      _recomputeState();
      return const SyncCycleOutcome(status: SyncCycleStatus.localOnly);
    }

    if (_isSyncing) {
      return ref.read(syncEngineProvider).synchronize();
    }

    _retryTimer?.cancel();
    _retryTimer = null;
    _isSyncing = true;
    _lastOutcome = null;
    _recomputeState();

    try {
      final outcome = await ref
          .read(syncEngineProvider)
          .synchronize(includeDeferredRetries: includeDeferredRetries);
      if (!ref.mounted) return outcome;
      _isSyncing = false;
      _lastOutcome = outcome;
      _recomputeState(lastOutcome: outcome);
      if (outcome.status == SyncCycleStatus.partialFailure) {
        unawaited(_scheduleNextDeferredRetry(authState.user!.id));
      }
      return outcome;
    } catch (_) {
      _isSyncing = false;
      const outcome = SyncCycleOutcome(status: SyncCycleStatus.partialFailure);
      _lastOutcome = outcome;
      if (ref.mounted) {
        _recomputeState(lastOutcome: outcome);
      }
      return outcome;
    }
  }

  /// Explicit manual retry of failed/deferred queue operations.
  Future<SyncCycleOutcome> retryFailed() =>
      syncNow(includeDeferredRetries: true);

  void _recomputeState({SyncCycleOutcome? lastOutcome}) {
    if (!ref.mounted) return;
    final authState = ref.read(authControllerProvider);
    state = _deriveState(authState, lastOutcome: lastOutcome ?? _lastOutcome);
  }

  SyncState _deriveState(AuthState authState, {SyncCycleOutcome? lastOutcome}) {
    if (authState.status == AuthStatus.sessionExpired) {
      return SyncState(
        status: SyncOverallStatus.authRequired,
        isOnline: _isOnline,
        pendingCount: _latestSummary.pendingCount,
        failedCount: _latestSummary.failedCount,
        conflictCount: _latestSummary.conflictCount,
        lastSyncedAt: _latestSummary.lastSyncedAt,
        lastErrorCode: lastOutcome?.errorCode ?? _latestSummary.lastErrorCode,
        lastErrorMessage: lastOutcome?.errorMessage,
      );
    }

    if (!authState.isAuthenticated || authState.user == null) {
      return SyncState(
        status: SyncOverallStatus.localOnly,
        isOnline: _isOnline,
      );
    }

    if (_isSyncing) {
      return SyncState(
        status: SyncOverallStatus.synchronizing,
        isOnline: _isOnline,
        pendingCount: _latestSummary.pendingCount,
        failedCount: _latestSummary.failedCount,
        conflictCount: _latestSummary.conflictCount,
        lastSyncedAt: _latestSummary.lastSyncedAt,
      );
    }

    if (lastOutcome?.status == SyncCycleStatus.authRequired) {
      return SyncState(
        status: SyncOverallStatus.authRequired,
        isOnline: _isOnline,
        pendingCount: _latestSummary.pendingCount,
        failedCount: _latestSummary.failedCount,
        conflictCount: _latestSummary.conflictCount,
        lastSyncedAt: _latestSummary.lastSyncedAt,
        lastErrorCode: lastOutcome?.errorCode,
        lastErrorMessage: lastOutcome?.errorMessage,
      );
    }

    if (_latestSummary.failedCount > 0 ||
        _latestSummary.conflictCount > 0 ||
        lastOutcome?.status == SyncCycleStatus.partialFailure) {
      return SyncState(
        status: SyncOverallStatus.failed,
        isOnline: _isOnline,
        pendingCount: _latestSummary.pendingCount,
        failedCount: _latestSummary.failedCount,
        conflictCount: _latestSummary.conflictCount,
        lastSyncedAt: _latestSummary.lastSyncedAt,
        lastErrorCode: lastOutcome?.errorCode ?? _latestSummary.lastErrorCode,
        lastErrorMessage: lastOutcome?.errorMessage,
      );
    }

    if (_latestSummary.pendingCount > 0) {
      return SyncState(
        status: SyncOverallStatus.pending,
        isOnline: _isOnline,
        pendingCount: _latestSummary.pendingCount,
        failedCount: _latestSummary.failedCount,
        conflictCount: _latestSummary.conflictCount,
        lastSyncedAt: _latestSummary.lastSyncedAt,
      );
    }

    if (_latestSummary.lastSyncedAt != null) {
      return SyncState(
        status: SyncOverallStatus.synced,
        isOnline: _isOnline,
        lastSyncedAt: _latestSummary.lastSyncedAt,
      );
    }

    return SyncState(status: SyncOverallStatus.pending, isOnline: _isOnline);
  }
}
