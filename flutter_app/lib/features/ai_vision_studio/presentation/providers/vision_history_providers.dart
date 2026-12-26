import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/features/ai_vision_studio/data/vision_history_store.dart';
import 'package:techhub_app/features/ai_vision_studio/domain/models/vision_history_item.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';

/// Resolves the active local storage owner ID (strictly isolating accounts).
final visionHistoryOwnerProvider = Provider<String>((ref) {
  final auth = ref.watch(authControllerProvider);
  final id = auth.user?.id.trim();
  if (auth.isAuthenticated && id != null && id.isNotEmpty) {
    return id;
  }
  return 'guest';
});

final visionHistoryStoreProvider = Provider<VisionHistoryStore>((ref) {
  return VisionHistoryStore(ref.watch(sharedPreferencesProvider));
});

/// Reactive owner-scoped controller for Vision Studio history & favorites.
class VisionHistoryController extends Notifier<List<VisionHistoryItem>> {
  @override
  List<VisionHistoryItem> build() {
    final owner = ref.watch(visionHistoryOwnerProvider);
    final store = ref.watch(visionHistoryStoreProvider);
    return store.load(owner);
  }

  String get _owner => ref.read(visionHistoryOwnerProvider);
  VisionHistoryStore get _store => ref.read(visionHistoryStoreProvider);

  Future<void> save(VisionHistoryItem item) async {
    state = await _store.upsert(_owner, item);
  }

  Future<void> toggleFavorite(String id) async {
    state = await _store.toggleFavorite(_owner, id);
  }

  Future<void> delete(String id) async {
    state = await _store.deleteItem(_owner, id);
  }

  Future<void> clearAll() async {
    await _store.clearAll(_owner);
    state = const [];
  }

  Future<int> clearCachedThumbnails() async {
    final deleted = await _store.clearCachedThumbnails(_owner);
    state = _store.load(_owner);
    return deleted;
  }

  Future<void> pruneExpired() async {
    state = await _store.pruneExpired(_owner);
  }
}

final visionHistoryControllerProvider =
    NotifierProvider<VisionHistoryController, List<VisionHistoryItem>>(
      VisionHistoryController.new,
    );
