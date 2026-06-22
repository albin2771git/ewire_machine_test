import 'package:flutter/foundation.dart';
import 'package:ewire_machine_test/src/core/services/locator.dart';
import 'package:ewire_machine_test/src/core/network/dio_service.dart';
import 'package:ewire_machine_test/src/core/network/network_exceptions.dart';
import 'package:ewire_machine_test/src/core/network/urls.dart';
import 'package:ewire_machine_test/src/features/product_list/models/product_item.dart';

enum ProductState { initial, loading, success, error }

class ProductProvider extends ChangeNotifier {
  final DioService _dioService;

  ProductProvider({DioService? dioService})
      : _dioService = dioService ?? locator<DioService>();

  List<ProductListModel> _products = [];
  List<ProductListModel> get products => _products;

  Map<String, List<ProductListModel>> get groupedProducts {
    final map = <String, List<ProductListModel>>{};
    for (final p in _products) {
      final cat = p.category ?? 'Uncategorized';
      map.putIfAbsent(cat, () => []).add(p);
    }
    return map;
  }

  ProductState _state = ProductState.initial;
  ProductState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _state == ProductState.loading;
  bool get isError => _state == ProductState.error;
  bool get isSuccess => _state == ProductState.success;

  Future<void> fetchProducts() async {
    _state = ProductState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _dioService.get(ApiUrls.products);
      if (data is List) {
        _products = List<ProductListModel>.from(
          data.map((x) => ProductListModel.fromJson(x as Map<String, dynamic>)),
        );
        _state = ProductState.success;
      } else if (data is String) {
        _products = productListModelFromJson(data);
        _state = ProductState.success;
      } else {
        _errorMessage = 'Invalid response structure from server.';
        _state = ProductState.error;
      }
    } on NetworkException catch (e) {
      _errorMessage = e.message;
      _state = ProductState.error;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred: $e';
      _state = ProductState.error;
    } finally {
      notifyListeners();
    }
  }
}
