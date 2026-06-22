import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ewire_machine_test/src/core/constants/app_strings.dart';
import 'package:ewire_machine_test/src/core/constants/app_colors.dart';
import 'package:ewire_machine_test/src/features/product_list/presentation/product_provider.dart';
import 'package:ewire_machine_test/src/features/product_list/presentation/cart_provider.dart';
import 'package:ewire_machine_test/src/features/product_list/presentation/favorites_provider.dart';
import 'package:ewire_machine_test/src/features/home_screen/ui/widgets/featured_product_card.dart';
import 'package:ewire_machine_test/src/features/home_screen/ui/widgets/category_badge.dart';

class HomeSection extends StatelessWidget {
  final ThemeData theme;
  final bool isDark;
  final ValueChanged<int>? onTabSelected;

  const HomeSection({
    super.key,
    required this.theme,
    required this.isDark,
    this.onTabSelected,
  });



  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final cartProvider = context.watch<CartProvider>();
    final favoritesProvider = context.watch<FavoritesProvider>();

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Banner
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [
                          theme.colorScheme.primaryContainer,
                          theme.colorScheme.surface,
                        ]
                      : [
                          theme.colorScheme.primary,
                          theme.colorScheme.secondary,
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: theme.colorScheme.primary.withValues(alpha: isDark ? 0.1 : 0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: isDark ? 0.05 : 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          AppStrings.exclusiveOffers,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.stars_rounded,
                        color: Colors.white70,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    AppStrings.exploreFuture,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    AppStrings.exploreFutureDesc,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Dynamic Content based on API Loading/State
            if (productProvider.isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 40.0),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (productProvider.isError)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40.0),
                  child: Text(
                    productProvider.errorMessage ?? 'An error occurred.',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              )
            else ...[
              // --- Categories ---
              _buildSectionHeader(
                title: 'Categories',
                onViewAllPressed: () {},
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: productProvider.products
                      .map((p) => p.category ?? '')
                      .where((c) => c.isNotEmpty)
                      .toSet()
                      .map((category) => CategoryBadge(category: category))
                      .toList(),
                ),
              ),
              const SizedBox(height: 24),

              // --- Grouped Category Sections ---
              for (final entry in productProvider.groupedProducts.entries) ...[
                _buildSectionHeader(
                  title: entry.key.split(' ').map((word) {
                    if (word.isEmpty) return '';
                    return word[0].toUpperCase() + word.substring(1);
                  }).join(' '),
                  onViewAllPressed: () {},
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 250,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: entry.value.length,
                    itemBuilder: (context, index) {
                      final product = entry.value[index];
                      return FeaturedProductCard(product: product);
                    },
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ],

            // Quick Stats Dashboard
            Text(
              AppStrings.yourDashboard,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: AppStrings.cartItems,
                    value: cartProvider.totalCount.toString(),
                    icon: Icons.shopping_cart_outlined,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    title: AppStrings.favorites,
                    value: favoritesProvider.favorites.length.toString(),
                    icon: Icons.favorite_outline,
                    color: AppColors.accentPink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: InkWell(
                onTap: () {
                  if (onTabSelected != null) {
                    onTabSelected!(3); // Index 3 is the Cart tab
                  }
                },
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.shopping_bag_rounded,
                          color: theme.colorScheme.primary,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Shopping Cart',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              cartProvider.totalCount > 0
                                  ? '${cartProvider.totalCount} items - Total: \$${cartProvider.totalPrice.toStringAsFixed(2)}'
                                  : 'Your cart is empty',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required VoidCallback onViewAllPressed,
    bool showArrows = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: -0.2,
          ),
        ),
        Row(
          children: [
            TextButton(
              onPressed: onViewAllPressed,
              child: const Text('View All', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            ),
            if (showArrows) ...[
              const SizedBox(width: 8),
              _buildCircleButton(Icons.chevron_left_rounded),
              const SizedBox(width: 8),
              _buildCircleButton(Icons.chevron_right_rounded),
            ]
          ],
        ),
      ],
    );
  }

  Widget _buildCircleButton(IconData icon) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.2)),
      ),
      child: Icon(icon, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
    );
  }




  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

}
