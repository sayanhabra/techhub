import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:techhub_app/core/storage/database_providers.dart';
import 'package:techhub_app/features/catalog/domain/catalog_category.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/features/favorites/data/drift_favorites_repository.dart';
import 'package:techhub_app/features/favorites/domain/favorite_tool.dart';
import 'package:techhub_app/features/favorites/domain/favorites_repository.dart';
import 'package:techhub_app/features/sync/presentation/sync_controller.dart';

part 'favorites_controller.g.dart';

@Riverpod(keepAlive: true)
FavoritesRepository favoritesRepository(Ref ref) {
  return DriftFavoritesRepository(
    ref.watch(appDatabaseProvider),
    readOwnerUserId: () => ref.read(activeOwnerUserIdProvider),
    syncQueue: ref.watch(syncQueueRepositoryProvider),
  );
}

@riverpod
Stream<List<FavoriteTool>> favoritesList(Ref ref) {
  ref.watch(activeOwnerUserIdProvider);
  return ref.watch(favoritesRepositoryProvider).watchFavorites();
}

@riverpod
Set<String> favoriteSlugs(Ref ref) {
  final favorites = ref.watch(favoritesListProvider).asData?.value ?? const [];
  return {for (final item in favorites) item.slug};
}

@Riverpod(keepAlive: true)
class FavoritesController extends _$FavoritesController {
  @override
  void build() {}

  Future<bool> toggleCatalogTool(
    CatalogTool tool, {
    CatalogCategory? category,
  }) {
    return ref
        .read(favoritesRepositoryProvider)
        .toggleFavorite(FavoriteTool.fromCatalogTool(tool, category: category));
  }

  Future<bool> toggleFavorite(FavoriteTool favorite) {
    return ref.read(favoritesRepositoryProvider).toggleFavorite(favorite);
  }

  Future<void> addFavorite(FavoriteTool favorite) {
    return ref.read(favoritesRepositoryProvider).addFavorite(favorite);
  }

  Future<void> removeFavorite(String slug) {
    return ref.read(favoritesRepositoryProvider).removeFavorite(slug);
  }
}
