import 'dart:math';

import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/storage/app_database.dart' as db_schema;
import 'package:techhub_app/features/sync/data/sync_models.dart';

/// Bounded exponential backoff with jitter and HTTP failure classification.
class SyncRetryPolicy {
  SyncRetryPolicy({
    this.maxRetries = 5,
    this.baseDelay = const Duration(seconds: 2),
    this.maxDelay = const Duration(seconds: 300),
    Random? random,
  }) : _random = random ?? Random.secure();

  final int maxRetries;
  final Duration baseDelay;
  final Duration maxDelay;
  final Random _random;

  bool shouldPauseForAuth(ApiException error) => error.statusCode == 401;

  bool isPermanentError(ApiException error) {
    final status = error.statusCode;
    return status == 400 || status == 403 || status == 404 || status == 422;
  }

  bool canRetry(int currentRetryCount, ApiException error) {
    if (shouldPauseForAuth(error) || isPermanentError(error)) {
      return false;
    }
    return currentRetryCount < maxRetries;
  }

  /// Computes jittered delay (+/- 20%) capped at [maxDelay].
  Duration computeBackoff(int retryAttempt) {
    final clampedAttempt = retryAttempt < 0 ? 0 : retryAttempt;
    final multiplier = 1 << (clampedAttempt > 10 ? 10 : clampedAttempt);
    final rawMs = (baseDelay.inMilliseconds * multiplier).clamp(
      baseDelay.inMilliseconds,
      maxDelay.inMilliseconds,
    );
    // Jitter factor in [0.8, 1.2].
    final jitterFactor = 0.8 + (_random.nextDouble() * 0.4);
    final jitteredMs = (rawMs * jitterFactor).round().clamp(
      baseDelay.inMilliseconds,
      maxDelay.inMilliseconds,
    );
    return Duration(milliseconds: jitteredMs);
  }
}

enum NoteConflictResolutionAction {
  insertFromServer,
  updateLocalFromServer,
  applyServerTombstone,
  keepLocalUnchanged,
  markConflict,
}

/// Server-timestamp conflict detector for Digital Notes.
///
/// Never uses the local device clock as authoritative truth: conflicts trigger
/// only when the remote server's `updated_at` timestamp moved forward since
/// [local.serverUpdatedAt] AND the local copy also holds unsynced edits.
abstract final class NoteConflictResolver {
  static NoteConflictResolutionAction evaluate({
    required db_schema.LocalNote? local,
    required NoteOutDto remote,
    required bool hasPendingLocalEdit,
  }) {
    if (local == null) {
      return remote.isDeleted
          ? NoteConflictResolutionAction.keepLocalUnchanged
          : NoteConflictResolutionAction.insertFromServer;
    }

    if (!hasPendingLocalEdit) {
      if (remote.isDeleted) {
        return NoteConflictResolutionAction.applyServerTombstone;
      }
      final knownServerTs = local.serverUpdatedAt;
      if (knownServerTs == null ||
          remote.updatedAt.isAfter(knownServerTs) ||
          _fieldsDiffer(local, remote)) {
        return NoteConflictResolutionAction.updateLocalFromServer;
      }
      return NoteConflictResolutionAction.keepLocalUnchanged;
    }

    // Local note has unsynced pending mutations.
    final knownServerTs = local.serverUpdatedAt;
    if (knownServerTs != null &&
        remote.updatedAt.isAfter(knownServerTs) &&
        _fieldsDiffer(local, remote)) {
      return NoteConflictResolutionAction.markConflict;
    }

    return NoteConflictResolutionAction.keepLocalUnchanged;
  }

  static bool _fieldsDiffer(db_schema.LocalNote local, NoteOutDto remote) {
    if (local.isDeleted != remote.isDeleted) return true;
    return local.title != remote.title ||
        local.content != remote.content ||
        local.isPinned != remote.isPinned;
  }
}
