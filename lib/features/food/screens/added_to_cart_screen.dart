import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/routing/route_paths.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_snack_bar.dart';
import '../../../shared/widgets/food_image.dart';
import '../../../state/providers.dart';
import 'package:customer_app/data/models/cart_item.dart';
import 'package:customer_app/data/models/menu_item.dart';

class AddedToCartRoute extends ConsumerStatefulWidget {
  const AddedToCartRoute({
    super.key,
    required this.itemName,
    required this.itemSize,
    required this.price,
  });

  final String itemName;
  final String itemSize;
  final int price;

  @override
  ConsumerState<AddedToCartRoute> createState() => _AddedToCartRouteState();
}

class _AddedToCartRouteState extends ConsumerState<AddedToCartRoute> {
  List<MenuItem> _suggestions = [];

  @override
  void initState() {
    super.initState();
    _loadSuggestions();
  }

  Future<void> _loadSuggestions() async {
    final catalog = await ref.read(catalogRepositoryProvider).getCatalog();
    if (!mounted) return;
    setState(() {
      _suggestions = catalog.menuItems
          .where((m) => m.name != widget.itemName)
          .take(3)
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      showBack: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
              decoration: BoxDecoration(
                color: AppColors.successTint,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Column(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.success, width: 2),
                    ),
                    child: const Icon(Icons.check_rounded, color: AppColors.success, size: 28),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Added to Cart!',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${widget.itemName} (${widget.itemSize})',
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '₹${widget.price}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'You might also like',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),
            if (_suggestions.isNotEmpty)
              Row(
                children: _suggestions.map((item) {
                  return Expanded(
                    child: Container(
                      margin: EdgeInsets.only(right: item == _suggestions.last ? 0 : 10),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FoodImage(
                            url: item.image,
                            height: 76,
                            width: double.infinity,
                            borderRadius: AppRadius.sm,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.name,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(
                                item.priceMoney.format(),
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                              ),
                              const Spacer(),
                              InkWell(
                                onTap: () {
                                  ref.read(appStateProvider.notifier).addCartItems([
                                    CartItem(food: item, quantity: 1, size: '8 Pcs', spice: 'Mild', extras: const []),
                                  ]);
                                  showAppSnackBar(context, message: '${item.name} added');
                                },
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                                  child: const Icon(Icons.add, color: Colors.white, size: 15),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            const SizedBox(height: 36),
            AppButton(
              text: 'Go to Cart',
              onPressed: () => context.go(Paths.cart),
            ),
            const SizedBox(height: 12),
            AppButton(
              text: 'Continue Shopping',
              variant: AppButtonVariant.outline,
              onPressed: () => context.go(Paths.home),
            ),
          ],
        ),
      ),
    );
  }
}
