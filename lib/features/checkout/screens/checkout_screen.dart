import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:customer_app/core/config/app_config.dart';
import 'package:customer_app/core/money/money.dart';
import 'package:customer_app/core/responsive/responsive.dart';
import 'package:customer_app/core/routing/route_paths.dart';
import 'package:customer_app/core/strings/app_strings.dart';
import 'package:customer_app/core/theme/app_tokens.dart';
import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/features/cart/pricing.dart';
import 'package:customer_app/shared/widgets/app_button.dart';
import 'package:customer_app/shared/widgets/app_scaffold.dart';
import 'package:customer_app/shared/widgets/food_image.dart';
import 'package:customer_app/state/providers.dart';

class CheckoutRoute extends ConsumerWidget {
  const CheckoutRoute({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appStateProvider);
    final coupon = ref.watch(couponProvider);
    final isLive = ref.watch(appConfigProvider).isLiveApiEnabled;
    final cart = appState.cart;
    final isDelivery = appState.orderType == ApiOrderType.delivery;

    final itemTotalRupees = cart.fold(0, (sum, e) => sum + e.lineTotal);
    final activeCouponDiscount = isLive ? Money.zero : coupon.discount;
    final coinDiscount = !isLive && appState.appliedCoins >= AppConfig.minCoinsRedemption
        ? Money(appState.appliedCoins * 100)
        : Money.zero;
    final bill = computeBill(
      itemTotal: Money.rupees(itemTotalRupees),
      cfg: defaultPricingConfig(),
      couponDiscount: activeCouponDiscount,
      coinDiscount: coinDiscount,
      includeDelivery: isDelivery,
    );
    final quote = appState.quote;
    final totalDiscount = activeCouponDiscount + coinDiscount;
    final activeAddress = appState.selectedAddress;
    final addressText = activeAddress != null
        ? activeAddress.address
        : (appState.restaurant?.city ?? 'Vaishali Nagar, Jaipur');

    final toPayDisplay = quote != null
        ? Money((quote.grandTotal * 100).round()).format()
        : (bill.toPay.paise < 0 ? '₹0' : bill.toPay.format());

    return AppScaffold(
      title: 'Checkout',
      showBack: true,
      stickyFooter: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: AppButton(
          text: isDelivery ? 'Proceed to Address' : 'Proceed to Payment',
          onPressed: () {
            if (isDelivery) {
              context.push(Paths.checkoutAddress);
            } else {
              context.push(Paths.checkoutPayment);
            }
          },
        ),
      ),
      child: ContentFrame(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isDelivery) ...[
                InkWell(
                  onTap: () => context.push(Paths.checkoutAddress),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 20,
                          color: AppColors.textPrimary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                AppStrings.deliverTo,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                addressText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Text(
                          AppStrings.change,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.storefront_outlined,
                        size: 20,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Takeaway from ${appState.restaurant?.name ?? 'Vaishnavi Café'}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
              Row(
                children: [
                  const Text(
                    'Order Summary',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${appState.cartCount} ${appState.cartCount == 1 ? 'Item' : 'Items'}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...cart.map(
                (item) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      FoodImage(
                        url: item.food.image,
                        width: 52,
                        height: 52,
                        borderRadius: AppRadius.sm,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.food.name} (${item.size})',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              Money.rupees(item.lineTotal).format(),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'x${item.quantity}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (appState.orderNote.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Note: ${appState.orderNote.trim()}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              const Text(
                'Bill Details',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    if (quote != null) ...[
                      _billLine(
                        AppStrings.itemTotal,
                        Money((quote.subtotal * 100).round()).format(),
                      ),
                      _billLine(
                        AppStrings.gst,
                        Money((quote.taxTotal * 100).round()).format(),
                      ),
                      if (isDelivery)
                        _billLine(
                          AppStrings.deliveryFee,
                          quote.deliveryFee <= 0
                              ? AppStrings.free
                              : Money((quote.deliveryFee * 100).round())
                                  .format(),
                          valueColor:
                              quote.deliveryFee <= 0 ? AppColors.success : null,
                        ),
                      if (quote.roundOff != 0)
                        _billLine(
                          'Round Off',
                          Money((quote.roundOff * 100).round()).format(),
                        ),
                    ] else ...[
                      _billLine(AppStrings.itemTotal, bill.itemTotal.format()),
                      _billLine(
                        AppStrings.packagingFee,
                        AppConfig.packagingFee.format(),
                      ),
                      if (isDelivery)
                        _billLine(
                          AppStrings.deliveryFee,
                          bill.deliveryWaived
                              ? AppStrings.free
                              : AppConfig.deliveryFee.format(),
                          valueColor:
                              bill.deliveryWaived ? AppColors.success : null,
                        ),
                      _billLine(AppStrings.gst, bill.gst.format()),
                      if (totalDiscount.paise > 0)
                        _billLine(
                          AppStrings.discount,
                          '-${totalDiscount.format()}',
                          valueColor: AppColors.success,
                        ),
                    ],
                    const Divider(height: 20, color: AppColors.border),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          AppStrings.toPay,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          toPayDisplay,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (totalDiscount.paise > 0) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.successTint,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        size: 17,
                        color: AppColors.success,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'You are saving ${totalDiscount.format()} on this order',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _billLine(String label, String value, {Color? valueColor}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: valueColor ?? AppColors.textPrimary,
              ),
            ),
          ],
        ),
      );
}
