import 'dart:async';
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
import 'package:customer_app/shared/widgets/app_snack_bar.dart';
import 'package:customer_app/shared/widgets/cart_item_row.dart';
import 'package:customer_app/shared/widgets/empty_state.dart';
import 'package:customer_app/state/app_state.dart';
import 'package:customer_app/state/providers.dart';

class CartRoute extends ConsumerStatefulWidget {
  const CartRoute({super.key});

  @override
  ConsumerState<CartRoute> createState() => _CartRouteState();
}

class _CartRouteState extends ConsumerState<CartRoute> {
  late final TextEditingController _noteController;
  String _lastQuoteSignature = '';

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(
      text: ref.read(appStateProvider).orderNote,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeFetchQuote());
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String _signature(AppState appState) {
    final itemsSig = appState.cart
        .map((c) => '${c.food.id}:${c.variantId}:${c.modifierIds.join(",")}:${c.quantity}')
        .join('|');
    return '${appState.restaurant?.id ?? ''}:${appState.orderType.apiValue}:$itemsSig';
  }

  void _maybeFetchQuote() {
    if (!mounted) return;
    final config = ref.read(appConfigProvider);
    final appState = ref.read(appStateProvider);
    if (!config.isLiveApiEnabled ||
        appState.cart.isEmpty ||
        appState.restaurant == null) {
      return;
    }
    final sig = _signature(appState);
    if (sig == _lastQuoteSignature) return;
    _lastQuoteSignature = sig;
    unawaited(ref.read(appStateProvider.notifier).quoteCart());
  }

  Bill _bill(AppState appState, Money couponDiscount, {required bool isLive}) {
    final totalRupees = appState.cart.fold(0, (sum, e) => sum + e.lineTotal);
    final coinDiscount = !isLive && appState.appliedCoins >= AppConfig.minCoinsRedemption
        ? Money(appState.appliedCoins * 100)
        : Money.zero;
    return computeBill(
      itemTotal: Money.rupees(totalRupees),
      cfg: defaultPricingConfig(),
      couponDiscount: isLive ? Money.zero : couponDiscount,
      coinDiscount: coinDiscount,
      includeDelivery: appState.orderType == ApiOrderType.delivery,
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    final coupon = ref.watch(couponProvider);
    final config = ref.watch(appConfigProvider);
    final cart = appState.cart;

    if (config.isLiveApiEnabled &&
        cart.isNotEmpty &&
        appState.restaurant != null &&
        _signature(appState) != _lastQuoteSignature &&
        !appState.isQuoting) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeFetchQuote());
    }

    if (cart.isEmpty) {
      return AppScaffold(
        child: ContentFrame(
          child: EmptyState(
            illustration: Container(
              width: 132,
              height: 132,
              decoration: const BoxDecoration(
                color: AppColors.primaryTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_cart_outlined,
                size: 64,
                color: AppColors.primary,
              ),
            ),
            title: AppStrings.yourCartIsEmpty,
            message: AppStrings.looksLikeYouHaventAddedAnything,
            actionLabel: AppStrings.exploreMenu,
            action: () => context.go(Paths.home),
            secondaryActionLabel: AppStrings.goToHome,
            secondaryAction: () => context.go(Paths.home),
          ),
        ),
      );
    }

    final isLive = config.isLiveApiEnabled;
    final quote = appState.quote;
    final bill = _bill(appState, coupon.discount, isLive: isLive);
    final activeCouponDiscount = isLive ? Money.zero : coupon.discount;
    final coinDiscount = !isLive && appState.appliedCoins >= AppConfig.minCoinsRedemption
        ? Money(appState.appliedCoins * 100)
        : Money.zero;
    final totalSaved = activeCouponDiscount +
        coinDiscount +
        (quote == null && bill.deliveryWaived
            ? AppConfig.deliveryFee
            : Money.zero);

    final activeAddress = appState.selectedAddress;
    final addressDisplay = activeAddress != null
        ? activeAddress.address
        : (appState.restaurant?.city ?? 'Vaishali Nagar, Jaipur');

    final restaurant = appState.restaurant;
    final allowDelivery = restaurant?.serviceDelivery ?? true;
    final allowTakeaway = restaurant?.serviceTakeaway ?? true;

    final toPayDisplay = quote != null
        ? Money((quote.grandTotal * 100).round()).format()
        : (bill.toPay.paise < 0 ? '₹0' : bill.toPay.format());

    final canProceed = !appState.isQuoting && appState.quoteError == null;

    return AppScaffold(
      title: AppStrings.myCart,
      rightLabel: 'Edit',
      onRightTap: () =>
          showAppSnackBar(context, message: 'Tap trash icon to remove an item'),
      stickyFooter: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: AppButton(
          text: AppStrings.proceedToCheckout,
          loading: appState.isQuoting,
          onPressed: canProceed ? () => context.push('/checkout') : null,
        ),
      ),
      child: ContentFrame(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (allowDelivery && allowTakeaway) ...[
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _OrderTypeTab(
                          label: 'Delivery',
                          icon: Icons.delivery_dining_rounded,
                          selected: appState.orderType == ApiOrderType.delivery,
                          onTap: () => ref
                              .read(appStateProvider.notifier)
                              .setOrderType(ApiOrderType.delivery),
                        ),
                      ),
                      Expanded(
                        child: _OrderTypeTab(
                          label: 'Takeaway',
                          icon: Icons.shopping_bag_outlined,
                          selected: appState.orderType == ApiOrderType.takeaway,
                          onTap: () => ref
                              .read(appStateProvider.notifier)
                              .setOrderType(ApiOrderType.takeaway),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (appState.orderType == ApiOrderType.delivery) ...[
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
                              Text(
                                activeAddress != null
                                    ? '${AppStrings.deliverTo} · ${activeAddress.label}'
                                    : AppStrings.deliverTo,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                addressDisplay,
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
                const SizedBox(height: 14),
              ],
              ...cart.map(
                (item) => CartItemRow(
                  item: item,
                  onQuantity: (qty) => ref
                      .read(appStateProvider.notifier)
                      .updateQuantity(item.food.id, qty),
                  onRemove: () {
                    ref
                        .read(appStateProvider.notifier)
                        .removeFromCart(item.food.id);
                    showAppSnackBar(
                      context,
                      message: '${item.food.name} removed from cart',
                    );
                  },
                ),
              ),
              const SizedBox(height: 4),
              _PromoActionRow(
                icon: Icons.local_offer_outlined,
                title: coupon.coupon != null
                    ? '${coupon.coupon!.code} applied'
                    : AppStrings.applyCoupon,
                subtitle: coupon.coupon != null
                    ? 'Saving ${coupon.discount.format()}'
                    : 'View available offers & promo codes',
                onTap: () => context.push(Paths.checkoutCoupon),
              ),
              const SizedBox(height: 10),
              _PromoActionRow(
                icon: Icons.monetization_on_outlined,
                title: appState.appliedCoins > 0
                    ? '${appState.appliedCoins} Reward Coins applied'
                    : 'Use Reward Coins (${appState.rewardCoins} available)',
                subtitle: appState.appliedCoins > 0
                    ? 'Saving ${Money.rupees(appState.appliedCoins).format()}'
                    : 'Redeem coins for instant discount',
                onTap: () => context.push('/checkout/coins'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _noteController,
                maxLength: 200,
                maxLines: 2,
                onChanged: (val) =>
                    ref.read(appStateProvider.notifier).setOrderNote(val),
                decoration: InputDecoration(
                  labelText: AppStrings.specialInstructions,
                  hintText: 'Add cooking or delivery instructions...',
                  hintStyle: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
              if (appState.quoteError != null) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.dangerTint,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 18,
                        color: AppColors.danger,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          appState.quoteError!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.danger,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          _lastQuoteSignature = '';
                          _maybeFetchQuote();
                        },
                        child: const Text(AppStrings.retry),
                      ),
                    ],
                  ),
                ),
              ],
              if (totalSaved.paise > 0) ...[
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
                        'You saved ${totalSaved.format()} on this order',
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
              const SizedBox(height: 16),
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
                      _billRow(
                        AppStrings.itemTotal,
                        Money((quote.subtotal * 100).round()).format(),
                      ),
                      _billRow(
                        AppStrings.gst,
                        Money((quote.taxTotal * 100).round()).format(),
                      ),
                      if (appState.orderType == ApiOrderType.delivery)
                        _billRow(
                          AppStrings.deliveryFee,
                          quote.deliveryFee <= 0
                              ? AppStrings.free
                              : Money((quote.deliveryFee * 100).round())
                                  .format(),
                          valueColor:
                              quote.deliveryFee <= 0 ? AppColors.success : null,
                        ),
                      if (quote.roundOff != 0)
                        _billRow(
                          'Round Off',
                          Money((quote.roundOff * 100).round()).format(),
                        ),
                    ] else ...[
                      _billRow(AppStrings.itemTotal, bill.itemTotal.format()),
                      _billRow(
                        AppStrings.packagingFee,
                        AppConfig.packagingFee.format(),
                      ),
                      if (appState.orderType == ApiOrderType.delivery)
                        _billRow(
                          AppStrings.deliveryFee,
                          bill.deliveryWaived
                              ? AppStrings.free
                              : AppConfig.deliveryFee.format(),
                          valueColor:
                              bill.deliveryWaived ? AppColors.success : null,
                        ),
                      _billRow(AppStrings.gst, bill.gst.format()),
                      if (activeCouponDiscount.paise > 0)
                        _billRow(
                          'Coupon Discount',
                          '-${activeCouponDiscount.format()}',
                          valueColor: AppColors.success,
                        ),
                      if (coinDiscount.paise > 0)
                        _billRow(
                          AppStrings.coinDiscount,
                          '-${coinDiscount.format()}',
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
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _billRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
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
}

class _OrderTypeTab extends StatelessWidget {
  const _OrderTypeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        height: 38,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromoActionRow extends StatelessWidget {
  const _PromoActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, size: 19, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
