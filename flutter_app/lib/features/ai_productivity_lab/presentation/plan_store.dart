import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/storage/app_database.dart'
    show guestOwnerUserId;
import 'package:techhub_app/core/storage/writing_draft_storage.dart';
import '../domain/productivity.dart';
import 'providers.dart';

final planStoreProvider = Provider.family<PlanStore, String>((ref, owner) {
  final current = ref.watch(productivityOwnerProvider);

  return PlanStore(
    owner,
    ref.read(sharedPreferencesProvider),
    () =>
        owner != guestOwnerUserId &&
        current == owner &&
        ref.mounted &&
        ref.read(productivityOwnerProvider) == owner,
    (drafts) => _refresh(ref, owner, drafts),
  );
});
final savedPlansProvider = FutureProvider.autoDispose
    .family<List<Json>, String>(
      (ref, owner) => ref.watch(planStoreProvider(owner)).plans(),
      retry: (_, _) => null,
    );
final planningDraftsProvider = FutureProvider.autoDispose.family<Json, String>(
  (ref, owner) => ref.watch(planStoreProvider(owner)).drafts(),
  retry: (_, _) => null,
);

class PlanStore {
  PlanStore(this.owner, this.prefs, this.active, this.updated);
  final String owner;
  final SharedPreferences prefs;
  final bool Function() active;
  final void Function(bool) updated;
  void guard() {
    if (!active()) throw StateError('Account changed');
  }

  Future<List<Json>> _read() async {
    guard();
    final raw = await ProductivitySlots.read(owner);
    final key = ProductivitySlots.legacy(owner);
    final old = prefs.getStringList(key);
    final rows = raw != null
        ? (jsonDecode(raw) as List).cast<Json>().toList()
        : [for (final item in old ?? <String>[]) jsonDecode(item) as Json];
    for (final r in rows) {
      final tool = ProductivityTool.byId[r['tool']];
      if (tool == null ||
          r['id'] is! String ||
          r['title'] is! String ||
          DateTime.tryParse(r['time'] as String) == null ||
          r['used'] is! int ||
          r['remaining'] is! int) {
        throw const FormatException();
      }
      parsePlan(tool, r['data'] as Json);
    }
    guard();
    if (old != null) {
      if (raw == null) {
        await ProductivitySlots.write(owner, jsonEncode(rows));
      } else if (old.any(
        (item) => !rows.any((r) => r['id'] == (jsonDecode(item) as Json)['id']),
      )) {
        throw StateError('Unmerged legacy data');
      }
      guard();
      if (!await prefs.remove(key)) throw StateError('Migration failed');
    }
    guard();
    return rows;
  }

  Future<List<Json>> plans() => ProductivitySlots.exclusive(_read);
  Future<void> change(void Function(List<Json>) update) =>
      ProductivitySlots.exclusive(() async {
        final rows = await _read();
        guard();
        update(rows);
        await ProductivitySlots.write(
          owner,
          rows.isEmpty ? null : jsonEncode(rows.take(20).toList()),
        );
        guard();
        updated(false);
      });
  Future<void> clear() => ProductivitySlots.exclusive(() async {
    guard();
    final legacy = ProductivitySlots.legacy(owner);
    if (prefs.containsKey(legacy) && !await prefs.remove(legacy)) {
      throw StateError('Clear failed');
    }
    guard();
    await ProductivitySlots.write(owner, null);
    guard();
    updated(false);
  });
  Future<void> toggle(String id) => change((list) {
    final current = list.singleWhere((r) => r['id'] == id);
    current['favorite'] = current['favorite'] != true;
  });
  Future<void> save(Json row) => change((rows) {
    final index = rows.indexWhere((r) => r['id'] == row['id']);
    final favorite = index >= 0 && rows.removeAt(index)['favorite'] == true;
    rows.insert(0, {...row, 'favorite': favorite});
  });
  Future<Json> _drafts() async {
    guard();
    final raw = await ProductivitySlots.read(owner, drafts: true);
    guard();
    return raw == null ? {} : jsonDecode(raw) as Json;
  }

  Future<Json> drafts() => ProductivitySlots.exclusive(_drafts);
  Future<void> draft(ProductivityTool tool, Json? data) =>
      ProductivitySlots.exclusive(() async {
        if (tool.category != ProductivityCategory.planning) {
          throw const FormatException();
        }
        final all = await _drafts();
        if (data == null) {
          all.remove(tool.id);
        } else {
          all[tool.id] = data;
        }
        guard();
        await ProductivitySlots.write(
          owner,
          all.isEmpty ? null : jsonEncode(all),
          drafts: true,
        );
        guard();
        updated(true);
      });
}

void _refresh(Ref ref, String owner, bool drafts) {
  if (drafts) {
    ref.invalidate(planningDraftsProvider(owner));
  } else {
    ref.invalidate(savedPlansProvider(owner));
  }
}
