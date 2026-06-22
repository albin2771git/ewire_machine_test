import 'package:flutter/foundation.dart';
import 'package:ewire_machine_test/src/core/services/locator.dart';
import 'package:ewire_machine_test/src/core/network/dio_service.dart';
import 'package:ewire_machine_test/src/core/network/network_exceptions.dart';
import 'package:ewire_machine_test/src/core/network/urls.dart';
import 'package:ewire_machine_test/src/features/product_details/models/product_details_model.dart';

enum ProductDetailsState { initial, loading, success, error }

class ProductDetailsProvider extends ChangeNotifier {
  final DioService _dioService;

  ProductDetailsProvider({DioService? dioService})
      : _dioService = dioService ?? locator<DioService>();

  ProductDetailsModel? _product;
  ProductDetailsModel? get product => _product;

  ProductDetailsState _state = ProductDetailsState.initial;
  ProductDetailsState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _state == ProductDetailsState.loading;
  bool get isError => _state == ProductDetailsState.error;
  bool get isSuccess => _state == ProductDetailsState.success;

  Future<void> fetchProductDetails(int id) async {
    _state = ProductDetailsState.loading;
    _errorMessage = null;
    _product = null;
    notifyListeners();

    try {
      final data = await _dioService.get(ApiUrls.productDetails(id));
      if (data is Map) {
        _product = ProductDetailsModel.fromJson(Map<String, dynamic>.from(data));
        _state = ProductDetailsState.success;
      } else if (data is String) {
        _product = productDetailsModelFromJson(data);
        _state = ProductDetailsState.success;
      } else {
        _errorMessage = 'Invalid response structure from server.';
        _state = ProductDetailsState.error;
      }
    } on NetworkException catch (e) {
      _errorMessage = e.message;
      _state = ProductDetailsState.error;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred: $e';
      _state = ProductDetailsState.error;
    } finally {
      notifyListeners();
    }
  }
}
