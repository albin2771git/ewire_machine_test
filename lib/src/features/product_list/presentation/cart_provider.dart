import 'package:flutter/foundation.dart';
import 'package:ewire_machine_test/src/core/services/locator.dart';
import 'package:ewire_machine_test/src/core/services/hive_service.dart';
import 'package:ewire_machine_test/src/features/product_list/models/product_item.dart';

class CartProvider extends ChangeNotifier {
  final HiveService _hiveService;

  CartProvider({HiveService? hiveService})
      : _hiveService = hiveService ?? locator<HiveService>() {
    _loadCart();
  }

  List<Map<String, dynamic>> _cartItems = [];
  List<Map<String, dynamic>> get cartItems => _cartItems;

  void _loadCart() {
    _cartItems = _hiveService.getCartItems();
    notifyListeners();
  }

  int getProductCount(int id) {
    final index = _cartItems.indexWhere((item) => item['id'] == id);
    if (index != -1) {
      return _cartItems[index]['count'] as int? ?? 0;
    }
    return 0;
  }

  Future<void> addToCart(ProductListModel product, int count) async {
    await _hiveService.addToCart(product, count);
    _loadCart();
  }

  Future<void> updateCount(int id, int count) async {
    await _hiveService.updateCartCount(id, count);
    _loadCart();
  }

  Future<void> removeFromCart(int id) async {
    await _hiveService.removeFromCart(id);
    _loadCart();
  }

  double get totalPrice {
    double total = 0.0;
    for (final item in _cartItems) {
      final price = (item['price'] as num?)?.toDouble() ?? 0.0;
      final count = (item['count'] as num?)?.toInt() ?? 0;
      total += price * count;
    }
    return total;
  }

  int get totalCount {
    int total = 0;
    for (final item in _cartItems) {
      total += (item['count'] as num?)?.toInt() ?? 0;
    }
    return total;
  }
}
