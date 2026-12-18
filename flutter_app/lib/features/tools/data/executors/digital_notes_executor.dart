import 'package:techhub_app/features/notes/domain/note_item.dart';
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
class DigitalNotesExecutor
    implements ToolExecutor<DigitalNotesInput, DigitalNotesOutput> {
  const DigitalNotesExecutor(this._store, {this._notesRepository});

  static const String toolSlug = 'digital-notes';
  static const int maxTitleLength = 120;
  static const int maxContentLength = 20000;

  final LocalNotesStore _store;
  final NotesRepository? _notesRepository;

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
            active = _fromNoteItem(
              await repo.saveNote(
                id: input.id,
                title: input.title,
                content: input.content,
                isPinned: input.isPinned,
              ),
            );
          case DigitalNoteAction.togglePin:
            final toggled = await repo.togglePin(input.id!.trim());
            if (toggled != null) {
              active = _fromNoteItem(toggled);
            }
          case DigitalNoteAction.delete:
            await repo.deleteNote(input.id!.trim());
          case DigitalNoteAction.resolveKeepLocal:
            final resolved = await repo.resolveConflictKeepLocal(
              input.id!.trim(),
            );
            if (resolved != null) {
              active = _fromNoteItem(resolved);
            }
          case DigitalNoteAction.resolveUseServer:
            final resolved = await repo.resolveConflictUseServer(
              input.id!.trim(),
            );
            if (resolved != null) {
              active = _fromNoteItem(resolved);
            }
        }

        final notes = (await repo.getNotes(
          query: input.query,
        )).map(_fromNoteItem).toList(growable: false);
        sw.stop();
        return ToolExecutionSuccess(
          output: DigitalNotesOutput(notes: notes, activeNote: active),
          summary: '${notes.length} local notes',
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
          active = LocalNote(
            id: noteId,
            title: title.isEmpty ? 'Untitled Note' : title,
            content: content,
            isPinned: input.isPinned ?? prior?.isPinned ?? false,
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
              createdAt: current.createdAt,
              updatedAt: DateTime.now().toUtc(),
            );
            existing[idx] = active;
            await _store.saveNotes(existing);
          }
        case DigitalNoteAction.delete:
          existing.removeWhere((n) => n.id == input.id!.trim());
          await _store.saveNotes(existing);
      }

      final sorted = _filterAndSort(existing, input.query);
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

  static LocalNote _fromNoteItem(NoteItem item) {
    return LocalNote(
      id: item.id,
      title: item.title,
      content: item.content,
      isPinned: item.isPinned,
      createdAt: item.createdAt,
      updatedAt: item.updatedAt,
      syncStatus: item.syncStatus,
      conflictServerTitle: item.conflictServerTitle,
      conflictServerContent: item.conflictServerContent,
    );
  }

  static List<LocalNote> _filterAndSort(List<LocalNote> items, String query) {
    final needle = query.trim().toLowerCase();
    final filtered = needle.isEmpty
        ? List<LocalNote>.from(items)
        : items
              .where(
                (n) =>
                    n.title.toLowerCase().contains(needle) ||
                    n.content.toLowerCase().contains(needle),
              )
              .toList();
    filtered.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return filtered;
  }
}
