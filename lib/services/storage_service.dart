import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';

class StorageService {
  static const String darkModeKey = 'app_theme_dark_mode';
  static const String cartKey = 'cart_items';
  static const String favoritesKey = 'favorite_ids';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  bool loadDarkMode() => _prefs.getBool(darkModeKey) ?? false;

  Future<void> saveDarkMode(bool isDark) async {
    await _prefs.setBool(darkModeKey, isDark);
  }

  Future<void> saveCart(List<CartItem> items) async {
    final jsonString = jsonEncode(items.map((item) => item.toJson()).toList());
    await _prefs.setString(cartKey, jsonString);
  }

  List<CartItem> loadCart() {
    final jsonString = _prefs.getString(cartKey);
    if (jsonString == null || jsonString.isEmpty) return [];

    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CartItem.fromJson)
          .whereType<CartItem>()
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveFavorites(Set<int> ids) async {
    await _prefs.setStringList(favoritesKey, ids.map((id) => id.toString()).toList());
  }

  Set<int> loadFavorites() {
    final saved = _prefs.getStringList(favoritesKey) ?? const [];
    return saved.map(int.tryParse).whereType<int>().toSet();
  }
}
