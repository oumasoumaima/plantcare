import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class FavoritesService extends ChangeNotifier {
  static final FavoritesService _instance = FavoritesService._internal();
  factory FavoritesService() => _instance;
  FavoritesService._internal();

  static const String _storageKey = 'favorite_plants';
  List<String> _favoriteIds = [];

  List<String> get favoriteIds => _favoriteIds;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _favoriteIds = prefs.getStringList(_storageKey) ?? [];
    notifyListeners();
  }

  Future<void> toggleFavorite(String plantId) async {
    final prefs = await SharedPreferences.getInstance();
    if (_favoriteIds.contains(plantId)) {
      _favoriteIds.remove(plantId);
    } else {
      _favoriteIds.add(plantId);
    }
    await prefs.setStringList(_storageKey, _favoriteIds);
    notifyListeners();
  }

  bool isFavorite(String plantId) {
    return _favoriteIds.contains(plantId);
  }
}
