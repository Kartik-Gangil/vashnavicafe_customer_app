import 'package:flutter/material.dart';
import '../../core/money/money.dart';
import '../../core/theme/app_tokens.dart';
import '../../data/models/cart_item.dart';
import 'food_image.dart';

class CartItemRow extends StatelessWidget {
  const CartItemRow({super.key, required this.item, this.onQuantity, this.onRemove});
  final CartItem item;
  final void Function(int)? onQuantity;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FoodImage(url: item.food.image, width: 64, height: 64, borderRadius: AppRadius.md),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.food.name,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (onRemove != null)
                      InkWell(
                        onTap: onRemove,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.textSecondary),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.size} | ${item.servingStyle}',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                if (item.extras.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.extras.join(', '),
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      Money.rupees(item.lineTotal).format(),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                    ),
                    const Spacer(),
                    if (onQuantity != null)
                      Container(
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              onTap: () {
                                if (item.quantity > 1) {
                                  onQuantity!(item.quantity - 1);
                                } else {
                                  onRemove?.call();
                                }
                              },
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                child: Icon(Icons.remove, size: 14, color: AppColors.textPrimary),
                              ),
                            ),
                            Text('${item.quantity}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                            InkWell(
                              onTap: () => onQuantity!(item.quantity + 1),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                child: Icon(Icons.add, size: 14, color: AppColors.textPrimary),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
