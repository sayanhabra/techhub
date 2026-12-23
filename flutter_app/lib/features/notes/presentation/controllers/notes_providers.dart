import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/storage/database_providers.dart';
import 'package:techhub_app/features/notes/data/drift_notes_repository.dart';
import 'package:techhub_app/features/notes/data/note_metadata_store.dart';
import 'package:techhub_app/features/notes/domain/notes_repository.dart';
import 'package:techhub_app/features/sync/presentation/sync_controller.dart';

part 'notes_providers.g.dart';

@Riverpod(keepAlive: true)
NoteMetadataStore noteMetadataStore(Ref ref) {
  return NoteMetadataStore(
    prefs: ref.watch(sharedPreferencesProvider),
    readOwnerUserId: () => ref.read(activeOwnerUserIdProvider),
  );
}

@Riverpod(keepAlive: true)
NotesRepository notesRepository(Ref ref) {
  return DriftNotesRepository(
    db: ref.watch(appDatabaseProvider),
    migrator: ref.watch(legacyDataMigratorProvider),
    readOwnerUserId: () => ref.read(activeOwnerUserIdProvider),
    syncQueue: ref.watch(syncQueueRepositoryProvider),
  );
}
