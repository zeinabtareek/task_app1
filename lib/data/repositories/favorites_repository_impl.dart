import '../datasources/local/favorites_local_datasource.dart';

class FavoritesRepositoryImpl {
  final FavoritesLocalDataSource _localDataSource;

  FavoritesRepositoryImpl(this._localDataSource);

  Future<List<String>> getFavoriteIds() async {
    return await _localDataSource.getFavoriteIds();
  }

  Future<void> addFavorite(String cryptoId) async {
    await _localDataSource.addFavorite(cryptoId);
  }

  Future<void> removeFavorite(String cryptoId) async {
    await _localDataSource.removeFavorite(cryptoId);
  }

  Future<bool> isFavorite(String cryptoId) async {
    return await _localDataSource.isFavorite(cryptoId);
  }

  Stream<List<String>> watchFavorites() {
    return _localDataSource.watchFavorites();
  }
}
