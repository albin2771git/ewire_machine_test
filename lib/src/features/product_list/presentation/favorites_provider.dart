import 'package:flutter/foundation.dart';
import 'package:ewire_machine_test/src/core/services/locator.dart';
import 'package:ewire_machine_test/src/core/services/hive_service.dart';
import 'package:ewire_machine_test/src/features/product_list/models/product_item.dart';

class FavoritesProvider extends ChangeNotifier {
  final HiveService _hiveService;

  FavoritesProvider({HiveService? hiveService})
      : _hiveService = hiveService ?? locator<HiveService>() {
    _loadFavorites();
  }

  List<Map<String, dynamic>> _favorites = [];
  List<Map<String, dynamic>> get favorites => _favorites;

  void _loadFavorites() {
    _favorites = _hiveService.getFavorites();
    notifyListeners();
  }

  bool isFavorite(int id) {
    return _hiveService.isFavorite(id);
  }

  Future<void> toggleFavorite(ProductListModel product) async {
    final id = product.id;
    if (id == null) return;
    if (isFavorite(id)) {
      await _hiveService.removeFromFavorites(id);
    } else {
      await _hiveService.addToFavorites(product);
    }
    _loadFavorites();
  }

  Future<void> removeFromFavorites(int id) async {
    await _hiveService.removeFromFavorites(id);
    _loadFavorites();
  }
}
