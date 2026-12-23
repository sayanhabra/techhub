import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/notes/domain/note_metadata.dart';
import 'package:techhub_app/features/sync/domain/sync_status.dart';
import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';

/// Base marker for strongly-typed local tool execution outputs.
@immutable
sealed class ToolOutput {
  const ToolOutput();
}

@immutable
class GstCalculatorOutput extends ToolOutput {
  const GstCalculatorOutput({
    required this.baseAmount,
    required this.gstAmount,
    required this.cgstAmount,
    required this.sgstAmount,
    required this.totalAmount,
    required this.ratePercent,
    required this.mode,
    this.originalAmount,
    this.igstAmount = 0,
    this.supplyType = GstSupplyType.intraState,
    this.roundingMode = GstRoundingMode.halfUp,
    this.decimalPlaces = 2,
    this.roundingDifference = 0,
    this.formulaSteps = '',
  });

  final double baseAmount;
  final double gstAmount;
  final double cgstAmount;
  final double sgstAmount;
  final double totalAmount;
  final double ratePercent;
  final GstCalculationMode mode;
  final double? originalAmount;
  final double igstAmount;
  final GstSupplyType supplyType;
  final GstRoundingMode roundingMode;
  final int decimalPlaces;
  final double roundingDifference;
  final String formulaSteps;

  double get enteredAmount =>
      originalAmount ??
      (mode == GstCalculationMode.exclusive ? baseAmount : totalAmount);
}

@immutable
class QrPayloadOutput extends ToolOutput {
  const QrPayloadOutput({
    required this.payload,
    required this.title,
    required this.subtitle,
    this.transactionRef,
    this.securityWarning,
  });

  final String payload;
  final String title;
  final String subtitle;
  final String? transactionRef;
  final String? securityWarning;
}

@immutable
class LocalNote {
  const LocalNote({
    required this.id,
    required this.title,
    required this.content,
    this.isPinned = false,
    this.isFavorite = false,
    this.category = NoteCategories.general,
    this.tags = const [],
    this.createdAt,
    required this.updatedAt,
    this.syncStatus = RecordSyncState.localOnly,
    this.conflictServerTitle,
    this.conflictServerContent,
  });

  final String id;
  final String title;
  final String content;
  final bool isPinned;
  final bool isFavorite;
  final String category;
  final List<String> tags;
  final DateTime? createdAt;
  final DateTime updatedAt;
  final RecordSyncState syncStatus;
  final String? conflictServerTitle;
  final String? conflictServerContent;

  bool get hasConflict => syncStatus == RecordSyncState.conflict;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'is_pinned': isPinned,
    'is_favorite': isFavorite,
    'category': category,
    'tags': tags,
    if (createdAt != null) 'created_at': createdAt!.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
  };

  factory LocalNote.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'];
    final tags = rawTags is List
        ? rawTags.whereType<String>().toList(growable: false)
        : const <String>[];
    final rawCat = (json['category'] as String? ?? '').trim();
    return LocalNote(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
      isPinned: json['is_pinned'] as bool? ?? false,
      isFavorite: json['is_favorite'] as bool? ?? false,
      category: rawCat.isEmpty ? NoteCategories.general : rawCat,
      tags: tags,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      updatedAt:
          DateTime.tryParse(json['updated_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}

@immutable
class DigitalNotesOutput extends ToolOutput {
  const DigitalNotesOutput({required this.notes, this.activeNote});

  final List<LocalNote> notes;
  final LocalNote? activeNote;
}

@immutable
class ImageCompressOutput extends ToolOutput {
  const ImageCompressOutput({
    required this.outputFilePath,
    required this.outputFileName,
    required this.originalBytes,
    required this.compressedBytes,
    required this.width,
    required this.height,
    required this.formatLabel,
    this.originalWidth,
    this.originalHeight,
    this.originalFormatLabel,
    this.hasAlpha = false,
    this.alphaPreserved = true,
    this.metadataStripped = true,
    this.targetSizeKb,
    this.targetSizeReached = true,
    this.note,
  });

  final String outputFilePath;
  final String outputFileName;
  final int originalBytes;
  final int compressedBytes;
  final int width;
  final int height;
  final String formatLabel;
  final int? originalWidth;
  final int? originalHeight;
  final String? originalFormatLabel;
  final bool hasAlpha;
  final bool alphaPreserved;
  final bool metadataStripped;
  final int? targetSizeKb;
  final bool targetSizeReached;
  final String? note;

  double get savingsPercent {
    if (originalBytes <= 0) return 0;
    return ((originalBytes - compressedBytes) / originalBytes) * 100;
  }

  int get savedBytes => originalBytes - compressedBytes;
}

/// Typed execution envelope returned by every local [ToolExecutor].
@immutable
sealed class ToolExecutionResult<TOutput extends ToolOutput> {
  const ToolExecutionResult();
}

@immutable
final class ToolExecutionSuccess<TOutput extends ToolOutput>
    extends ToolExecutionResult<TOutput> {
  const ToolExecutionSuccess({
    required this.output,
    required this.summary,
    required this.executedAt,
    required this.durationMs,
  });

  final TOutput output;
  final String summary;
  final DateTime executedAt;
  final int durationMs;
}

@immutable
final class ToolExecutionFailure<TOutput extends ToolOutput>
    extends ToolExecutionResult<TOutput> {
  const ToolExecutionFailure({required this.code, this.detail});

  final ToolValidationCode code;
  final String? detail;
}
