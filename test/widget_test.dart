// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:ewire_machine_test/ewire_app.dart';
import 'package:ewire_machine_test/src/core/network/dio_service.dart';
import 'package:ewire_machine_test/src/core/services/hive_service.dart';
import 'package:ewire_machine_test/src/features/product_list/models/product_item.dart';
import 'package:ewire_machine_test/src/core/constants/app_strings.dart';

class MockDioService extends DioService {
  MockDioService() : super(Dio());

  @override
  Future<dynamic> get(
    String url, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    final item = {
      'id': 1,
      'title': 'Mock Headphone',
      'price': 299.0,
      'description': 'Test description',
      'category': 'electronics',
      'image': 'https://fakestoreapi.com/img/81fPKd-2AYL._AC_SL1500_.jpg',
      'rating': {
        'rate': 4.5,
        'count': 10,
      },
    };
    if (RegExp(r'/products/\d+$').hasMatch(url)) {
      return item;
    }
    return [item];
  }
}

class MockHiveService extends HiveService {
  final Map<dynamic, dynamic> _cartMap = {};
  final Map<dynamic, dynamic> _favMap = {};
  final Map<dynamic, dynamic> _settingsMap = {};

  @override
  Future<void> init() async {}

  @override
  String getThemeMode() {
    return _settingsMap['theme_mode']?.toString() ?? 'system';
  }

  @override
  Future<void> saveThemeMode(String modeName) async {
    _settingsMap['theme_mode'] = modeName;
  }

  @override
  List<Map<String, dynamic>> getCartItems() {
    return _cartMap.values.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  @override
  Future<void> addToCart(ProductListModel product, int count) async {
    final key = product.id;
    if (key == null) return;
    final existing = _cartMap[key];
    if (existing != null) {
      final existingMap = Map<String, dynamic>.from(existing as Map);
      existingMap['count'] = (existingMap['count'] as int) + count;
      _cartMap[key] = existingMap;
    } else {
      _cartMap[key] = {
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
    }
  }

  @override
  Future<void> updateCartCount(int productId, int count) async {
    if (count <= 0) {
      await removeFromCart(productId);
    } else {
      final existing = _cartMap[productId];
      if (existing != null) {
        final existingMap = Map<String, dynamic>.from(existing as Map);
        existingMap['count'] = count;
        _cartMap[productId] = existingMap;
      }
    }
  }

  @override
  Future<void> removeFromCart(int productId) async {
    _cartMap.remove(productId);
  }

  @override
  List<Map<String, dynamic>> getFavorites() {
    return _favMap.values.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  @override
  Future<void> addToFavorites(ProductListModel product) async {
    final key = product.id;
    if (key == null) return;
    _favMap[key] = {
      'id': product.id,
      'title': product.title,
      'price': product.price,
      'category': product.category,
      'image': product.image,
    };
  }

  @override
  Future<void> removeFromFavorites(int productId) async {
    _favMap.remove(productId);
  }

  @override
  bool isFavorite(int productId) {
    return _favMap.containsKey(productId);
  }
}

void main() {
  setUpAll(() {
    GetIt.instance.registerLazySingleton<DioService>(() => MockDioService());
    GetIt.instance.registerLazySingleton<HiveService>(() => MockHiveService());
  });

  testWidgets('EwireApp rendering smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const EwireApp());

    // Verify that the title is found on the main screen.
    expect(find.text(AppStrings.ewirePortal), findsOneWidget);

    // Find and open the drawer using scaffold state.
    final scaffoldState = tester.firstState<ScaffoldState>(find.byType(Scaffold));
    scaffoldState.openDrawer();
    await tester.pumpAndSettle();

    // Verify the drawer header and the appearance title.
    expect(find.text(AppStrings.welcomeToEwire), findsOneWidget);
    expect(find.text(AppStrings.appAppearance), findsOneWidget);

    // Verify that the theme selection options (segmented button labels) are rendered directly.
    expect(find.text(AppStrings.lightMode), findsOneWidget);
    expect(find.text(AppStrings.darkMode), findsOneWidget);
    expect(find.text(AppStrings.systemDefault), findsOneWidget);

    // Close the drawer to interact with bottom navigation bar.
    Navigator.pop(scaffoldState.context);
    await tester.pumpAndSettle();

    // Verify we are on the Home section first (e.g. check for dashboard and Shopping Cart view)
    expect(find.text(AppStrings.yourDashboard), findsOneWidget);
    expect(find.text('Shopping Cart'), findsOneWidget);

    // Switch to Shop tab.
    await tester.tap(find.text(AppStrings.shop));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.productShop), findsOneWidget);
    expect(find.text(AppStrings.trendingProducts), findsOneWidget);

    // Verify mock product renders.
    expect(find.text('ELECTRONICS'), findsOneWidget);
    expect(find.text('Mock Headphone'), findsOneWidget);

    // Tap on the product to open details page.
    final mockProductFinder = find.text('Mock Headphone');
    await tester.scrollUntilVisible(mockProductFinder, 50.0);
    await tester.pumpAndSettle();
    await tester.tap(mockProductFinder);
    await tester.pumpAndSettle();

    // Verify that we are on the details page.
    expect(find.text('Product Details'), findsOneWidget);
    expect(find.text('Test description'), findsOneWidget);

    // Go back.
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // Verify we are back on the shop page.
    expect(find.text(AppStrings.productShop), findsOneWidget);

    // Switch to Favorites tab.
    await tester.tap(find.text(AppStrings.favorites));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.favorites), findsNWidgets(2));
    expect(find.text(AppStrings.noFavoritesYet), findsOneWidget);

    // Switch to Cart tab.
    await tester.tap(find.text(AppStrings.cart));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.shoppingCart), findsOneWidget);
    expect(find.text(AppStrings.yourCartIsEmpty), findsOneWidget);
  });
}
