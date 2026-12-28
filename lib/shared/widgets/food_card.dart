import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import 'package:customer_app/data/models/menu_item.dart';
import 'food_image.dart';

/// Horizontal food list card matching the Part 2 discovery mockups
/// (Home Popular Near You, Search Results, Category Listing, Favorites).
class FoodListCard extends StatelessWidget {
  const FoodListCard({
    super.key,
    required this.item,
    this.onTap,
    this.onAdd,
    this.favorite = false,
    this.onFavorite,
    this.oldPrice,
    this.showReviewsCount = true,
  });

  final MenuItem item;
  final VoidCallback? onTap;
  final VoidCallback? onAdd;
  final bool favorite;
  final VoidCallback? onFavorite;
  final int? oldPrice;
  final bool showReviewsCount;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            FoodImage(url: item.image, width: 76, height: 76, borderRadius: AppRadius.md),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.description,
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: AppColors.warning, size: 15),
                      const SizedBox(width: 3),
                      Text(
                        '${item.rating}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                      if (showReviewsCount) ...[
                        const SizedBox(width: 4),
                        Text(
                          '(${item.reviews})',
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        item.priceMoney.format(),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (oldPrice != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          '₹$oldPrice',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (onFavorite != null)
              IconButton(
                onPressed: onFavorite,
                icon: Icon(
                  favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: favorite ? AppColors.danger : AppColors.textSecondary,
                  size: 22,
                ),
              )
            else if (onAdd != null)
              InkWell(
                onTap: onAdd,
                borderRadius: BorderRadius.circular(AppRadius.full),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class FoodCard extends StatelessWidget {
  const FoodCard({super.key, required this.item, this.onTap, this.onAdd, this.favorite = false, this.onFavorite});
  final MenuItem item;
  final VoidCallback? onTap;
  final VoidCallback? onAdd;
  final bool favorite;
  final VoidCallback? onFavorite;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.background,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                FoodImage(url: item.image, height: 92, width: double.infinity, borderRadius: AppRadius.sm),
                if (onAdd != null)
                  Positioned(
                    right: 6,
                    bottom: 6,
                    child: InkWell(
                      onTap: onAdd,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                        child: const Icon(Icons.add, color: Colors.white, size: 16),
                      ),
                    ),
                  ),
                if (onFavorite != null)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: InkWell(
                      onTap: onFavorite,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.92), shape: BoxShape.circle),
                        child: Icon(favorite ? Icons.favorite : Icons.favorite_border, color: AppColors.danger, size: 16),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(item.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text('★ ${item.rating} (${item.reviews})', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Text(item.priceMoney.format(), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }
}
