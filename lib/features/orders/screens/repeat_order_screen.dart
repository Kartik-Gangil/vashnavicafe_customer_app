import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:customer_app/core/money/money.dart';
import '../../../core/routing/route_paths.dart';
import '../../../core/theme/app_tokens.dart';
import 'package:customer_app/data/models/cart_item.dart';
import 'package:customer_app/data/models/order.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/app_snack_bar.dart';
import '../../../shared/widgets/food_image.dart';
import '../../../state/app_state_notifier.dart';

class RepeatOrderRoute extends ConsumerStatefulWidget {
  const RepeatOrderRoute({super.key, required this.orderId});
  final String orderId;

  @override
  ConsumerState<RepeatOrderRoute> createState() => _RepeatOrderRouteState();
}

class _RepeatOrderRouteState extends ConsumerState<RepeatOrderRoute> {
  final Map<int, bool> _selected = {};
  final Map<int, int> _quantities = {};
  bool _initialized = false;

  void _initFromOrder(Order order) {
    if (_initialized) return;
    _initialized = true;
    for (int i = 0; i < order.items.length; i++) {
      _selected[i] = true;
      _quantities[i] = order.items[i].quantity;
    }
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(appStateProvider).orders;
    final order = orders.where((o) => o.id == widget.orderId).firstOrNull ?? orders.firstOrNull;
    if (order == null) {
      return const AppScaffold(title: 'Repeat Order', showBack: true, child: Center(child: Text('No order found')));
    }
    _initFromOrder(order);

    int totalRupees = 0;
    for (int i = 0; i < order.items.length; i++) {
      if (_selected[i] == true) {
        totalRupees += order.items[i].food.price * (_quantities[i] ?? 1);
      }
    }

    return AppScaffold(
      title: 'Repeat Order',
      showBack: true,
      stickyFooter: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                Text(Money.rupees(totalRupees).format(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              ],
            ),
            const SizedBox(height: 12),
            AppButton(
              text: 'Add to Cart',
              onPressed: totalRupees == 0
                  ? null
                  : () {
                      final items = <CartItem>[];
                      for (int i = 0; i < order.items.length; i++) {
                        if (_selected[i] == true) {
                          final oi = order.items[i];
                          items.add(CartItem(
                            food: oi.food,
                            quantity: _quantities[i] ?? 1,
                            size: oi.size,
                            spice: oi.spice,
                            extras: oi.extras,
                          ));
                        }
                      }
                      ref.read(appStateProvider.notifier).addCartItems(items);
                      showAppSnackBar(context, message: '${items.length} item(s) added to cart');
                      context.go(Paths.cart);
                    },
            ),
          ],
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Happy to see you again! 👋',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 3),
                  const Text('Add items from your last order', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  Text('Order ID: ${order.id}  •  ${order.date}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ...List.generate(order.items.length, (i) {
              final oi = order.items[i];
              final checked = _selected[i] ?? true;
              final qty = _quantities[i] ?? 1;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => setState(() => _selected[i] = !checked),
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: checked ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: checked ? AppColors.primary : AppColors.border, width: 1.5),
                        ),
                        child: checked ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    FoodImage(url: oi.food.image, width: 52, height: 52, borderRadius: AppRadius.sm),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${oi.food.name} (${oi.size})',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            Money.rupees(oi.food.price).format(),
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      height: 30,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () {
                              if (qty > 1) setState(() => _quantities[i] = qty - 1);
                            },
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Icon(Icons.remove, size: 14),
                            ),
                          ),
                          Text('$qty', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                          InkWell(
                            onTap: () => setState(() => _quantities[i] = (qty + 1).clamp(1, 10)),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Icon(Icons.add, size: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 4),
            InkWell(
              onTap: () => context.go(Paths.home),
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Add more items', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                          SizedBox(height: 2),
                          Text('View Menu', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
