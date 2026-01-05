import 'package:hive_flutter/hive_flutter.dart';
import '../constants/app_constants.dart';

class FavoritesService {
  static Box<String>? _favoritesBox;

  static Future<void> initialize() async {
    _favoritesBox = await Hive.openBox<String>(AppConstants.favoritesBoxName);
  }

  static Box<String> get box {
    if (_favoritesBox == null) {
      throw StateError('FavoritesService not initialized. Call initialize() first.');
    }
    return _favoritesBox!;
  }

  static Future<List<String>> getFavoriteIds() async {
    return box.values.toList();
  }

  static Future<void> addFavorite(String cryptoId) async {
    await box.put(cryptoId, cryptoId);
  }

  static Future<void> removeFavorite(String cryptoId) async {
    await box.delete(cryptoId);
  }

  static Future<bool> isFavorite(String cryptoId) async {
    return box.containsKey(cryptoId);
  }

  static Stream<List<String>> watchFavorites() {
    return box.watch().map((_) => box.values.toList());
  }
}
