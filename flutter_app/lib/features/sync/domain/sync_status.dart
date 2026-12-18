import 'package:flutter/foundation.dart';

/// User-visible synchronization lifecycle state.
enum SyncOverallStatus {
  localOnly,
  authRequired,
  pending,
  synchronizing,
  synced,
  failed,
}

/// Per-record sync status persisted alongside local rows.
enum RecordSyncState {
  localOnly,
  pending,
  synced,
  conflict,
  failed;

  static RecordSyncState fromStorage(String raw) {
    return switch (raw) {
      'pending' => RecordSyncState.pending,
      'synced' => RecordSyncState.synced,
      'conflict' => RecordSyncState.conflict,
      'failed' => RecordSyncState.failed,
      _ => RecordSyncState.localOnly,
    };
  }
}

@immutable
class SyncQueueSummary {
  const SyncQueueSummary({
    required this.pendingCount,
    required this.failedCount,
    required this.conflictCount,
    this.lastSyncedAt,
    this.lastSyncCursor,
    this.lastErrorCode,
  });

  final int pendingCount;
  final int failedCount;
  final int conflictCount;
  final DateTime? lastSyncedAt;
  final String? lastSyncCursor;
  final String? lastErrorCode;
}

@immutable
class SyncState {
  const SyncState({
    required this.status,
    required this.isOnline,
    this.pendingCount = 0,
    this.failedCount = 0,
    this.conflictCount = 0,
    this.lastSyncedAt,
    this.lastErrorCode,
    this.lastErrorMessage,
  });

  final SyncOverallStatus status;
  final bool isOnline;
  final int pendingCount;
  final int failedCount;
  final int conflictCount;
  final DateTime? lastSyncedAt;
  final String? lastErrorCode;
  final String? lastErrorMessage;

  SyncState copyWith({
    SyncOverallStatus? status,
    bool? isOnline,
    int? pendingCount,
    int? failedCount,
    int? conflictCount,
    DateTime? lastSyncedAt,
    String? lastErrorCode,
    String? lastErrorMessage,
    bool clearError = false,
  }) {
    return SyncState(
      status: status ?? this.status,
      isOnline: isOnline ?? this.isOnline,
      pendingCount: pendingCount ?? this.pendingCount,
      failedCount: failedCount ?? this.failedCount,
      conflictCount: conflictCount ?? this.conflictCount,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      lastErrorCode: clearError ? null : (lastErrorCode ?? this.lastErrorCode),
      lastErrorMessage: clearError
          ? null
          : (lastErrorMessage ?? this.lastErrorMessage),
    );
  }
}
