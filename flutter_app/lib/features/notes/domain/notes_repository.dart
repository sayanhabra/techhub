import 'package:techhub_app/features/notes/domain/note_item.dart';

/// Local persistence contract for Digital Notes.
abstract interface class NotesRepository {
  Stream<List<NoteItem>> watchNotes({String query = ''});

  Future<List<NoteItem>> getNotes({String query = ''});

  Future<NoteItem> saveNote({
    String? id,
    required String title,
    required String content,
    bool? isPinned,
  });

  Future<NoteItem?> togglePin(String id);

  Future<void> deleteNote(String id);

  Future<NoteItem?> resolveConflictKeepLocal(String id);

  Future<NoteItem?> resolveConflictUseServer(String id);
}
