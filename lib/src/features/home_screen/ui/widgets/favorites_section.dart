import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ewire_machine_test/src/core/constants/app_strings.dart';
import 'package:ewire_machine_test/src/core/constants/app_colors.dart';
import 'package:ewire_machine_test/src/features/product_list/presentation/favorites_provider.dart';
import 'package:ewire_machine_test/src/features/home_screen/ui/widgets/favorite_list_item.dart';

class FavoritesSection extends StatelessWidget {
  const FavoritesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    final favorites = favoritesProvider.favorites;

    if (favorites.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.accentPink.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  color: AppColors.accentPink,
                  size: 64,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                AppStrings.noFavoritesYet,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.noFavoritesYetDesc,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20.0),
      itemCount: favorites.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final item = favorites[index];
        return FavoriteListItem(item: item);
      },
    );
  }
}
