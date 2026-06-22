import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:ewire_machine_test/src/core/constants/app_colors.dart';
import 'package:ewire_machine_test/src/features/product_list/models/product_item.dart';
import 'package:ewire_machine_test/src/features/product_list/presentation/cart_provider.dart';
import 'package:ewire_machine_test/src/features/product_list/presentation/favorites_provider.dart';
import 'package:ewire_machine_test/src/features/product_details/ui/product_details_screen.dart';

class FeaturedProductCard extends StatelessWidget {
  final ProductListModel product;

  const FeaturedProductCard({super.key, required this.product});

  Color _getCategoryColor(String category) {
    category = category.toLowerCase();
    if (category.contains('electronics')) {
      return AppColors.accentIndigo;
    } else if (category.contains('clothing') || category.contains('men') || category.contains('women')) {
      return AppColors.accentTeal;
    } else if (category.contains('jewelery')) {
      return AppColors.accentPink;
    }
    return AppColors.accentAmber;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final favoritesProvider = context.watch<FavoritesProvider>();
    final cartProvider = context.watch<CartProvider>();
    final productId = product.id ?? 0;
    final isFav = favoritesProvider.isFavorite(productId);
    final cartCount = cartProvider.getProductCount(productId);
    final category = product.category ?? '';
    final accentColor = _getCategoryColor(category);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailsScreen(productId: productId),
          ),
        );
      },
      child: Container(
        width: 180,
        margin: const EdgeInsets.only(right: 16.0),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Stack
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      color: Colors.white,
                      padding: const EdgeInsets.all(8.0),
                      child: product.image != null && product.image!.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: product.image!,
                              fit: BoxFit.contain,
                              fadeInDuration: Duration.zero,
                              fadeOutDuration: Duration.zero,
                              placeholder: (context, url) => Center(
                                child: Icon(
                                  Icons.image_outlined,
                                  size: 24,
                                  color: theme.colorScheme.onSurface.withValues(alpha: 0.15),
                                ),
                              ),
                              errorWidget: (context, url, error) => const Icon(Icons.broken_image_outlined),
                            )
                          : const Icon(Icons.image_not_supported_outlined),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.9),
                        shape: const CircleBorder(),
                        elevation: 1,
                        child: IconButton(
                          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: isFav ? AppColors.accentPink : theme.colorScheme.onSurface.withValues(alpha: 0.4),
                            size: 16,
                          ),
                          onPressed: () => favoritesProvider.toggleFavorite(product),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Info Row
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.toUpperCase(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      product.title ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Rating Row
                    Row(
                      children: [
                        const Icon(Icons.star, color: AppColors.starGold, size: 12),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            '${product.rating?.rate ?? 0.0} (${product.rating?.count ?? 0} reviews)',
                            style: theme.textTheme.bodySmall?.copyWith(fontSize: 9),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            product.price != null ? '\$${product.price!.toStringAsFixed(2)}' : '0.00',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        // Square Blue Add Button
                        GestureDetector(
                          onTap: () => cartProvider.addToCart(product, 1),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(
                              cartCount > 0 ? Icons.check : Icons.add,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
