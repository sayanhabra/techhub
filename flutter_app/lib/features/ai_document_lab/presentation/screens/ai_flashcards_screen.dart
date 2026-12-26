import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_document_lab/data/datasources/study_local_store.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/pdf_summary_entities.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/study_tools_entities.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/controllers/pdf_summary_controller.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/providers/document_lab_providers.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Feature C (Study): AI Flashcard Maker (`/ai-document-lab/flashcards`).
///
/// Manual deck creation, editing, and studying work fully offline with zero
/// AI credits. AI generation is optional and explicitly triggered.
class AiFlashcardsScreen extends ConsumerStatefulWidget {
  const AiFlashcardsScreen({super.key});

  @override
  ConsumerState<AiFlashcardsScreen> createState() => _AiFlashcardsScreenState();
}

class _AiFlashcardsScreenState extends ConsumerState<AiFlashcardsScreen> {
  List<FlashcardDeck> _decks = const [];
  FlashcardDeck? _activeDeck;
  bool _studying = false;
  int _studyIndex = 0;
  bool _showBack = false;
  bool _isAiLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadDecks());
  }

  String get _ownerId => ref.read(authControllerProvider).user?.id ?? 'guest';

  void _loadDecks() {
    final loaded = ref.read(studyLocalStoreProvider).loadDecks(_ownerId);
    if (mounted) setState(() => _decks = loaded);
  }

  Future<void> _saveDecks(List<FlashcardDeck> decks) async {
    await ref.read(studyLocalStoreProvider).saveDecks(_ownerId, decks);
    if (mounted) setState(() => _decks = decks);
  }

  Future<void> _upsertDeck(FlashcardDeck deck) async {
    final updated = deck.copyWith(updatedAt: DateTime.now());
    final next = [updated, ..._decks.where((d) => d.id != updated.id)];
    await _saveDecks(next);
    if (mounted) setState(() => _activeDeck = updated);
  }

  Future<void> _createDeckDialog() async {
    final l10n = AppLocalizations.of(context);
    final c = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.aiFlashCreateDeck),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.aiFlashDeckTitle),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.aiResumeCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: Text(l10n.aiResumeCreate)),
        ],
      ),
    );
    c.dispose();
    if (title == null || title.trim().isEmpty) return;
    await _upsertDeck(
      FlashcardDeck(
        id: 'deck-${DateTime.now().microsecondsSinceEpoch}',
        title: title.trim(),
        cards: const [],
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> _addCardDialog(FlashcardDeck deck) async {
    final l10n = AppLocalizations.of(context);
    final fC = TextEditingController();
    final bC = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.aiFlashAddCard),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: fC, autofocus: true, decoration: InputDecoration(labelText: l10n.aiFlashFront)),
            TextField(controller: bC, minLines: 2, maxLines: 4, decoration: InputDecoration(labelText: l10n.aiFlashBack)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.aiResumeCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.aiResumeSave)),
        ],
      ),
    );
    if (ok == true && fC.text.trim().isNotEmpty && bC.text.trim().isNotEmpty) {
      await _upsertDeck(
        deck.copyWith(
          cards: [
            ...deck.cards,
            StudyFlashcard(
              id: 'card-${DateTime.now().microsecondsSinceEpoch}',
              front: fC.text.trim(),
              back: bC.text.trim(),
            ),
          ],
        ),
      );
    }
    fC.dispose();
    bC.dispose();
  }

  Future<void> _generateAiCards(FlashcardDeck deck) async {
    final l10n = AppLocalizations.of(context);
    if (!ref.read(authControllerProvider).isAuthenticated) {
      context.push(AppRoutes.login);
      return;
    }
    final textC = TextEditingController();
    SelectedPdfDocument? pdf;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(l10n.aiFlashGenerateAi),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await ref
                      .read(documentLabPdfFileServiceProvider)
                      .pickPdfFiles(allowMultiple: false);
                  if (picked.isNotEmpty) {
                    setLocal(
                      () => pdf = SelectedPdfDocument(
                        filePath: picked.first.path,
                        fileName: picked.first.name,
                        fileSizeBytes: picked.first.sizeBytes ?? 0,
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.upload_file_rounded),
                label: Text(pdf?.fileName ?? l10n.aiCareerUploadPdf),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: textC,
                minLines: 3,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: l10n.aiStudyPasteLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.aiResumeCancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.aiFlashGenerateAi)),
          ],
        ),
      ),
    );
    final rawText = textC.text.trim();
    textC.dispose();
    if (confirmed != true || (pdf == null && rawText.isEmpty) || !mounted) {
      return;
    }

    final langCode = Localizations.localeOf(context).languageCode;
    setState(() => _isAiLoading = true);
    try {
      final res = await ref
          .read(documentLabRemoteDatasourceProvider)
          .generateStudyFlashcards(
            cardCount: 8,
            cardType: FlashcardType.termDefinition,
            outputLanguageCode: langCode,
            document: pdf,
            text: pdf == null ? rawText : null,
          );
      if (!mounted) return;
      await _upsertDeck(deck.copyWith(cards: [...deck.cards, ...res.cards]));
      await ref
          .read(historyControllerProvider.notifier)
          .recordSuccess(
            slug: 'ai-doc-flashcards',
            toolName: 'AI Flashcard Maker',
            summary:
                '${deck.title} — Added ${res.cards.length} flashcard(s)',
          );
    } on DioException catch (err) {
      if (mounted) {
        final msg = err.error is ApiException
            ? (err.error! as ApiException).message
            : l10n.aiCareerGenericError;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } finally {
      if (mounted) setState(() => _isAiLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final deck = _activeDeck;

    if (deck != null && _studying && deck.cards.isNotEmpty) {
      final card = deck.cards[_studyIndex.clamp(0, deck.cards.length - 1)];
      return Scaffold(
        appBar: AppBar(
          title: Text(deck.title),
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => setState(() => _studying = false),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              LinearProgressIndicator(value: deck.progress),
              const SizedBox(height: AppSpacing.xs),
              Text('${_studyIndex + 1} / ${deck.cards.length}'),
              const Spacer(),
              GestureDetector(
                onTap: () => setState(() => _showBack = !_showBack),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 220),
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    color: _showBack
                        ? AppColors.primary.withValues(alpha: 0.10)
                        : theme.colorScheme.surfaceContainerLow,
                    borderRadius: AppRadii.card,
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Center(
                    child: Text(
                      _showBack ? card.back : card.front,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: () => setState(() => _showBack = !_showBack),
                child: Text(l10n.aiFlashTapToFlip),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final updated = deck.cards
                            .map((c) => c.id == card.id ? c.copyWith(isKnown: false, needsReview: true) : c)
                            .toList(growable: false);
                        await _upsertDeck(deck.copyWith(cards: updated));
                      },
                      child: Text(l10n.aiFlashNeedsReview),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        final updated = deck.cards
                            .map((c) => c.id == card.id ? c.copyWith(isKnown: true, needsReview: false) : c)
                            .toList(growable: false);
                        await _upsertDeck(deck.copyWith(cards: updated));
                      },
                      child: Text(l10n.aiFlashMarkKnown),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _studyIndex > 0
                        ? () => setState(() {
                            _studyIndex--;
                            _showBack = false;
                          })
                        : null,
                    child: Text(l10n.aiFlashPrevious),
                  ),
                  TextButton(
                    onPressed: _studyIndex < deck.cards.length - 1
                        ? () => setState(() {
                            _studyIndex++;
                            _showBack = false;
                          })
                        : null,
                    child: Text(l10n.aiFlashNext),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    if (deck != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(deck.title),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => setState(() => _activeDeck = null),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.auto_awesome_outlined),
              onPressed: _isAiLoading ? null : () => _generateAiCards(deck),
            ),
            IconButton(
              icon: const Icon(Icons.add_rounded),
              onPressed: () => _addCardDialog(deck),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            if (_isAiLoading) const LinearProgressIndicator(),
            if (deck.cards.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: TechHubPrimaryButton(
                  label: l10n.aiFlashStartStudy,
                  onPressed: () => setState(() {
                    _studyIndex = 0;
                    _showBack = false;
                    _studying = true;
                  }),
                ),
              ),
            if (deck.cards.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: Center(child: Text(l10n.aiFlashEmptyDeck)),
              )
            else
              for (final c in deck.cards)
                Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: ListTile(
                    title: Text(c.front),
                    subtitle: Text(c.back, maxLines: 2, overflow: TextOverflow.ellipsis),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () => _upsertDeck(
                        deck.copyWith(
                          cards: deck.cards.where((x) => x.id != c.id).toList(growable: false),
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aiFlashTitle),
        actions: [
          IconButton(icon: const Icon(Icons.add_rounded), onPressed: _createDeckDialog),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          TechHubPrimaryButton(
            label: l10n.aiFlashCreateDeck,
            onPressed: _createDeckDialog,
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_decks.isEmpty)
            Center(child: Text(l10n.aiFlashNoDecks))
          else
            for (final d in _decks)
              Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow,
                  borderRadius: AppRadii.card,
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: ListTile(
                  title: Text(d.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${d.knownCount}/${d.cards.length}'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => setState(() => _activeDeck = d),
                ),
              ),
        ],
      ),
    );
  }
}
