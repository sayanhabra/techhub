import 'package:techhub_app/features/notes/data/note_metadata_store.dart';
import 'package:techhub_app/features/notes/domain/note_item.dart';
import 'package:techhub_app/features/notes/domain/note_metadata.dart';
import 'package:techhub_app/features/notes/domain/notes_repository.dart';
import 'package:techhub_app/features/tools/data/local_notes_store.dart';
import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';

/// Offline-first notes executor mapped to `digital-notes` (`hybrid` in catalog).
///
/// Uses [NotesRepository] (Drift SQLite + outgoing sync queue) when supplied;
/// falls back cleanly to [LocalNotesStore] when instantiated directly in unit tests.
/// Persists organizational metadata (`isFavorite`, `category`, `tags`) via
/// [NoteMetadataStore] without altering Drift v5 tables or sync API payloads.
class DigitalNotesExecutor
    implements ToolExecutor<DigitalNotesInput, DigitalNotesOutput> {
  DigitalNotesExecutor(
    this._store, {
    this._notesRepository,
    NoteMetadataStore? metadataStore,
  }) : _metadataStore = metadataStore ?? NoteMetadataStore();

  static const String toolSlug = 'digital-notes';
  static const int maxTitleLength = 120;
  static const int maxContentLength = 20000;

  final LocalNotesStore _store;
  final NotesRepository? _notesRepository;
  final NoteMetadataStore _metadataStore;

  @override
  String get slug => toolSlug;

  @override
  ToolCapabilityKind get capabilityKind => ToolCapabilityKind.hybrid;

  @override
  ToolValidationCode? validate(DigitalNotesInput input) {
    if (input.action == DigitalNoteAction.save) {
      final title = input.title.trim();
      final content = input.content.trim();
      if ((title.isEmpty && content.isEmpty) ||
          title.length > maxTitleLength ||
          content.length > maxContentLength) {
        return ToolValidationCode.invalidNoteInput;
      }
    } else if (input.action == DigitalNoteAction.delete ||
        input.action == DigitalNoteAction.togglePin ||
        input.action == DigitalNoteAction.toggleFavorite ||
        input.action == DigitalNoteAction.resolveKeepLocal ||
        input.action == DigitalNoteAction.resolveUseServer) {
      if (input.id == null || input.id!.trim().isEmpty) {
        return ToolValidationCode.invalidNoteInput;
      }
    }
    return null;
  }

  @override
  Future<ToolExecutionResult<DigitalNotesOutput>> execute(
    DigitalNotesInput input,
  ) async {
    final sw = Stopwatch()..start();
    final validationError = validate(input);
    if (validationError != null) {
      return ToolExecutionFailure(code: validationError);
    }

    try {
      final repo = _notesRepository;
      if (repo != null) {
        LocalNote? active;
        switch (input.action) {
          case DigitalNoteAction.list:
            break;
          case DigitalNoteAction.save:
            final saved = await repo.saveNote(
              id: input.id,
              title: input.title,
              content: input.content,
              isPinned: input.isPinned,
            );
            final existingMeta = await _metadataStore.getForNote(saved.id);
            final nextMeta = existingMeta.copyWith(
              isFavorite: input.isFavorite ?? existingMeta.isFavorite,
              category: input.category ?? existingMeta.category,
              tags: input.tags ?? existingMeta.tags,
            );
            await _metadataStore.saveForNote(saved.id, nextMeta);
            active = _fromNoteItem(saved, nextMeta);
          case DigitalNoteAction.togglePin:
            final toggled = await repo.togglePin(input.id!.trim());
            if (toggled != null) {
              final meta = await _metadataStore.getForNote(toggled.id);
              active = _fromNoteItem(toggled, meta);
            }
          case DigitalNoteAction.toggleFavorite:
            final targetId = input.id!.trim();
            final allNotes = await repo.getNotes();
            final match = allNotes.where((n) => n.id == targetId).firstOrNull;
            if (match != null) {
              final existingMeta = await _metadataStore.getForNote(targetId);
              final nextMeta = existingMeta.copyWith(
                isFavorite: !existingMeta.isFavorite,
              );
              await _metadataStore.saveForNote(targetId, nextMeta);
              active = _fromNoteItem(match, nextMeta);
            }
          case DigitalNoteAction.delete:
            final targetId = input.id!.trim();
            await repo.deleteNote(targetId);
            await _metadataStore.deleteForNote(targetId);
          case DigitalNoteAction.resolveKeepLocal:
            final resolved = await repo.resolveConflictKeepLocal(
              input.id!.trim(),
            );
            if (resolved != null) {
              final meta = await _metadataStore.getForNote(resolved.id);
              active = _fromNoteItem(resolved, meta);
            }
          case DigitalNoteAction.resolveUseServer:
            final resolved = await repo.resolveConflictUseServer(
              input.id!.trim(),
            );
            if (resolved != null) {
              final meta = await _metadataStore.getForNote(resolved.id);
              active = _fromNoteItem(resolved, meta);
            }
        }

        final metaMap = await _metadataStore.loadAll();
        final rawItems = await repo.getNotes();
        final merged = rawItems
            .map(
              (item) =>
                  _fromNoteItem(item, metaMap[item.id] ?? const NoteMetadata()),
            )
            .toList(growable: false);
        final filtered = _filterAndSort(merged, input);
        sw.stop();
        return ToolExecutionSuccess(
          output: DigitalNotesOutput(notes: filtered, activeNote: active),
          summary: '${filtered.length} local notes',
          executedAt: DateTime.now().toUtc(),
          durationMs: sw.elapsedMilliseconds,
        );
      }

      // Fallback store path for unit tests constructing DigitalNotesExecutor directly.
      final existing = List<LocalNote>.from(await _store.loadNotes());
      LocalNote? active;

      switch (input.action) {
        case DigitalNoteAction.list:
        case DigitalNoteAction.resolveKeepLocal:
        case DigitalNoteAction.resolveUseServer:
          break;
        case DigitalNoteAction.save:
          final now = DateTime.now().toUtc();
          final noteId = input.id?.trim().isNotEmpty == true
              ? input.id!.trim()
              : 'note-${now.microsecondsSinceEpoch}';
          final existingIdx = existing.indexWhere((n) => n.id == noteId);
          final prior = existingIdx >= 0 ? existing[existingIdx] : null;
          final title = input.title.trim();
          final content = input.content.trim();
          final nextMeta = NoteMetadata(
            isFavorite: input.isFavorite ?? prior?.isFavorite ?? false,
            category:
                input.category ?? prior?.category ?? NoteCategories.general,
            tags: input.tags ?? prior?.tags ?? const [],
          );
          await _metadataStore.saveForNote(noteId, nextMeta);
          active = LocalNote(
            id: noteId,
            title: title.isEmpty ? 'Untitled Note' : title,
            content: content,
            isPinned: input.isPinned ?? prior?.isPinned ?? false,
            isFavorite: nextMeta.isFavorite,
            category: nextMeta.category,
            tags: nextMeta.tags,
            createdAt: prior?.createdAt ?? now,
            updatedAt: now,
          );
          existing.removeWhere((n) => n.id == noteId);
          existing.insert(0, active);
          await _store.saveNotes(existing);
        case DigitalNoteAction.togglePin:
          final targetId = input.id!.trim();
          final idx = existing.indexWhere((n) => n.id == targetId);
          if (idx >= 0) {
            final current = existing[idx];
            active = LocalNote(
              id: current.id,
              title: current.title,
              content: current.content,
              isPinned: !current.isPinned,
              isFavorite: current.isFavorite,
              category: current.category,
              tags: current.tags,
              createdAt: current.createdAt,
              updatedAt: DateTime.now().toUtc(),
            );
            existing[idx] = active;
            await _store.saveNotes(existing);
          }
        case DigitalNoteAction.toggleFavorite:
          final targetId = input.id!.trim();
          final idx = existing.indexWhere((n) => n.id == targetId);
          if (idx >= 0) {
            final current = existing[idx];
            final nextFav = !current.isFavorite;
            await _metadataStore.saveForNote(
              targetId,
              NoteMetadata(
                isFavorite: nextFav,
                category: current.category,
                tags: current.tags,
              ),
            );
            active = LocalNote(
              id: current.id,
              title: current.title,
              content: current.content,
              isPinned: current.isPinned,
              isFavorite: nextFav,
              category: current.category,
              tags: current.tags,
              createdAt: current.createdAt,
              updatedAt: DateTime.now().toUtc(),
            );
            existing[idx] = active;
            await _store.saveNotes(existing);
          }
        case DigitalNoteAction.delete:
          final targetId = input.id!.trim();
          existing.removeWhere((n) => n.id == targetId);
          await _metadataStore.deleteForNote(targetId);
          await _store.saveNotes(existing);
      }

      final sorted = _filterAndSort(existing, input);
      sw.stop();
      return ToolExecutionSuccess(
        output: DigitalNotesOutput(
          notes: List<LocalNote>.unmodifiable(sorted),
          activeNote: active,
        ),
        summary: '${sorted.length} local notes',
        executedAt: DateTime.now().toUtc(),
        durationMs: sw.elapsedMilliseconds,
      );
    } catch (error) {
      return ToolExecutionFailure(
        code: ToolValidationCode.executionFailed,
        detail: error.toString(),
      );
    }
  }

  static LocalNote _fromNoteItem(NoteItem item, NoteMetadata meta) {
    return LocalNote(
      id: item.id,
      title: item.title,
      content: item.content,
      isPinned: item.isPinned,
      isFavorite: meta.isFavorite,
      category: meta.category,
      tags: meta.tags,
      createdAt: item.createdAt,
      updatedAt: item.updatedAt,
      syncStatus: item.syncStatus,
      conflictServerTitle: item.conflictServerTitle,
      conflictServerContent: item.conflictServerContent,
    );
  }

  static List<LocalNote> _filterAndSort(
    List<LocalNote> items,
    DigitalNotesInput input,
  ) {
    final needle = input.query.trim().toLowerCase();
    final categoryFilter = input.categoryFilter?.trim().toLowerCase();
    final tagFilter = input.tagFilter?.trim().toLowerCase();

    final filtered = items.where((n) {
      switch (input.filterMode) {
        case NoteFilterMode.all:
          break;
        case NoteFilterMode.pinned:
          if (!n.isPinned) return false;
        case NoteFilterMode.favorites:
          if (!n.isFavorite) return false;
      }

      if (categoryFilter != null &&
          categoryFilter.isNotEmpty &&
          n.category.toLowerCase() != categoryFilter) {
        return false;
      }

      if (tagFilter != null &&
          tagFilter.isNotEmpty &&
          !n.tags.any((t) => t.toLowerCase() == tagFilter)) {
        return false;
      }

      if (needle.isNotEmpty) {
        final inTitle = n.title.toLowerCase().contains(needle);
        final inContent = n.content.toLowerCase().contains(needle);
        final inCategory = n.category.toLowerCase().contains(needle);
        final inTags = n.tags.any((t) => t.toLowerCase().contains(needle));
        if (!inTitle && !inContent && !inCategory && !inTags) return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      switch (input.sortOrder) {
        case NoteSortOrder.updatedDesc:
          return b.updatedAt.compareTo(a.updatedAt);
        case NoteSortOrder.createdDesc:
          final aCreated = a.createdAt ?? a.updatedAt;
          final bCreated = b.createdAt ?? b.updatedAt;
          return bCreated.compareTo(aCreated);
        case NoteSortOrder.titleAsc:
          final cmp = a.title.toLowerCase().compareTo(b.title.toLowerCase());
          return cmp != 0 ? cmp : b.updatedAt.compareTo(a.updatedAt);
      }
    });
    return List<LocalNote>.unmodifiable(filtered);
  }
}
