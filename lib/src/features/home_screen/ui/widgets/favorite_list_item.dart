import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:ewire_machine_test/src/core/constants/app_colors.dart';
import 'package:ewire_machine_test/src/features/product_list/models/product_item.dart';
import 'package:ewire_machine_test/src/features/product_list/presentation/favorites_provider.dart';
import 'package:ewire_machine_test/src/features/product_list/presentation/cart_provider.dart';
import 'package:ewire_machine_test/src/features/product_details/ui/product_details_screen.dart';

class FavoriteListItem extends StatelessWidget {
  final Map<String, dynamic> item;

  const FavoriteListItem({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final favoritesProvider = context.watch<FavoritesProvider>();
    final cartProvider = context.watch<CartProvider>();

    final id = item['id'] as int? ?? 0;
    final title = item['title']?.toString() ?? '';
    final price = (item['price'] as num?)?.toDouble() ?? 0.0;
    final image = item['image']?.toString() ?? '';
    final category = item['category']?.toString() ?? '';
    final ratingRate = item['rating'] != null ? (item['rating']['rate'] as num?)?.toDouble() ?? 0.0 : 0.0;

    final isAddedToCart = cartProvider.getProductCount(id) > 0;

    final productModel = ProductListModel(
      id: id,
      title: title,
      price: price,
      description: item['description']?.toString() ?? '',
      category: category,
      image: image,
      rating: item['rating'] != null
          ? Rating(
              rate: (item['rating']['rate'] as num?)?.toDouble(),
              count: (item['rating']['count'] as num?)?.toInt(),
            )
          : null,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProductDetailsScreen(productId: id),
                    ),
                  );
                },
                child: Row(
                  children: [
                    // Product Image
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: image.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: image,
                              fit: BoxFit.contain,
                              fadeInDuration: Duration.zero,
                              fadeOutDuration: Duration.zero,
                              placeholder: (context, url) => const Center(
                                child: SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2.0),
                                ),
                              ),
                              errorWidget: (context, url, error) => const Icon(
                                Icons.broken_image_outlined,
                                size: 24,
                              ),
                            )
                          : const Icon(Icons.image_not_supported_outlined),
                    ),
                    const SizedBox(width: 16),
                    // Product Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category.toUpperCase(),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 9,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(
                                '\$${price.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Icon(
                                Icons.stars_rounded,
                                color: AppColors.starGold,
                                size: 14,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                ratingRate.toString(),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.bold,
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
            const SizedBox(width: 12),
            // Actions (heart toggle & quick Add to Cart)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.favorite_rounded,
                    color: AppColors.accentPink,
                    size: 20,
                  ),
                  onPressed: () => favoritesProvider.removeFromFavorites(id),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: isAddedToCart ? null : () => cartProvider.addToCart(productModel, 1),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  child: Text(
                    isAddedToCart ? 'In Cart' : 'Add',
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
