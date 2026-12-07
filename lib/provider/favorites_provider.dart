import 'package:albedo/db/shared_prefs.dart';
import 'package:flutter/foundation.dart';

class FavoritesProvider extends ChangeNotifier {
  final SharedPrefs _prefs = SharedPrefs();

  List<String> _favorites = [];
  bool _loaded = false;

  List<String> get favorites => List.unmodifiable(_favorites);

  bool get loaded => _loaded;

  Future<void> load() async {
    _favorites = await _prefs.getFavorites();
    _loaded = true;
    notifyListeners();
  }

  bool isFavorite(String key) {
    return _favorites.contains(key);
  }

  Future<void> addFavorite(String key) async {
    if (isFavorite(key)) return;

    _favorites = [..._favorites, key];
    notifyListeners();

    await _prefs.addFavorite(key);
  }

  Future<void> removeFavorite(String key) async {
    if (!isFavorite(key)) return;

    _favorites = _favorites.where((favorite) => favorite != key).toList();
    notifyListeners();

    await _prefs.removeFavorite(key);
  }

  Future<void> toggleFavorite(String key) {
    return isFavorite(key) ? removeFavorite(key) : addFavorite(key);
  }
}
