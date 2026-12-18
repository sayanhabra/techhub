// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FavoriteUpsertDto _$FavoriteUpsertDtoFromJson(Map<String, dynamic> json) =>
    _FavoriteUpsertDto(
      targetType: json['target_type'] as String,
      targetId: json['target_id'] as String,
      label: json['label'] as String? ?? '',
    );

Map<String, dynamic> _$FavoriteUpsertDtoToJson(_FavoriteUpsertDto instance) =>
    <String, dynamic>{
      'target_type': instance.targetType,
      'target_id': instance.targetId,
      'label': instance.label,
    };

_FavoriteOutDto _$FavoriteOutDtoFromJson(Map<String, dynamic> json) =>
    _FavoriteOutDto(
      id: json['id'] as String,
      targetType: json['target_type'] as String,
      targetId: json['target_id'] as String,
      label: json['label'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$FavoriteOutDtoToJson(_FavoriteOutDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'target_type': instance.targetType,
      'target_id': instance.targetId,
      'label': instance.label,
      'created_at': instance.createdAt.toIso8601String(),
    };

_NoteUpsertItemDto _$NoteUpsertItemDtoFromJson(Map<String, dynamic> json) =>
    _NoteUpsertItemDto(
      clientId: json['client_id'] as String,
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
      colorHex: json['color_hex'] as String? ?? '#FFFFFF',
      isPinned: json['is_pinned'] as bool? ?? false,
      isArchived: json['is_archived'] as bool? ?? false,
      isDeleted: json['is_deleted'] as bool? ?? false,
    );

Map<String, dynamic> _$NoteUpsertItemDtoToJson(_NoteUpsertItemDto instance) =>
    <String, dynamic>{
      'client_id': instance.clientId,
      'title': instance.title,
      'content': instance.content,
      'color_hex': instance.colorHex,
      'is_pinned': instance.isPinned,
      'is_archived': instance.isArchived,
      'is_deleted': instance.isDeleted,
    };

_NoteBatchSyncRequestDto _$NoteBatchSyncRequestDtoFromJson(
  Map<String, dynamic> json,
) => _NoteBatchSyncRequestDto(
  notes: (json['notes'] as List<dynamic>)
      .map((e) => NoteUpsertItemDto.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$NoteBatchSyncRequestDtoToJson(
  _NoteBatchSyncRequestDto instance,
) => <String, dynamic>{'notes': instance.notes};

_NoteOutDto _$NoteOutDtoFromJson(Map<String, dynamic> json) => _NoteOutDto(
  id: json['id'] as String,
  clientId: json['client_id'] as String,
  title: json['title'] as String,
  content: json['content'] as String,
  colorHex: json['color_hex'] as String,
  isPinned: json['is_pinned'] as bool,
  isArchived: json['is_archived'] as bool,
  isDeleted: json['is_deleted'] as bool,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$NoteOutDtoToJson(_NoteOutDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'client_id': instance.clientId,
      'title': instance.title,
      'content': instance.content,
      'color_hex': instance.colorHex,
      'is_pinned': instance.isPinned,
      'is_archived': instance.isArchived,
      'is_deleted': instance.isDeleted,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };

_ToolHistoryCreateDto _$ToolHistoryCreateDtoFromJson(
  Map<String, dynamic> json,
) => _ToolHistoryCreateDto(
  toolSlug: json['tool_slug'] as String,
  actionLabel: json['action_label'] as String,
  fileCount: (json['file_count'] as num?)?.toInt() ?? 1,
  bytesProcessed: (json['bytes_processed'] as num?)?.toInt() ?? 0,
  bytesSaved: (json['bytes_saved'] as num?)?.toInt() ?? 0,
  durationMs: (json['duration_ms'] as num?)?.toInt() ?? 0,
  metadataJson:
      json['metadata_json'] as Map<String, dynamic>? ??
      const <String, dynamic>{},
);

Map<String, dynamic> _$ToolHistoryCreateDtoToJson(
  _ToolHistoryCreateDto instance,
) => <String, dynamic>{
  'tool_slug': instance.toolSlug,
  'action_label': instance.actionLabel,
  'file_count': instance.fileCount,
  'bytes_processed': instance.bytesProcessed,
  'bytes_saved': instance.bytesSaved,
  'duration_ms': instance.durationMs,
  'metadata_json': instance.metadataJson,
};

_ToolHistoryOutDto _$ToolHistoryOutDtoFromJson(Map<String, dynamic> json) =>
    _ToolHistoryOutDto(
      id: json['id'] as String,
      toolSlug: json['tool_slug'] as String,
      actionLabel: json['action_label'] as String,
      fileCount: (json['file_count'] as num).toInt(),
      bytesProcessed: (json['bytes_processed'] as num).toInt(),
      bytesSaved: (json['bytes_saved'] as num).toInt(),
      durationMs: (json['duration_ms'] as num).toInt(),
      metadataJson: json['metadata_json'] as Map<String, dynamic>,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$ToolHistoryOutDtoToJson(_ToolHistoryOutDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tool_slug': instance.toolSlug,
      'action_label': instance.actionLabel,
      'file_count': instance.fileCount,
      'bytes_processed': instance.bytesProcessed,
      'bytes_saved': instance.bytesSaved,
      'duration_ms': instance.durationMs,
      'metadata_json': instance.metadataJson,
      'created_at': instance.createdAt.toIso8601String(),
    };

_SyncMessageResponseDto _$SyncMessageResponseDtoFromJson(
  Map<String, dynamic> json,
) => _SyncMessageResponseDto(message: json['message'] as String);

Map<String, dynamic> _$SyncMessageResponseDtoToJson(
  _SyncMessageResponseDto instance,
) => <String, dynamic>{'message': instance.message};
