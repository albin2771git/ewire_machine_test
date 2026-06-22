import 'package:hive_flutter/hive_flutter.dart';
import 'package:ewire_machine_test/src/features/product_list/models/product_item.dart';

class HiveService {
  static const String _cartBoxName = 'cart_box';
  static const String _favoritesBoxName = 'favorites_box';
  static const String _settingsBoxName = 'settings_box';

  /// Initialize Hive and open boxes.
  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_cartBoxName);
    await Hive.openBox(_favoritesBoxName);
    await Hive.openBox(_settingsBoxName);
  }

  Box get _cartBox => Hive.box(_cartBoxName);
  Box get _favoritesBox => Hive.box(_favoritesBoxName);
  Box get _settingsBox => Hive.box(_settingsBoxName);

  // --- Settings operations ---

  /// Get the stored theme mode string representation.
  String getThemeMode() {
    return _settingsBox.get('theme_mode', defaultValue: 'system') as String;
  }

  /// Save the theme mode string representation.
  Future<void> saveThemeMode(String modeName) async {
    await _settingsBox.put('theme_mode', modeName);
  }

  // --- Cart Database Operations ---

  /// Get list of cart items stored as Maps.
  List<Map<String, dynamic>> getCartItems() {
    return _cartBox.values.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  /// Add a product to the cart with count.
  Future<void> addToCart(ProductListModel product, int count) async {
    final key = product.id;
    if (key == null) return;

    final existing = _cartBox.get(key);
    if (existing != null) {
      final existingMap = Map<String, dynamic>.from(existing as Map);
      final currentCount = existingMap['count'] as int? ?? 0;
      existingMap['count'] = currentCount + count;
      await _cartBox.put(key, existingMap);
    } else {
      final cartItem = {
        'id': product.id,
        'title': product.title,
        'price': product.price,
        'description': product.description,
        'category': product.category,
        'image': product.image,
        'rating': product.rating != null ? {
          'rate': product.rating!.rate,
          'count': product.rating!.count,
        } : null,
        'count': count,
      };
      await _cartBox.put(key, cartItem);
    }
  }

  /// Update count of an item in the cart.
  Future<void> updateCartCount(int productId, int count) async {
    final existing = _cartBox.get(productId);
    if (existing != null) {
      if (count <= 0) {
        await removeFromCart(productId);
      } else {
        final existingMap = Map<String, dynamic>.from(existing as Map);
        existingMap['count'] = count;
        await _cartBox.put(productId, existingMap);
      }
    }
  }

  /// Remove product from the cart box.
  Future<void> removeFromCart(int productId) async {
    await _cartBox.delete(productId);
  }

  /// Clear the cart.
  Future<void> clearCart() async {
    await _cartBox.clear();
  }

  // --- Favorites Database Operations ---

  /// Get list of favorited products stored as Maps.
  List<Map<String, dynamic>> getFavorites() {
    return _favoritesBox.values.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  /// Add a product to the favorites box.
  Future<void> addToFavorites(ProductListModel product) async {
    final key = product.id;
    if (key == null) return;
    final item = {
      'id': product.id,
      'title': product.title,
      'price': product.price,
      'description': product.description,
      'category': product.category,
      'image': product.image,
      'rating': product.rating != null ? {
        'rate': product.rating!.rate,
        'count': product.rating!.count,
      } : null,
    };
    await _favoritesBox.put(key, item);
  }

  /// Remove a product from the favorites box.
  Future<void> removeFromFavorites(int productId) async {
    await _favoritesBox.delete(productId);
  }

  /// Check if a product ID is favorited.
  bool isFavorite(int productId) {
    return _favoritesBox.containsKey(productId);
  }
}
