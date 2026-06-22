import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:ewire_machine_test/src/core/constants/app_colors.dart';
import 'package:ewire_machine_test/src/features/product_list/models/product_item.dart' as list_model;
import 'package:ewire_machine_test/src/features/product_list/presentation/cart_provider.dart';
import 'package:ewire_machine_test/src/features/product_list/presentation/favorites_provider.dart';
import 'package:ewire_machine_test/src/features/product_details/presentation/product_details_provider.dart';

class ProductDetailsScreen extends StatelessWidget {
  final int productId;

  const ProductDetailsScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ProductDetailsProvider>(
      create: (_) => ProductDetailsProvider()..fetchProductDetails(productId),
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Product Details',
            style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
          ),
          actions: [
            Consumer2<ProductDetailsProvider, FavoritesProvider>(
              builder: (context, detailsProv, favProv, child) {
                final product = detailsProv.product;
                if (product == null) return const SizedBox.shrink();
                final isFav = favProv.isFavorite(product.id ?? 0);
                return IconButton(
                  icon: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? AppColors.accentPink : null,
                  ),
                  onPressed: () {
                    final listProduct = list_model.ProductListModel(
                      id: product.id,
                      title: product.title,
                      price: product.price,
                      description: product.description,
                      category: product.category,
                      image: product.image,
                      rating: product.rating != null
                          ? list_model.Rating(
                              rate: product.rating!.rate,
                              count: product.rating!.count,
                            )
                          : null,
                    );
                    favProv.toggleFavorite(listProduct);
                  },
                );
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: const _ProductDetailsView(),
      ),
    );
  }
}

class _ProductDetailsView extends StatelessWidget {
  const _ProductDetailsView();

  Color _getCategoryColor(String category) {
    category = category.toLowerCase();
    if (category.contains('electronics')) {
      return AppColors.accentIndigo;
    } else if (category.contains('clothing')) {
      return AppColors.accentTeal;
    } else if (category.contains('jewelery')) {
      return AppColors.accentPink;
    }
    return AppColors.accentAmber;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detailsProv = context.watch<ProductDetailsProvider>();

    if (detailsProv.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (detailsProv.isError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.error_outline_rounded,
                  color: theme.colorScheme.error,
                  size: 48,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Failed to Load Details',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                detailsProv.errorMessage ?? 'An error occurred.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  final screen = context.findAncestorWidgetOfExactType<ProductDetailsScreen>();
                  if (screen != null) {
                    detailsProv.fetchProductDetails(screen.productId);
                  }
                },
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    final product = detailsProv.product;
    if (product == null) {
      return const Center(
        child: Text('No details found for this product.'),
      );
    }

    final category = product.category ?? '';
    final accentColor = _getCategoryColor(category);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Image Box
                Container(
                  width: double.infinity,
                  height: 300,
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  child: product.image != null && product.image!.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: product.image!,
                          fit: BoxFit.contain,
                          fadeInDuration: Duration.zero,
                          fadeOutDuration: Duration.zero,
                          placeholder: (context, url) => Center(
                            child: Icon(
                              Icons.image_outlined,
                              size: 48,
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.15),
                            ),
                          ),
                          errorWidget: (context, url, error) => const Icon(
                            Icons.broken_image_outlined,
                            size: 48,
                          ),
                        )
                      : const Icon(
                          Icons.image_not_supported_outlined,
                          size: 48,
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category tag & ratings row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              category.toUpperCase(),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: accentColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.star_rounded, color: AppColors.starGold, size: 18),
                              const SizedBox(width: 4),
                              Text(
                                '${product.rating?.rate ?? 0.0}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '(${product.rating?.count ?? 0} reviews)',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Title
                      Text(
                        product.title ?? '',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Price
                      Text(
                        '\$${product.price?.toStringAsFixed(2) ?? '0.00'}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 12),
                      // Description
                      Text(
                        'Description',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.description ?? '',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Sticky Bottom Bar for Cart
        Consumer<CartProvider>(
          builder: (context, cartProvider, child) {
            final productId = product.id ?? 0;
            final cartCount = cartProvider.getProductCount(productId);

            final listProduct = list_model.ProductListModel(
              id: product.id,
              title: product.title,
              price: product.price,
              description: product.description,
              category: product.category,
              image: product.image,
              rating: product.rating != null
                  ? list_model.Rating(
                      rate: product.rating!.rate,
                      count: product.rating!.count,
                    )
                  : null,
            );

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    if (cartCount > 0) ...[
                      // Quantity adjuster
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.3)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: () => cartProvider.updateCount(productId, cartCount - 1),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Text(
                                '$cartCount',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () => cartProvider.updateCount(productId, cartCount + 1),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Added indicator / checkout trigger button
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            // Navigate back or perform other logic
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Item Added - View Cart',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ] else ...[
                      // Add to Cart full-width button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => cartProvider.addToCart(listProduct, 1),
                          icon: const Icon(Icons.shopping_cart_checkout_rounded, color: Colors.white),
                          label: const Text(
                            'Add to Cart',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
