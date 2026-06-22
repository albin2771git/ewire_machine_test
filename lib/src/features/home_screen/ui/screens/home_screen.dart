import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ewire_machine_test/src/core/theme/theme_provider.dart';
import 'package:ewire_machine_test/src/core/constants/app_strings.dart';
import 'package:ewire_machine_test/src/features/product_list/presentation/cart_provider.dart';
import 'package:ewire_machine_test/src/features/product_list/presentation/favorites_provider.dart';
import 'package:ewire_machine_test/src/features/product_list/presentation/product_provider.dart';
import 'package:ewire_machine_test/src/features/home_screen/ui/widgets/app_drawer.dart';
import 'package:ewire_machine_test/src/features/home_screen/ui/widgets/home_section.dart';
import 'package:ewire_machine_test/src/features/home_screen/ui/widgets/shop_section.dart';
import 'package:ewire_machine_test/src/features/home_screen/ui/widgets/favorites_section.dart';
import 'package:ewire_machine_test/src/features/home_screen/ui/widgets/cart_section.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final cartProvider = context.watch<CartProvider>();
    final favoritesProvider = context.watch<FavoritesProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cartCount = cartProvider.totalCount;
    final favCount = favoritesProvider.favorites.length;

    final List<Widget> sections = [
      HomeSection(
        theme: theme,
        isDark: isDark,
        onTabSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
      ShopSection(theme: theme, isDark: isDark),
      const FavoritesSection(),
      const CartSection(),
    ];

    final List<String> titles = [
      AppStrings.ewirePortal,
      AppStrings.productShop,
      AppStrings.favorites,
      AppStrings.shoppingCart,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[_currentIndex],
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.onSurface,
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              themeProvider.toggleTheme(!isDark);
            },
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: theme.colorScheme.primary,
            ),
            tooltip: AppStrings.toggleThemeQuick,
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: AppDrawer(
        currentIndex: _currentIndex,
        onTabSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: sections[_currentIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: AppStrings.home,
          ),
          const NavigationDestination(
            icon: Icon(Icons.shopping_bag_outlined),
            selectedIcon: Icon(Icons.shopping_bag),
            label: AppStrings.shop,
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: favCount > 0,
              label: Text('$favCount'),
              child: const Icon(Icons.favorite_outline),
            ),
            selectedIcon: Badge(
              isLabelVisible: favCount > 0,
              label: Text('$favCount'),
              child: const Icon(Icons.favorite),
            ),
            label: AppStrings.favorites,
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart),
            ),
            label: AppStrings.cart,
          ),
        ],
      ),
    );
  }
}
