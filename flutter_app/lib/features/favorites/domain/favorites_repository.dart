import 'package:techhub_app/features/favorites/domain/favorite_tool.dart';

/// Local persistence contract for user favorite tools.
abstract interface class FavoritesRepository {
  Stream<List<FavoriteTool>> watchFavorites();

  Future<List<FavoriteTool>> getFavorites();

  Future<bool> isFavorite(String slug);

  Future<void> addFavorite(FavoriteTool tool);

  Future<void> removeFavorite(String slug);

  /// Atomically adds or removes [tool] and returns the resulting favorite status.
  Future<bool> toggleFavorite(FavoriteTool tool);
}
