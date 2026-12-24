import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/daily_vibe/data/services/quote_image_export_service.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_design_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_entity.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/daily_vibe_providers.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tools_providers.dart';

final quoteImageExportServiceProvider = Provider<QuoteImageExportService>((
  ref,
) {
  return QuoteImageExportService(ref.watch(imageExportServiceProvider));
});

@immutable
class QuoteEditorState {
  const QuoteEditorState({
    required this.design,
    this.undoStack = const [],
    this.redoStack = const [],
    this.isDirty = false,
    this.isExporting = false,
  });

  static const int maxUndoSteps = 30;

  final QuoteDesign design;
  final List<QuoteDesign> undoStack;
  final List<QuoteDesign> redoStack;
  final bool isDirty;
  final bool isExporting;

  bool get canUndo => undoStack.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;

  QuoteEditorState copyWith({
    QuoteDesign? design,
    List<QuoteDesign>? undoStack,
    List<QuoteDesign>? redoStack,
    bool? isDirty,
    bool? isExporting,
  }) {
    return QuoteEditorState(
      design: design ?? this.design,
      undoStack: undoStack ?? this.undoStack,
      redoStack: redoStack ?? this.redoStack,
      isDirty: isDirty ?? this.isDirty,
      isExporting: isExporting ?? this.isExporting,
    );
  }
}

/// Manages active DailyVibe Quote Designer editing state with undo/redo,
/// dirty-state guard, and local draft saving.
class QuoteEditorController extends Notifier<QuoteEditorState> {
  @override
  QuoteEditorState build() {
    final active = ref.read(dailyVibeDesignerProvider).activeDraft;
    return QuoteEditorState(
      design:
          active ??
          QuoteDesign(
            id: 'draft_${DateTime.now().microsecondsSinceEpoch}',
            text: '',
            updatedAt: DateTime.now().toUtc(),
          ),
    );
  }

  void loadFromQuote(Quote? quote, {bool isPremium = false}) {
    final now = DateTime.now().toUtc();
    state = QuoteEditorState(
      design: QuoteDesign(
        id: 'draft_${now.microsecondsSinceEpoch}',
        quoteId: quote?.id,
        text: quote?.text ?? '',
        authorName: quote?.authorName,
        showWatermark: true,
        updatedAt: now,
      ),
      isDirty: false,
    );
  }

  void loadDraft(QuoteDesign draft) {
    state = QuoteEditorState(design: draft, isDirty: false);
  }

  void applyChange(QuoteDesign next, {bool recordUndo = true}) {
    final stamped = next.copyWith(updatedAt: DateTime.now().toUtc());
    if (!recordUndo) {
      state = state.copyWith(design: stamped, isDirty: true);
      return;
    }
    final nextUndo = [...state.undoStack, state.design];
    if (nextUndo.length > QuoteEditorState.maxUndoSteps) {
      nextUndo.removeAt(0);
    }
    state = state.copyWith(
      design: stamped,
      undoStack: nextUndo,
      redoStack: const [],
      isDirty: true,
    );
  }

  void applyPreset(QuoteBackgroundPreset preset) {
    applyChange(
      state.design.copyWith(
        backgroundMode: preset.mode,
        backgroundColorHex: preset.startHex,
        gradientEndHex: preset.endHex,
        clearGradientEnd: preset.endHex == null,
        clearLocalBackground: true,
        textColorHex: preset.textHex,
        decorativeShape: preset.shape,
      ),
    );
  }

  void undo() {
    if (!state.canUndo) return;
    final previous = state.undoStack.last;
    final nextUndo = state.undoStack.sublist(0, state.undoStack.length - 1);
    state = state.copyWith(
      design: previous,
      undoStack: nextUndo,
      redoStack: [...state.redoStack, state.design],
      isDirty: true,
    );
  }

  void redo() {
    if (!state.canRedo) return;
    final restored = state.redoStack.last;
    final nextRedo = state.redoStack.sublist(0, state.redoStack.length - 1);
    state = state.copyWith(
      design: restored,
      undoStack: [...state.undoStack, state.design],
      redoStack: nextRedo,
      isDirty: true,
    );
  }

  void resetDesign() {
    final current = state.design;
    applyChange(
      QuoteDesign(
        id: current.id,
        quoteId: current.quoteId,
        text: current.text,
        authorName: current.authorName,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<void> saveDraft() async {
    final repo = ref.read(dailyVibeRepositoryProvider);
    await repo.saveDesignDraft(state.design);
    ref.read(dailyVibeDesignerProvider.notifier).setActiveDraft(state.design);
    state = state.copyWith(isDirty: false);
  }

  void setExporting(bool value) {
    state = state.copyWith(isExporting: value);
  }
}

final quoteEditorControllerProvider =
    NotifierProvider<QuoteEditorController, QuoteEditorState>(
      QuoteEditorController.new,
    );
