import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/features/ai_writing_lab/presentation/widgets/summary_entry.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/notes/domain/note_metadata.dart';
import 'package:techhub_app/features/sync/presentation/sync_status_widget.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tool_execution_controllers.dart';
import 'package:techhub_app/features/tools/presentation/utils/note_formatting_helper.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

enum _AutosaveState { idle, unsaved, saving, saved }

/// Offline-first Digital Notes workspace mapped to `digital-notes`,
/// backed by Drift SQLite with rich Markdown formatting toolbar, undo/redo,
/// debounced autosave, sorting, filtering, categories, tags, pinning, and favorites.
class DigitalNotesWorkspace extends ConsumerStatefulWidget {
  const DigitalNotesWorkspace({super.key, required this.toolName});

  final String toolName;

  @override
  ConsumerState<DigitalNotesWorkspace> createState() =>
      _DigitalNotesWorkspaceState();
}

class _DigitalNotesWorkspaceState extends ConsumerState<DigitalNotesWorkspace> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _tagsController = TextEditingController();
  final NoteEditHistory _editHistory = NoteEditHistory();

  Timer? _autosaveTimer;
  String? _editingNoteId;
  bool? _editingPinned;
  bool _editingFavorite = false;
  String _editingCategory = NoteCategories.general;
  bool _previewMode = false;
  bool _applyingHistory = false;
  _AutosaveState _autosaveState = _AutosaveState.idle;
  String _lastSavedSignature = '';

  @override
  void initState() {
    super.initState();
    _editHistory.reset(const NoteEditSnapshot(title: '', content: ''));
    _titleController.addListener(_onEditorChanged);
    _contentController.addListener(_onEditorChanged);
  }

  @override
  void dispose() {
    _autosaveTimer?.cancel();
    _titleController.removeListener(_onEditorChanged);
    _contentController.removeListener(_onEditorChanged);
    _titleController.dispose();
    _contentController.dispose();
    _searchController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  String _currentSignature() {
    return '${_titleController.text.trim()}|${_contentController.text.trim()}|'
        '$_editingFavorite|$_editingCategory|${_tagsController.text.trim()}';
  }

  void _onEditorChanged() {
    if (_applyingHistory) return;
    _editHistory.record(
      NoteEditSnapshot(
        title: _titleController.text,
        content: _contentController.text,
      ),
    );
    _scheduleAutosave();
  }

  void _scheduleAutosave() {
    _autosaveTimer?.cancel();
    final hasText =
        _titleController.text.trim().isNotEmpty ||
        _contentController.text.trim().isNotEmpty;
    final signature = _currentSignature();
    if (!hasText || signature == _lastSavedSignature) {
      if (mounted && _autosaveState != _AutosaveState.idle) {
        setState(() {
          _autosaveState = hasText ? _AutosaveState.saved : _AutosaveState.idle;
        });
      }
      return;
    }

    if (mounted) {
      setState(() => _autosaveState = _AutosaveState.unsaved);
    }
    _autosaveTimer = Timer(
      const Duration(milliseconds: 1200),
      _performAutosave,
    );
  }

  Future<void> _performAutosave() async {
    if (!mounted) return;
    final hasText =
        _titleController.text.trim().isNotEmpty ||
        _contentController.text.trim().isNotEmpty;
    final signature = _currentSignature();
    if (!hasText || signature == _lastSavedSignature) return;

    setState(() => _autosaveState = _AutosaveState.saving);
    final saved = await ref
        .read(digitalNotesControllerProvider.notifier)
        .saveNoteAndReturn(
          id: _editingNoteId,
          title: _titleController.text,
          content: _contentController.text,
          isPinned: _editingPinned,
          isFavorite: _editingFavorite,
          category: _editingCategory,
          tags: NoteMetadata.parseTagInput(_tagsController.text),
          recordHistory: false,
          toolName: widget.toolName,
        );
    if (!mounted) return;
    if (saved != null) {
      setState(() {
        _editingNoteId = saved.id;
        _editingPinned = saved.isPinned;
        _lastSavedSignature = _currentSignature();
        _autosaveState = _AutosaveState.saved;
      });
    } else {
      setState(() => _autosaveState = _AutosaveState.unsaved);
    }
  }

  Future<void> _save() async {
    _autosaveTimer?.cancel();
    final saved = await ref
        .read(digitalNotesControllerProvider.notifier)
        .saveNoteAndReturn(
          id: _editingNoteId,
          title: _titleController.text,
          content: _contentController.text,
          isPinned: _editingPinned,
          isFavorite: _editingFavorite,
          category: _editingCategory,
          tags: NoteMetadata.parseTagInput(_tagsController.text),
          recordHistory: true,
          toolName: widget.toolName,
        );
    if (saved != null && mounted) {
      _resetForm();
    }
  }

  void _resetForm() {
    _autosaveTimer?.cancel();
    _applyingHistory = true;
    _titleController.clear();
    _contentController.clear();
    _tagsController.clear();
    _applyingHistory = false;
    _editHistory.reset(const NoteEditSnapshot(title: '', content: ''));
    setState(() {
      _editingNoteId = null;
      _editingPinned = null;
      _editingFavorite = false;
      _editingCategory = NoteCategories.general;
      _previewMode = false;
      _lastSavedSignature = '';
      _autosaveState = _AutosaveState.idle;
    });
    ref.read(digitalNotesControllerProvider.notifier).clearError();
  }

  void _loadNoteIntoEditor(LocalNote note) {
    _autosaveTimer?.cancel();
    _applyingHistory = true;
    _titleController.text = note.title;
    _contentController.text = note.content;
    _tagsController.text = note.tags.join(', ');
    _applyingHistory = false;
    _editHistory.reset(
      NoteEditSnapshot(title: note.title, content: note.content),
    );
    setState(() {
      _editingNoteId = note.id;
      _editingPinned = note.isPinned;
      _editingFavorite = note.isFavorite;
      _editingCategory = note.category;
      _previewMode = false;
      _lastSavedSignature = _currentSignature();
      _autosaveState = _AutosaveState.saved;
    });
  }

  void _applyFormatting(
    TextEditingValue Function(TextEditingValue current) transform,
  ) {
    final nextValue = transform(_contentController.value);
    _contentController.value = nextValue;
    setState(() {});
  }

  void _undo() {
    final snapshot = _editHistory.undo();
    if (snapshot == null) return;
    _applyingHistory = true;
    _titleController.value = TextEditingValue(
      text: snapshot.title,
      selection: TextSelection.collapsed(offset: snapshot.title.length),
    );
    _contentController.value = TextEditingValue(
      text: snapshot.content,
      selection: TextSelection.collapsed(offset: snapshot.content.length),
    );
    _applyingHistory = false;
    _scheduleAutosave();
    setState(() {});
  }

  void _redo() {
    final snapshot = _editHistory.redo();
    if (snapshot == null) return;
    _applyingHistory = true;
    _titleController.value = TextEditingValue(
      text: snapshot.title,
      selection: TextSelection.collapsed(offset: snapshot.title.length),
    );
    _contentController.value = TextEditingValue(
      text: snapshot.content,
      selection: TextSelection.collapsed(offset: snapshot.content.length),
    );
    _applyingHistory = false;
    _scheduleAutosave();
    setState(() {});
  }

  Future<void> _confirmAndDelete(LocalNote note, AppLocalizations l10n) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteNoteConfirmTitle),
        content: Text(l10n.deleteNoteConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      if (_editingNoteId == note.id) {
        _resetForm();
      }
      await ref
          .read(digitalNotesControllerProvider.notifier)
          .deleteNote(note.id);
    }
  }

  String _formatUpdatedTime(DateTime utcTime) {
    final local = utcTime.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final runState = ref.watch(digitalNotesControllerProvider);
    final controller = ref.read(digitalNotesControllerProvider.notifier);
    final notes = runState.output?.notes ?? const [];
    final hasSearchQuery = _searchController.text.trim().isNotEmpty;

    final autosaveLabel = switch (_autosaveState) {
      _AutosaveState.idle => null,
      _AutosaveState.unsaved => l10n.notesAutosaveUnsaved,
      _AutosaveState.saving => l10n.notesAutosaveSaving,
      _AutosaveState.saved => l10n.notesAutosaveSaved,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SyncStatusCard(compact: true),
        const SizedBox(height: AppSpacing.md),
        TechHubCard(
          backgroundColor: colors.surfaceVariant,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              TechHubIcon(
                AppIcons.digitalNotes,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  l10n.notesLocalOnlyNotice,
                  style: theme.textTheme.bodySmall,
                ),
              ),
              if (autosaveLabel != null)
                Text(
                  autosaveLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: _autosaveState == _AutosaveState.saved
                        ? colors.success
                        : theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (runState.errorCode != null) ...[
          ToolInlineError(
            message: ToolValidationMessageMapper.resolve(
              runState.errorCode!,
              l10n,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        TechHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // TextField #0: Note Title (preserved order for widget tests)
              TechHubTextField(
                controller: _titleController,
                label: l10n.noteTitleLabel,
                hintText: l10n.noteTitleHint,
                prefixIcon: Icons.title_rounded,
                prefixSvgIcon: AppIcons.edit,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.noteContentLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => _previewMode = !_previewMode),
                    child: Text(
                      _previewMode
                          ? l10n.noteEditModeLabel
                          : l10n.notePreviewModeLabel,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxs),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  _FormatToolbarButton(
                    label: 'H1',
                    tooltip: 'Heading',
                    onPressed: _previewMode
                        ? null
                        : () => _applyFormatting(
                            NoteFormattingHelper.cycleHeading,
                          ),
                  ),
                  _FormatToolbarButton(
                    label: 'B',
                    bold: true,
                    tooltip: 'Bold',
                    onPressed: _previewMode
                        ? null
                        : () => _applyFormatting(
                            (v) => NoteFormattingHelper.toggleInlineMarker(
                              v,
                              prefix: '**',
                              suffix: '**',
                              placeholder: 'bold',
                            ),
                          ),
                  ),
                  _FormatToolbarButton(
                    label: 'I',
                    italic: true,
                    tooltip: 'Italic',
                    onPressed: _previewMode
                        ? null
                        : () => _applyFormatting(
                            (v) => NoteFormattingHelper.toggleInlineMarker(
                              v,
                              prefix: '*',
                              suffix: '*',
                              placeholder: 'italic',
                            ),
                          ),
                  ),
                  _FormatToolbarButton(
                    label: 'U',
                    underline: true,
                    tooltip: 'Underline',
                    onPressed: _previewMode
                        ? null
                        : () => _applyFormatting(
                            (v) => NoteFormattingHelper.toggleInlineMarker(
                              v,
                              prefix: '<u>',
                              suffix: '</u>',
                              placeholder: 'underline',
                            ),
                          ),
                  ),
                  _FormatToolbarButton(
                    label: '• List',
                    tooltip: 'Bullet list',
                    onPressed: _previewMode
                        ? null
                        : () => _applyFormatting(
                            NoteFormattingHelper.toggleBulletList,
                          ),
                  ),
                  _FormatToolbarButton(
                    label: '1. List',
                    tooltip: 'Numbered list',
                    onPressed: _previewMode
                        ? null
                        : () => _applyFormatting(
                            NoteFormattingHelper.toggleNumberedList,
                          ),
                  ),
                  IconButton(
                    tooltip: l10n.noteUndoTooltip,
                    visualDensity: VisualDensity.compact,
                    onPressed: (!_previewMode && _editHistory.canUndo)
                        ? _undo
                        : null,
                    icon: const Icon(Icons.undo_rounded, size: 18),
                  ),
                  IconButton(
                    tooltip: l10n.noteRedoTooltip,
                    visualDensity: VisualDensity.compact,
                    onPressed: (!_previewMode && _editHistory.canRedo)
                        ? _redo
                        : null,
                    icon: const Icon(Icons.redo_rounded, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              if (_previewMode)
                Container(
                  constraints: const BoxConstraints(minHeight: 112),
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: AppRadii.input,
                  ),
                  child: FormattedNotePreview(content: _contentController.text),
                )
              else
                // TextField #1: Note Content (preserved order for widget tests)
                TextFormField(
                  controller: _contentController,
                  minLines: 4,
                  maxLines: 8,
                  decoration: InputDecoration(hintText: l10n.noteContentHint),
                ),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _contentController,
                builder: (context, value, _) => Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    icon: const Icon(Icons.auto_awesome_outlined),
                    label: Text(l10n.summarySend),
                    onPressed: value.text.trim().isEmpty
                        ? null
                        : () => openSummaryEditor(context, ref, value.text),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
                title: Text(
                  l10n.toolAdvancedOptionsTitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l10n.noteCategoryLabel,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final cat in NoteCategories.all)
                        ChoiceChip(
                          label: Text(cat),
                          selected: _editingCategory == cat,
                          onSelected: (_) {
                            setState(() => _editingCategory = cat);
                            _scheduleAutosave();
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TechHubTextField(
                    controller: _tagsController,
                    label: l10n.noteTagsLabel,
                    hintText: l10n.noteTagsHint,
                    onChanged: (_) => _scheduleAutosave(),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: _editingFavorite,
                    title: Text(l10n.favoriteNoteTooltip),
                    onChanged: (value) {
                      setState(() => _editingFavorite = value);
                      _scheduleAutosave();
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ToolActionButtons(
                primaryLabel: l10n.saveNoteAction,
                primaryIcon: Icons.save_outlined,
                primarySvgIcon: AppIcons.save,
                isLoading: runState.isRunning,
                onPrimaryPressed: runState.isRunning ? null : _save,
                onResetPressed: _resetForm,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TechHubSearchBar(
          controller: _searchController,
          hintText: l10n.searchNotesHint,
          onChanged: (value) {
            setState(() {});
            controller.search(value);
          },
          onClear: () {
            _searchController.clear();
            setState(() {});
            controller.search('');
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: Text(l10n.noteFilterAll),
                selected: controller.filterMode == NoteFilterMode.all,
                onSelected: (_) => controller.setFilterMode(NoteFilterMode.all),
              ),
              const SizedBox(width: AppSpacing.xs),
              ChoiceChip(
                label: Text(l10n.noteFilterPinned),
                selected: controller.filterMode == NoteFilterMode.pinned,
                onSelected: (_) =>
                    controller.setFilterMode(NoteFilterMode.pinned),
              ),
              const SizedBox(width: AppSpacing.xs),
              ChoiceChip(
                label: Text(l10n.noteFilterFavorites),
                selected: controller.filterMode == NoteFilterMode.favorites,
                onSelected: (_) =>
                    controller.setFilterMode(NoteFilterMode.favorites),
              ),
              const SizedBox(width: AppSpacing.sm),
              DropdownButton<NoteSortOrder>(
                value: controller.sortOrder,
                underline: const SizedBox.shrink(),
                items: [
                  DropdownMenuItem(
                    value: NoteSortOrder.updatedDesc,
                    child: Text(l10n.noteSortUpdated),
                  ),
                  DropdownMenuItem(
                    value: NoteSortOrder.createdDesc,
                    child: Text(l10n.noteSortCreated),
                  ),
                  DropdownMenuItem(
                    value: NoteSortOrder.titleAsc,
                    child: Text(l10n.noteSortTitle),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) controller.setSortOrder(val);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (notes.isEmpty)
          TechHubCard(
            child: TechHubEmptyState(
              icon: hasSearchQuery
                  ? Icons.search_off_rounded
                  : Icons.sticky_note_2_outlined,
              svgIcon: hasSearchQuery ? AppIcons.search : AppIcons.digitalNotes,
              illustration: AppIllustrations.digitalNotes,
              title: hasSearchQuery
                  ? l10n.notesNoSearchResultsTitle
                  : l10n.notesEmptyTitle,
              subtitle: hasSearchQuery
                  ? l10n.notesNoSearchResultsSubtitle
                  : l10n.notesEmptySubtitle,
            ),
          )
        else
          for (var i = 0; i < notes.length; i++) ...[
            TechHubCard(
              onTap: () => _loadNoteIntoEditor(notes[i]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notes[i].title,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${l10n.updatedLabel}: ${_formatUpdatedTime(notes[i].updatedAt)}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (notes[i].isPinned)
                        Padding(
                          padding: const EdgeInsets.only(left: AppSpacing.xs),
                          child: Chip(
                            label: Text(l10n.pinnedBadgeLabel),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                    ],
                  ),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 0,
                    children: [
                      IconButton(
                        tooltip: notes[i].isFavorite
                            ? l10n.unfavoriteNoteTooltip
                            : l10n.favoriteNoteTooltip,
                        onPressed: () => controller.toggleFavorite(notes[i].id),
                        icon: Icon(
                          notes[i].isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 18,
                          color: notes[i].isFavorite ? colors.accent : null,
                        ),
                      ),
                      IconButton(
                        tooltip: notes[i].isPinned
                            ? l10n.unpinNoteTooltip
                            : l10n.pinNoteTooltip,
                        onPressed: () => controller.togglePin(notes[i].id),
                        icon: Icon(
                          notes[i].isPinned
                              ? Icons.push_pin_rounded
                              : Icons.push_pin_outlined,
                          size: 18,
                          color: notes[i].isPinned
                              ? theme.colorScheme.primary
                              : null,
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.copyAction,
                        onPressed: () => copyToolResult(
                          context,
                          '${notes[i].title}\n${notes[i].content}',
                        ),
                        icon: const TechHubIcon(AppIcons.copy, size: 18),
                      ),
                      IconButton(
                        tooltip: l10n.shareAction,
                        onPressed: () => SharePlus.instance.share(
                          ShareParams(
                            text: '${notes[i].title}\n\n${notes[i].content}',
                          ),
                        ),
                        icon: const TechHubIcon(AppIcons.share, size: 18),
                      ),
                      IconButton(
                        tooltip: l10n.deleteNoteTooltip,
                        onPressed: () => _confirmAndDelete(notes[i], l10n),
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                  if (notes[i].category != NoteCategories.general ||
                      notes[i].tags.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (notes[i].category != NoteCategories.general)
                          Chip(
                            label: Text(notes[i].category),
                            visualDensity: VisualDensity.compact,
                          ),
                        for (final tag in notes[i].tags)
                          Chip(
                            label: Text('#$tag'),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                  ],
                  if (notes[i].content.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    FormattedNotePreview(
                      content: notes[i].content,
                      maxBlocks: 6,
                    ),
                  ],
                  if (notes[i].hasConflict) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: colors.accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: colors.accent.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              TechHubIcon(
                                AppIcons.warning,
                                size: 16,
                                color: colors.accent,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  l10n.syncConflictNoteWarning,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (notes[i].conflictServerTitle != null) ...[
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              l10n.syncConflictServerPreview(
                                notes[i].conflictServerTitle!,
                              ),
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                          const SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: AppSpacing.xs,
                            children: [
                              OutlinedButton(
                                onPressed: () => controller
                                    .resolveConflictKeepLocal(notes[i].id),
                                child: Text(l10n.keepLocalVersionAction),
                              ),
                              FilledButton(
                                onPressed: () => controller
                                    .resolveConflictUseServer(notes[i].id),
                                child: Text(l10n.useServerVersionAction),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (i < notes.length - 1) const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

class _FormatToolbarButton extends StatelessWidget {
  const _FormatToolbarButton({
    required this.label,
    required this.tooltip,
    required this.onPressed,
    this.bold = false,
    this.italic = false,
    this.underline = false,
  });

  final String label;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool bold;
  final bool italic;
  final bool underline;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(38, 36),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          visualDensity: VisualDensity.compact,
        ),
        onPressed: onPressed,
        child: Text(
          label,
          style: TextStyle(
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            fontStyle: italic ? FontStyle.italic : FontStyle.normal,
            decoration: underline
                ? TextDecoration.underline
                : TextDecoration.none,
          ),
        ),
      ),
    );
  }
}
