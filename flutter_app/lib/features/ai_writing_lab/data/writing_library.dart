import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/storage/app_database.dart';
import 'package:techhub_app/core/storage/database_providers.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import '../domain/entities/writing_generation.dart';

final writingOwnerProvider = Provider<String?>((ref) {
  final auth = ref.watch(authControllerProvider);
  final id = auth.user?.id.trim();
  return auth.isAuthenticated &&
          id != null &&
          id.isNotEmpty &&
          id != guestOwnerUserId
      ? id
      : null;
});

final writingLibraryProvider = Provider<WritingLibrary?>((ref) {
  final owner = ref.watch(writingOwnerProvider);
  if (owner == null) return null;
  return WritingLibrary._(
    ref.watch(appDatabaseProvider),
    owner,
    () => ref.mounted && ref.read(writingOwnerProvider) == owner,
  );
});

// Separate provider instances prevent a previous account's cached AsyncValue
// being used while the next owner's first database subscription starts.
final writingRecordsProvider = StreamProvider.autoDispose
    .family<List<WritingRecord>, String>((ref, owner) {
      final library = ref.watch(writingLibraryProvider);
      if (library == null || library.owner != owner) {
        return Stream.value(const []);
      }
      return library.watch();
    });

extension SavedWriting on WritingRecord {
  Map<String, String> get options =>
      Map<String, String>.from(jsonDecode(optionsJson) as Map);
  bool get isDraft => outputText == null;
}

class WritingLibrary {
  WritingLibrary._(this.db, this.owner, this.active);
  final AppDatabase db;
  final String owner;
  final bool Function() active;
  void _check() {
    if (!active()) throw StateError('Inactive account');
  }

  Stream<List<WritingRecord>> watch() {
    _check();
    return (db.select(db.writingRecords)
          ..where((t) => t.ownerUserId.equals(owner))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Future<void> delete(String id) async {
    _check();
    await (db.delete(
      db.writingRecords,
    )..where((t) => t.ownerUserId.equals(owner) & t.id.equals(id))).go();
  }

  Future<void> favorite(String id, bool enabled) async {
    _check();
    await (db.update(db.writingRecords)
          ..where((t) => t.ownerUserId.equals(owner) & t.id.equals(id)))
        .write(WritingRecordsCompanion(favorite: Value(enabled)));
  }

  Future<void> save(
    WritingRequest request, {
    WritingResult? result,
    String? draftId,
  }) async {
    _check();
    final now = DateTime.now().toUtc();
    final id = result?.generationId ?? draftId ?? request.requestId;
    final raw =
        result?.subject ??
        result?.suggestedTitle ??
        result?.title ??
        result?.creative?['title'] ??
        result?.marketing?['product_title'] ??
        result?.marketing?['headline'] ??
        request.inputText;
    final title = String.fromCharCodes(
      raw.trim().replaceAll(RegExp(r'\s+'), ' ').runes.take(86),
    );
    final data = WritingRecordsCompanion.insert(
      ownerUserId: owner,
      id: id,
      toolId: request.toolId,
      title: title.isEmpty ? request.toolId : title,
      inputText: request.inputText,
      outputText: Value(result == null ? null : _output(result)),
      language: request.language,
      tone: request.tone,
      lengthSetting: request.length,
      optionsJson: jsonEncode(request.options),
      createdAt: result?.createdAt ?? now,
      updatedAt: result?.createdAt ?? now,
    );
    if (draftId != null && result == null) {
      final changed =
          await (db.update(db.writingRecords)..where(
                (t) =>
                    t.ownerUserId.equals(owner) &
                    t.id.equals(id) &
                    t.outputText.isNull(),
              ))
              .write(data.copyWith(createdAt: const Value.absent()));
      if (changed != 1) throw StateError('Draft unavailable');
    } else {
      await db
          .into(db.writingRecords)
          .insert(data, mode: InsertMode.insertOrIgnore);
    }
  }

  String _output(WritingResult result) {
    final structured = result.marketing ?? result.creative;
    return [
      if (result.title != null) result.title!,
      if (result.subject != null) result.subject!,
      if (result.suggestedTitle != null) result.suggestedTitle!,
      if (structured != null)
        ...structured.entries
            .where((e) => e.key != 'source_language')
            .map((e) => e.value)
      else
        result.result,
      if (result.alternativeSubject != null) result.alternativeSubject!,
      if (result.alternativeTitle != null) result.alternativeTitle!,
      ...result.keyPoints,
      ...result.suggestedActions,
      for (final correction in result.corrections)
        '${correction.original} → ${correction.corrected}\n${correction.explanation}',
      ...result.suggestions,
    ].join('\n\n');
  }
}
