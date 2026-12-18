import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Temporary in-memory presentation state for Phase 3 Favorites UI testing.
///
/// Persistent local favorites and authenticated backend sync will be
/// implemented in Phase 8.
class DemoFavoritesController extends Notifier<Set<String>> {
  @override
  Set<String> build() => const <String>{};

  void toggle(String slug) {
    if (state.contains(slug)) {
      state = {...state}..remove(slug);
    } else {
      state = {...state, slug};
    }
  }

  void remove(String slug) {
    if (!state.contains(slug)) return;
    state = {...state}..remove(slug);
  }
}

final demoFavoritesProvider =
    NotifierProvider<DemoFavoritesController, Set<String>>(
  DemoFavoritesController.new,
);
