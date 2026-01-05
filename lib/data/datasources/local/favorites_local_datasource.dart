import 'package:hive/hive.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../core/utils/error_handler.dart';
import '../../models/crypto_currency_model.dart';

class FavoritesLocalDataSource {
  late Box<String> _favoritesBox;

  Future<void> init() async {
    _favoritesBox = await Hive.openBox<String>(AppConstants.favoritesBoxName);
  }

  Future<List<String>> getFavoriteIds() async {
    try {
      return _favoritesBox.values.toList();
    } catch (e) {
      throw CacheFailure(ErrorHandler.handleException(e).message);
    }
  }

  Future<void> addFavorite(String cryptoId) async {
    try {
      await _favoritesBox.put(cryptoId, cryptoId);
    } catch (e) {
      throw CacheFailure(ErrorHandler.handleException(e).message);
    }
  }

  Future<void> removeFavorite(String cryptoId) async {
    try {
      await _favoritesBox.delete(cryptoId);
    } catch (e) {
      throw CacheFailure(ErrorHandler.handleException(e).message);
    }
  }

  Future<bool> isFavorite(String cryptoId) async {
    try {
      return _favoritesBox.containsKey(cryptoId);
    } catch (e) {
      throw CacheFailure(ErrorHandler.handleException(e).message);
    }
  }

  Stream<List<String>> watchFavorites() {
    return _favoritesBox.watch().map((_) => _favoritesBox.values.toList());
  }
}
