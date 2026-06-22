import 'package:flutter/material.dart';
import 'package:ewire_machine_test/src/core/constants/app_colors.dart';

class CategoryBadge extends StatelessWidget {
  final String category;

  const CategoryBadge({
    super.key,
    required this.category,
  });

  IconData _getCategoryIcon(String category) {
    category = category.toLowerCase();
    if (category.contains('electronic')) {
      return Icons.devices_rounded;
    } else if (category.contains('jewel')) {
      return Icons.diamond_rounded;
    } else if (category.contains('men')) {
      return Icons.checkroom_rounded;
    } else if (category.contains('women')) {
      return Icons.woman_rounded;
    }
    return Icons.shopping_bag_outlined;
  }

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
    final label = category.split(' ').map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1);
    }).join(' ');

    final icon = _getCategoryIcon(category);
    final color = _getCategoryColor(category);

    return Padding(
      padding: const EdgeInsets.only(right: 20.0),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 11,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
