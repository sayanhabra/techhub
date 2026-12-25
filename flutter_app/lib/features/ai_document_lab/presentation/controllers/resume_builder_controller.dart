import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/features/ai_document_lab/data/datasources/resume_local_store.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/resume_entities.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/providers/document_lab_providers.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';

const String kResumeBuilderToolId = 'ai-doc-resume-builder';

final resumeLocalStoreProvider = Provider<ResumeLocalStore>((ref) {
  return ResumeLocalStore(ref.watch(sharedPreferencesProvider));
});

@immutable
class ResumeBuilderState {
  const ResumeBuilderState({
    this.drafts = const [],
    this.activeDraftId,
    this.isAiLoading = false,
    this.lastSuggestion,
    this.errorMessage,
    this.statusMessage,
  });

  final List<ResumeDraft> drafts;
  final String? activeDraftId;
  final bool isAiLoading;
  final ResumeAssistSuggestion? lastSuggestion;
  final String? errorMessage;
  final String? statusMessage;

  ResumeDraft? get activeDraft {
    final id = activeDraftId;
    if (id == null) return drafts.isNotEmpty ? drafts.first : null;
    for (final d in drafts) {
      if (d.id == id) return d;
    }
    return drafts.isNotEmpty ? drafts.first : null;
  }

  ResumeBuilderState copyWith({
    List<ResumeDraft>? drafts,
    String? activeDraftId,
    bool clearActiveDraft = false,
    bool? isAiLoading,
    ResumeAssistSuggestion? lastSuggestion,
    bool clearSuggestion = false,
    String? errorMessage,
    bool clearError = false,
    String? statusMessage,
    bool clearStatus = false,
  }) => ResumeBuilderState(
    drafts: drafts ?? this.drafts,
    activeDraftId: clearActiveDraft
        ? null
        : (activeDraftId ?? this.activeDraftId),
    isAiLoading: isAiLoading ?? this.isAiLoading,
    lastSuggestion: clearSuggestion
        ? null
        : (lastSuggestion ?? this.lastSuggestion),
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    statusMessage: clearStatus ? null : (statusMessage ?? this.statusMessage),
  );
}

/// Manages local-first Resume Builder drafts, editing, customization, and
/// optional AI writing assistance. Works completely offline without AI.
class ResumeBuilderController extends Notifier<ResumeBuilderState> {
  String get _ownerUserId =>
      ref.read(authControllerProvider).user?.id ?? 'guest';

  @override
  ResumeBuilderState build() {
    final ownerId = ref.watch(
      authControllerProvider.select((s) => s.user?.id ?? 'guest'),
    );
    final drafts = ref.read(resumeLocalStoreProvider).loadDrafts(ownerId);
    return ResumeBuilderState(
      drafts: drafts,
      activeDraftId: drafts.isNotEmpty ? drafts.first.id : null,
    );
  }

  String _newId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}';

  Future<void> _persist(List<ResumeDraft> drafts) async {
    final sorted = [...drafts]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    await ref.read(resumeLocalStoreProvider).saveAll(_ownerUserId, sorted);
  }

  Future<ResumeDraft> createDraft({
    required String title,
    ResumeTemplateId templateId = ResumeTemplateId.cleanSingleColumn,
  }) async {
    final now = DateTime.now();
    final draft = ResumeDraft(
      id: _newId('resume'),
      title: title.trim().isEmpty ? 'Untitled Resume' : title.trim(),
      createdAt: now,
      updatedAt: now,
      design: ResumeDesignSettings(templateId: templateId),
    );
    final next = [draft, ...state.drafts];
    state = state.copyWith(
      drafts: next,
      activeDraftId: draft.id,
      clearError: true,
      clearSuggestion: true,
    );
    await _persist(next);
    return draft;
  }

  void openDraft(String draftId) {
    state = state.copyWith(
      activeDraftId: draftId,
      clearError: true,
      clearSuggestion: true,
    );
  }

  Future<void> updateActiveDraft(ResumeDraft updated) async {
    final stamped = updated.copyWith(updatedAt: DateTime.now());
    final next = state.drafts
        .map((d) => d.id == stamped.id ? stamped : d)
        .toList(growable: false);
    state = state.copyWith(drafts: next, clearError: true);
    await _persist(next);
  }

  Future<void> renameDraft(String draftId, String newTitle) async {
    final cleaned = newTitle.trim();
    if (cleaned.isEmpty) return;
    final next = state.drafts
        .map(
          (d) => d.id == draftId
              ? d.copyWith(title: cleaned, updatedAt: DateTime.now())
              : d,
        )
        .toList(growable: false);
    state = state.copyWith(drafts: next);
    await _persist(next);
  }

  Future<void> duplicateDraft(String draftId) async {
    final source = state.drafts.where((d) => d.id == draftId).firstOrNull;
    if (source == null) return;
    final now = DateTime.now();
    final copy = source.copyWith(
      id: _newId('resume'),
      title: '${source.title} (Copy)',
      createdAt: now,
      updatedAt: now,
    );
    final next = [copy, ...state.drafts];
    state = state.copyWith(drafts: next, activeDraftId: copy.id);
    await _persist(next);
  }

  Future<void> deleteDraft(String draftId) async {
    final next = state.drafts
        .where((d) => d.id != draftId)
        .toList(growable: false);
    state = state.copyWith(
      drafts: next,
      activeDraftId: state.activeDraftId == draftId
          ? (next.isNotEmpty ? next.first.id : null)
          : state.activeDraftId,
      clearActiveDraft: next.isEmpty,
    );
    await _persist(next);
  }

  Future<void> updateDesign(ResumeDesignSettings design) async {
    final active = state.activeDraft;
    if (active == null) return;
    await updateActiveDraft(active.copyWith(design: design));
  }

  Future<void> reorderSections(int oldIndex, int newIndex) async {
    final active = state.activeDraft;
    if (active == null) return;
    final order = [...active.design.sectionOrder];
    if (newIndex > oldIndex) newIndex--;
    final item = order.removeAt(oldIndex);
    order.insert(newIndex, item);
    await updateDesign(active.design.copyWith(sectionOrder: order));
  }

  Future<void> toggleSectionVisibility(ResumeSectionType section) async {
    final active = state.activeDraft;
    if (active == null) return;
    final hidden = Set<ResumeSectionType>.from(active.design.hiddenSections);
    if (hidden.contains(section)) {
      hidden.remove(section);
    } else {
      hidden.add(section);
    }
    await updateDesign(active.design.copyWith(hiddenSections: hidden));
  }

  Future<void> recordExportHistory(ResumeDraft draft) async {
    await ref
        .read(historyControllerProvider.notifier)
        .recordSuccess(
            slug: kResumeBuilderToolId,
            toolName: 'AI Resume Builder',
            summary:
                '${draft.title} — Exported PDF (${draft.design.templateId.apiValue})',
        );
  }

  /// Explicitly invokes optional AI writing assistance.
  Future<ResumeAssistSuggestion?> requestAiAssist({
    required ResumeAssistAction action,
    required String inputText,
    required String outputLanguageCode,
    String? targetRole,
    String? contextHint,
  }) async {
    if (state.isAiLoading) return null;
    final isAuthenticated = ref.read(authControllerProvider).isAuthenticated;
    if (!isAuthenticated) {
      state = state.copyWith(
        errorMessage: 'Sign in required for optional AI writing assistance.',
      );
      return null;
    }

    state = state.copyWith(
      isAiLoading: true,
      clearError: true,
      clearSuggestion: true,
    );

    try {
      final suggestion = await ref
          .read(documentLabRemoteDatasourceProvider)
          .requestResumeAssist(
            action: action,
            inputText: inputText,
            outputLanguageCode: outputLanguageCode,
            targetRole: targetRole,
            contextHint: contextHint,
          );
      if (!ref.mounted) return null;
      state = state.copyWith(
        isAiLoading: false,
        lastSuggestion: suggestion,
      );
      return suggestion;
    } on DioException catch (err) {
      if (!ref.mounted) return null;
      final msg = err.error is ApiException
          ? (err.error! as ApiException).message
          : 'AI writing assistance failed. You can continue editing manually.';
      state = state.copyWith(isAiLoading: false, errorMessage: msg);
      return null;
    } catch (_) {
      if (!ref.mounted) return null;
      state = state.copyWith(
        isAiLoading: false,
        errorMessage: 'AI writing assistance is unavailable right now.',
      );
      return null;
    }
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearStatus: true);
  }
}

final resumeBuilderControllerProvider =
    NotifierProvider<ResumeBuilderController, ResumeBuilderState>(
      ResumeBuilderController.new,
    );
