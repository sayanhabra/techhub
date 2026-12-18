import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/sync/domain/sync_status.dart';

/// Persisted local Digital Note entity with pinning, timestamps, and sync conflict info.
@immutable
class NoteItem {
  const NoteItem({
    required this.id,
    required this.title,
    required this.content,
    required this.isPinned,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = RecordSyncState.localOnly,
    this.serverId,
    this.serverUpdatedAt,
    this.conflictServerTitle,
    this.conflictServerContent,
    this.conflictServerPinned,
    this.conflictServerUpdatedAt,
  });

  final String id;
  final String title;
  final String content;
  final bool isPinned;
  final DateTime createdAt;
  final DateTime updatedAt;
  final RecordSyncState syncStatus;
  final String? serverId;
  final DateTime? serverUpdatedAt;
  final String? conflictServerTitle;
  final String? conflictServerContent;
  final bool? conflictServerPinned;
  final DateTime? conflictServerUpdatedAt;

  bool get hasConflict => syncStatus == RecordSyncState.conflict;
}
