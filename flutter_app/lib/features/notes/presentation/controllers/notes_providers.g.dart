// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notes_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(noteMetadataStore)
final noteMetadataStoreProvider = NoteMetadataStoreProvider._();

final class NoteMetadataStoreProvider
    extends
        $FunctionalProvider<
          NoteMetadataStore,
          NoteMetadataStore,
          NoteMetadataStore
        >
    with $Provider<NoteMetadataStore> {
  NoteMetadataStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noteMetadataStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noteMetadataStoreHash();

  @$internal
  @override
  $ProviderElement<NoteMetadataStore> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NoteMetadataStore create(Ref ref) {
    return noteMetadataStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoteMetadataStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoteMetadataStore>(value),
    );
  }
}

String _$noteMetadataStoreHash() => r'9e32e9b9cf0aa32a8c77bfc34c9e2df897b64329';

@ProviderFor(notesRepository)
final notesRepositoryProvider = NotesRepositoryProvider._();

final class NotesRepositoryProvider
    extends
        $FunctionalProvider<NotesRepository, NotesRepository, NotesRepository>
    with $Provider<NotesRepository> {
  NotesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notesRepositoryHash();

  @$internal
  @override
  $ProviderElement<NotesRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NotesRepository create(Ref ref) {
    return notesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotesRepository>(value),
    );
  }
}

String _$notesRepositoryHash() => r'834bdb3e48f9048d0a0992955486faf579ee956f';
