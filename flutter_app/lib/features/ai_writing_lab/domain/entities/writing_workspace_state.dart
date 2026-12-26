import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/ai_writing_lab/domain/entities/writing_generation.dart';

/// Explicit lifecycle states for the shared AI Writing Lab workspace.
enum WritingLifecycleState {
  initial,
  editing,
  validating,
  submitting,
  generating,
  success,
  insufficientCredits,
  rateLimited,
  timeout,
  providerFailure,
  offline,
  cancelled;

  bool get isBusy =>
      this == validating || this == submitting || this == generating;

  bool get isError =>
      this == insufficientCredits ||
      this == rateLimited ||
      this == timeout ||
      this == providerFailure ||
      this == offline ||
      this == cancelled;

  static WritingLifecycleState fromFailure(WritingFailure failure) {
    return switch (failure) {
      WritingFailure.insufficient => insufficientCredits,
      WritingFailure.limit || WritingFailure.dailyLimit => rateLimited,
      WritingFailure.timeout => timeout,
      WritingFailure.offline => offline,
      WritingFailure.cancelled => cancelled,
      WritingFailure.premium ||
      WritingFailure.priceChanged ||
      WritingFailure.sameLanguage ||
      WritingFailure.unauthorized ||
      WritingFailure.unavailable ||
      WritingFailure.duplicate ||
      WritingFailure.invalid ||
      WritingFailure.failed => providerFailure,
    };
  }
}

/// Immutable typed snapshot for shared workspace presentation logic.
@immutable
class WritingWorkspaceSnapshot {
  const WritingWorkspaceSnapshot({
    this.lifecycle = WritingLifecycleState.initial,
    this.result,
    this.failure,
    this.characterCount = 0,
    this.wordCount = 0,
    this.hasUnsavedChanges = false,
  });

  final WritingLifecycleState lifecycle;
  final WritingResult? result;
  final WritingFailure? failure;
  final int characterCount;
  final int wordCount;
  final bool hasUnsavedChanges;

  WritingWorkspaceSnapshot copyWith({
    WritingLifecycleState? lifecycle,
    WritingResult? result,
    bool clearResult = false,
    WritingFailure? failure,
    bool clearFailure = false,
    int? characterCount,
    int? wordCount,
    bool? hasUnsavedChanges,
  }) {
    return WritingWorkspaceSnapshot(
      lifecycle: lifecycle ?? this.lifecycle,
      result: clearResult ? null : (result ?? this.result),
      failure: clearFailure ? null : (failure ?? this.failure),
      characterCount: characterCount ?? this.characterCount,
      wordCount: wordCount ?? this.wordCount,
      hasUnsavedChanges: hasUnsavedChanges ?? this.hasUnsavedChanges,
    );
  }
}

/// Computes user-visible word count safely for English, Bengali, and Hindi text.
int countWritingWords(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return 0;
  return trimmed.split(RegExp(r'\s+')).length;
}
