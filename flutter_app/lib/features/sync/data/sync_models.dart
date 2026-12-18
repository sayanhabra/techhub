import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_models.freezed.dart';
part 'sync_models.g.dart';

@freezed
abstract class FavoriteUpsertDto with _$FavoriteUpsertDto {
  const factory FavoriteUpsertDto({
    @JsonKey(name: 'target_type') required String targetType,
    @JsonKey(name: 'target_id') required String targetId,
    @Default('') String label,
  }) = _FavoriteUpsertDto;

  factory FavoriteUpsertDto.fromJson(Map<String, dynamic> json) =>
      _$FavoriteUpsertDtoFromJson(json);
}

@freezed
abstract class FavoriteOutDto with _$FavoriteOutDto {
  const factory FavoriteOutDto({
    required String id,
    @JsonKey(name: 'target_type') required String targetType,
    @JsonKey(name: 'target_id') required String targetId,
    required String label,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _FavoriteOutDto;

  factory FavoriteOutDto.fromJson(Map<String, dynamic> json) =>
      _$FavoriteOutDtoFromJson(json);
}

@freezed
abstract class NoteUpsertItemDto with _$NoteUpsertItemDto {
  const factory NoteUpsertItemDto({
    @JsonKey(name: 'client_id') required String clientId,
    @Default('') String title,
    @Default('') String content,
    @JsonKey(name: 'color_hex') @Default('#FFFFFF') String colorHex,
    @JsonKey(name: 'is_pinned') @Default(false) bool isPinned,
    @JsonKey(name: 'is_archived') @Default(false) bool isArchived,
    @JsonKey(name: 'is_deleted') @Default(false) bool isDeleted,
  }) = _NoteUpsertItemDto;

  factory NoteUpsertItemDto.fromJson(Map<String, dynamic> json) =>
      _$NoteUpsertItemDtoFromJson(json);
}

@freezed
abstract class NoteBatchSyncRequestDto with _$NoteBatchSyncRequestDto {
  const NoteBatchSyncRequestDto._();

  const factory NoteBatchSyncRequestDto({
    required List<NoteUpsertItemDto> notes,
  }) = _NoteBatchSyncRequestDto;

  factory NoteBatchSyncRequestDto.fromJson(Map<String, dynamic> json) =>
      _$NoteBatchSyncRequestDtoFromJson(json);

  Map<String, dynamic> toExplicitJson() => {
    'notes': notes.map((n) => n.toJson()).toList(growable: false),
  };
}

@freezed
abstract class NoteOutDto with _$NoteOutDto {
  const factory NoteOutDto({
    required String id,
    @JsonKey(name: 'client_id') required String clientId,
    required String title,
    required String content,
    @JsonKey(name: 'color_hex') required String colorHex,
    @JsonKey(name: 'is_pinned') required bool isPinned,
    @JsonKey(name: 'is_archived') required bool isArchived,
    @JsonKey(name: 'is_deleted') required bool isDeleted,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _NoteOutDto;

  factory NoteOutDto.fromJson(Map<String, dynamic> json) =>
      _$NoteOutDtoFromJson(json);
}

@freezed
abstract class ToolHistoryCreateDto with _$ToolHistoryCreateDto {
  const factory ToolHistoryCreateDto({
    @JsonKey(name: 'tool_slug') required String toolSlug,
    @JsonKey(name: 'action_label') required String actionLabel,
    @JsonKey(name: 'file_count') @Default(1) int fileCount,
    @JsonKey(name: 'bytes_processed') @Default(0) int bytesProcessed,
    @JsonKey(name: 'bytes_saved') @Default(0) int bytesSaved,
    @JsonKey(name: 'duration_ms') @Default(0) int durationMs,
    @JsonKey(name: 'metadata_json')
    @Default(<String, dynamic>{})
    Map<String, dynamic> metadataJson,
  }) = _ToolHistoryCreateDto;

  factory ToolHistoryCreateDto.fromJson(Map<String, dynamic> json) =>
      _$ToolHistoryCreateDtoFromJson(json);
}

@freezed
abstract class ToolHistoryOutDto with _$ToolHistoryOutDto {
  const factory ToolHistoryOutDto({
    required String id,
    @JsonKey(name: 'tool_slug') required String toolSlug,
    @JsonKey(name: 'action_label') required String actionLabel,
    @JsonKey(name: 'file_count') required int fileCount,
    @JsonKey(name: 'bytes_processed') required int bytesProcessed,
    @JsonKey(name: 'bytes_saved') required int bytesSaved,
    @JsonKey(name: 'duration_ms') required int durationMs,
    @JsonKey(name: 'metadata_json') required Map<String, dynamic> metadataJson,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _ToolHistoryOutDto;

  factory ToolHistoryOutDto.fromJson(Map<String, dynamic> json) =>
      _$ToolHistoryOutDtoFromJson(json);
}

@freezed
abstract class SyncMessageResponseDto with _$SyncMessageResponseDto {
  const factory SyncMessageResponseDto({required String message}) =
      _SyncMessageResponseDto;

  factory SyncMessageResponseDto.fromJson(Map<String, dynamic> json) =>
      _$SyncMessageResponseDtoFromJson(json);
}
