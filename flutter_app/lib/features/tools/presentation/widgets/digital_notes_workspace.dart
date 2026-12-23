import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/sync/presentation/sync_status_widget.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tool_execution_controllers.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Offline-first Digital Notes workspace mapped to `digital-notes`,
/// backed by Drift SQLite with search, pinning, edit, and delete confirmation.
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
  String? _editingNoteId;
  bool? _editingPinned;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final ok = await ref
        .read(digitalNotesControllerProvider.notifier)
        .saveNote(
          id: _editingNoteId,
          title: _titleController.text,
          content: _contentController.text,
          isPinned: _editingPinned,
          toolName: widget.toolName,
        );
    if (ok && mounted) {
      _resetForm();
    }
  }

  void _resetForm() {
    _titleController.clear();
    _contentController.clear();
    setState(() {
      _editingNoteId = null;
      _editingPinned = null;
    });
    ref.read(digitalNotesControllerProvider.notifier).clearError();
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
    final notes = runState.output?.notes ?? const [];
    final hasSearchQuery = _searchController.text.trim().isNotEmpty;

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
              TechHubTextField(
                controller: _titleController,
                label: l10n.noteTitleLabel,
                hintText: l10n.noteTitleHint,
                prefixIcon: Icons.title_rounded,
                prefixSvgIcon: AppIcons.edit,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.noteContentLabel,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              TextFormField(
                controller: _contentController,
                minLines: 4,
                maxLines: 8,
                decoration: InputDecoration(hintText: l10n.noteContentHint),
              ),
              const SizedBox(height: AppSpacing.lg),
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
            ref.read(digitalNotesControllerProvider.notifier).search(value);
          },
          onClear: () {
            _searchController.clear();
            setState(() {});
            ref.read(digitalNotesControllerProvider.notifier).search('');
          },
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
              onTap: () {
                setState(() {
                  _editingNoteId = notes[i].id;
                  _editingPinned = notes[i].isPinned;
                  _titleController.text = notes[i].title;
                  _contentController.text = notes[i].content;
                });
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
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
                          padding: const EdgeInsets.only(right: AppSpacing.xs),
                          child: Chip(
                            label: Text(l10n.pinnedBadgeLabel),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      IconButton(
                        tooltip: notes[i].isPinned
                            ? l10n.unpinNoteTooltip
                            : l10n.pinNoteTooltip,
                        onPressed: () => ref
                            .read(digitalNotesControllerProvider.notifier)
                            .togglePin(notes[i].id),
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
                  if (notes[i].content.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(notes[i].content, style: theme.textTheme.bodyMedium),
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
                                onPressed: () => ref
                                    .read(
                                      digitalNotesControllerProvider.notifier,
                                    )
                                    .resolveConflictKeepLocal(notes[i].id),
                                child: Text(l10n.keepLocalVersionAction),
                              ),
                              FilledButton(
                                onPressed: () => ref
                                    .read(
                                      digitalNotesControllerProvider.notifier,
                                    )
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
