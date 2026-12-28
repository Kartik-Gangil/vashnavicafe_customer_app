import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/app_snack_bar.dart';
import '../../../shared/widgets/food_image.dart';
import '../../../state/app_state_notifier.dart';

class RateOrderRoute extends ConsumerStatefulWidget {
  const RateOrderRoute({super.key, required this.orderId});
  final String orderId;

  @override
  ConsumerState<RateOrderRoute> createState() => _RateOrderRouteState();
}

class _RateOrderRouteState extends ConsumerState<RateOrderRoute> {
  int _rating = 5;
  final _reviewController = TextEditingController();
  final Map<int, int> _itemRatings = {};

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  String get _ratingLabel {
    switch (_rating) {
      case 5:
        return 'Excellent!';
      case 4:
        return 'Very Good!';
      case 3:
        return 'Good';
      case 2:
        return 'Average';
      default:
        return 'Needs Improvement';
    }
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(appStateProvider).orders;
    final order = orders.where((o) => o.id == widget.orderId).firstOrNull ?? orders.firstOrNull;
    final items = order?.items ?? const [];

    return AppScaffold(
      title: 'Rate Your Order',
      showBack: true,
      stickyFooter: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: AppButton(
          text: 'Submit Review',
          onPressed: () {
            showAppSnackBar(context, message: 'Thank you for your review! +10 Coins earned.');
            context.pop();
          },
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Thank you for ordering!', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                        SizedBox(height: 4),
                        Text('How was your experience?', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Icon(Icons.shopping_bag_rounded, size: 42, color: AppColors.primary),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Center(
              child: Text('Your Rating', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                final active = i < _rating;
                return IconButton(
                  onPressed: () => setState(() => _rating = i + 1),
                  icon: Icon(
                    active ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: active ? AppColors.primary : AppColors.border,
                    size: 38,
                  ),
                );
              }),
            ),
            Center(
              child: Text(
                _ratingLabel,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Your Review (Optional)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            TextField(
              controller: _reviewController,
              maxLength: 200,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Food was delicious and delivered on time. Loved the momos!',
                hintStyle: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (items.isNotEmpty) ...[
              const Text('Rate your items', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              ...List.generate(items.length, (idx) {
                final item = items[idx];
                final itemRating = _itemRatings[idx] ?? 5;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      FoodImage(url: item.food.image, width: 44, height: 44, borderRadius: AppRadius.sm),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.food.name} (${item.size})',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: List.generate(5, (sIdx) {
                                final filled = sIdx < itemRating;
                                return InkWell(
                                  onTap: () => setState(() => _itemRatings[idx] = sIdx + 1),
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 2),
                                    child: Icon(
                                      Icons.star_rounded,
                                      size: 18,
                                      color: filled ? AppColors.primary : AppColors.border,
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}
