import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/favorites_service.dart';

class FavoritesNotifier extends StateNotifier<AsyncValue<List<String>>> {
  FavoritesNotifier() : super(const AsyncValue.loading()) {
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    try {
      final favorites = await FavoritesService.getFavoriteIds();
      state = AsyncValue.data(favorites);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> toggleFavorite(String cryptoId) async {
    try {
      final isFavorite = await FavoritesService.isFavorite(cryptoId);
      if (isFavorite) {
        await FavoritesService.removeFavorite(cryptoId);
      } else {
        await FavoritesService.addFavorite(cryptoId);
      }
      await _loadFavorites();
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<bool> isFavorite(String cryptoId) async {
    try {
      return await FavoritesService.isFavorite(cryptoId);
    } catch (e) {
      return false;
    }
  }
}

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, AsyncValue<List<String>>>((ref) {
  return FavoritesNotifier();
});
