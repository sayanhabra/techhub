import 'dart:math';

import 'package:flutter/foundation.dart';

enum SyncEntityType {
  favorite,
  note,
  history,
  preference;

  static SyncEntityType fromStorage(String raw) {
    return switch (raw) {
      'favorite' => SyncEntityType.favorite,
      'note' => SyncEntityType.note,
      'history' => SyncEntityType.history,
      'preference' => SyncEntityType.preference,
      _ => throw ArgumentError.value(raw, 'raw', 'Unknown SyncEntityType'),
    };
  }
}

enum SyncOperationType {
  create,
  update,
  upsert,
  delete,
  clear;

  static SyncOperationType fromStorage(String raw) {
    return switch (raw) {
      'create' => SyncOperationType.create,
      'update' => SyncOperationType.update,
      'upsert' => SyncOperationType.upsert,
      'delete' => SyncOperationType.delete,
      'clear' => SyncOperationType.clear,
      _ => throw ArgumentError.value(raw, 'raw', 'Unknown SyncOperationType'),
    };
  }
}

enum SyncOperationStatus {
  pending,
  inProgress,
  completed,
  failedPermanent;

  static SyncOperationStatus fromStorage(String raw) {
    return switch (raw) {
      'pending' => SyncOperationStatus.pending,
      'inProgress' => SyncOperationStatus.inProgress,
      'completed' => SyncOperationStatus.completed,
      'failedPermanent' => SyncOperationStatus.failedPermanent,
      _ => SyncOperationStatus.pending,
    };
  }
}

/// Durable queued synchronization mutation scoped to a specific [ownerUserId].
@immutable
class SyncOperationRecord {
  const SyncOperationRecord({
    required this.operationId,
    required this.ownerUserId,
    required this.entityType,
    required this.entityId,
    required this.operationType,
    required this.payloadJson,
    required this.createdAt,
    this.lastAttemptAt,
    required this.retryCount,
    this.nextRetryAt,
    this.lastErrorCode,
    required this.status,
  });

  final String operationId;
  final String ownerUserId;
  final SyncEntityType entityType;
  final String entityId;
  final SyncOperationType operationType;
  final String payloadJson;
  final DateTime createdAt;
  final DateTime? lastAttemptAt;
  final int retryCount;
  final DateTime? nextRetryAt;
  final String? lastErrorCode;
  final SyncOperationStatus status;
}

/// Generates cryptographically random RFC 4122 v4 UUIDs for idempotent operations.
abstract final class SyncUuid {
  static final Random _random = Random.secure();

  static String v4() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    String hex(int byte) => byte.toRadixString(16).padLeft(2, '0');
    return '${hex(bytes[0])}${hex(bytes[1])}${hex(bytes[2])}${hex(bytes[3])}-'
        '${hex(bytes[4])}${hex(bytes[5])}-'
        '${hex(bytes[6])}${hex(bytes[7])}-'
        '${hex(bytes[8])}${hex(bytes[9])}-'
        '${hex(bytes[10])}${hex(bytes[11])}${hex(bytes[12])}${hex(bytes[13])}${hex(bytes[14])}${hex(bytes[15])}';
  }
}
