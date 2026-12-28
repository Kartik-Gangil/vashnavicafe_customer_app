import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:customer_app/core/config/app_config.dart';
import 'package:customer_app/core/money/money.dart';
import 'package:customer_app/core/network/customer_api_exception.dart';
import 'package:customer_app/core/routing/route_paths.dart';
import 'package:customer_app/core/strings/app_strings.dart';
import 'package:customer_app/core/theme/app_tokens.dart';
import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/features/cart/pricing.dart';
import 'package:customer_app/shared/widgets/app_button.dart';
import 'package:customer_app/shared/widgets/app_scaffold.dart';
import 'package:customer_app/shared/widgets/app_snack_bar.dart';
import 'package:customer_app/shared/widgets/confirm_dialog.dart';
import 'package:customer_app/state/providers.dart';

class PaymentRoute extends ConsumerStatefulWidget {
  const PaymentRoute({super.key, this.addressId});
  final String? addressId;

  @override
  ConsumerState<PaymentRoute> createState() => _PaymentRouteState();
}

class _PaymentRouteState extends ConsumerState<PaymentRoute> {
  String _selectedId = 'gpay';
  bool _moreExpanded = false;
  bool _placing = false;
  late String _idempotencyKey;

  @override
  void initState() {
    super.initState();
    _idempotencyKey = const Uuid().v4();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appState = ref.read(appStateProvider);
      if (ref.read(appConfigProvider).isLiveApiEnabled &&
          appState.cart.isNotEmpty &&
          appState.quote == null &&
          appState.restaurant != null) {
        ref.read(appStateProvider.notifier).quoteCart();
      }
    });
  }

  static const _upiOptions = [
    (
      id: 'gpay',
      title: 'Google Pay',
      sub: '•••• •••• 4321',
      badge: 'G',
      color: Color(0xFF4285F4),
    ),
    (
      id: 'phonepe',
      title: 'PhonePe',
      sub: '•••• •••• 9876',
      badge: 'Pe',
      color: Color(0xFF5F259F),
    ),
    (
      id: 'paytm',
      title: 'Paytm',
      sub: '•••• •••• 2468',
      badge: 'Pay',
      color: Color(0xFF00BAF2),
    ),
    (
      id: 'bhim',
      title: 'BHIM UPI',
      sub: 'Pay with any UPI app',
      badge: 'UPI',
      color: Color(0xFFEA580C),
    ),
  ];

  static const _cardOptions = [
    (
      id: 'hdfc',
      title: 'HDFC Bank Credit Card',
      sub: '•••• •••• •••• 4567',
      badge: 'VISA',
      color: Color(0xFF1D4ED8),
    ),
    (
      id: 'icici',
      title: 'ICICI Bank Debit Card',
      sub: '•••• •••• •••• 7890',
      badge: 'MC',
      color: Color(0xFFDC2626),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    final coupon = ref.watch(couponProvider);
    final isLive = ref.watch(appConfigProvider).isLiveApiEnabled;
    final cart = appState.cart;
    final totalRupees = cart.fold(0, (sum, e) => sum + e.lineTotal);
    final coinDiscount = !isLive && appState.appliedCoins >= AppConfig.minCoinsRedemption
        ? Money(appState.appliedCoins * 100)
        : Money.zero;
    final couponDiscount = isLive ? Money.zero : coupon.discount;
    final bill = computeBill(
      itemTotal: Money.rupees(totalRupees),
      cfg: defaultPricingConfig(),
      couponDiscount: couponDiscount,
      coinDiscount: coinDiscount,
      includeDelivery: appState.orderType == ApiOrderType.delivery,
    );
    final quote = appState.quote;
    final toPayRupees = quote != null
        ? quote.grandTotal.round()
        : (bill.toPay.paise < 0 ? 0 : (bill.toPay.paise ~/ 100));
    final amountDisplay = quote != null
        ? Money((quote.grandTotal * 100).round()).format()
        : Money.rupees(toPayRupees).format();

    return AppScaffold(
      title: AppStrings.payment,
      showBack: true,
      stickyFooter: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppButton(
              text: _selectedId == 'cod'
                  ? 'Place Order $amountDisplay'
                  : 'Pay $amountDisplay',
              onPressed: () => _placeOrder(toPayRupees),
              loading: _placing,
            ),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_rounded, size: 13, color: AppColors.success),
                SizedBox(width: 5),
                Text(
                  'Secure Payment',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    AppStrings.amountToPay,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    amountDisplay,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'UPI',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: _upiOptions.map((opt) {
                  final isLast = opt.id == _upiOptions.last.id;
                  return Column(
                    children: [
                      _MethodRow(
                        title: opt.title,
                        subtitle: opt.sub,
                        badgeText: opt.badge,
                        badgeColor: opt.color,
                        selected: _selectedId == opt.id,
                        onTap: () => setState(() => _selectedId = opt.id),
                      ),
                      if (!isLast)
                        const Divider(height: 1, color: AppColors.border),
                    ],
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Cards',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  ..._cardOptions.map(
                    (opt) => Column(
                      children: [
                        _MethodRow(
                          title: opt.title,
                          subtitle: opt.sub,
                          badgeText: opt.badge,
                          badgeColor: opt.color,
                          selected: _selectedId == opt.id,
                          onTap: () => setState(() => _selectedId = opt.id),
                        ),
                        const Divider(height: 1, color: AppColors.border),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => showAppSnackBar(
                      context,
                      message: 'Add New Card sheet coming soon',
                    ),
                    child: const Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      child: Row(
                        children: [
                          Icon(
                            Icons.add_rounded,
                            size: 18,
                            color: AppColors.textPrimary,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Add New Card',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.add_rounded,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () => setState(() => _moreExpanded = !_moreExpanded),
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'More Options',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Icon(
                      _moreExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                    ),
                  ],
                ),
              ),
            ),
            if (_moreExpanded) ...[
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border),
                ),
                child: _MethodRow(
                  title: AppStrings.cashOnDelivery,
                  subtitle: 'Pay cash or UPI on delivery',
                  badgeText: 'COD',
                  badgeColor: AppColors.success,
                  selected: _selectedId == 'cod',
                  onTap: () => setState(() => _selectedId = 'cod'),
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Future<void> _placeOrder(int finalTotalRupees) async {
    final appState = ref.read(appStateProvider);
    if (appState.cart.isEmpty) {
      await showDialog<void>(
        context: context,
        builder: (_) => const ConfirmDialog(
          title: 'Empty cart',
          message: 'Add items to your cart before placing an order.',
          onConfirm: null,
        ),
      );
      return;
    }

    final paymentMethod =
        _selectedId == 'cod' ? ApiPaymentMethod.cod : ApiPaymentMethod.online;

    setState(() => _placing = true);
    try {
      final order =
          await ref.read(appStateProvider.notifier).placeCustomerOrder(
                paymentMethod: paymentMethod,
                addressId: widget.addressId ?? appState.selectedAddressId,
                idempotencyKey: _idempotencyKey,
                fallbackFinalTotalRupees: finalTotalRupees,
              );
      ref.read(couponProvider.notifier).clear();
      if (!mounted) return;
      if (order == null) {
        setState(() => _placing = false);
        return;
      }
      _idempotencyKey = const Uuid().v4();
      context.go(Paths.orderConfirmationPath(order.id));
    } on CustomerApiException catch (e) {
      if (!mounted) return;
      setState(() => _placing = false);
      showAppSnackBar(context, message: e.displayMessage);
    } catch (_) {
      if (!mounted) return;
      setState(() => _placing = false);
      showAppSnackBar(context, message: AppStrings.somethingWentWrong);
    }
  }
}

class _MethodRow extends StatelessWidget {
  const _MethodRow({
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.badgeColor,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String badgeText;
  final Color badgeColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 26,
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              alignment: Alignment.center,
              child: Text(
                badgeText,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: badgeColor,
                ),
              ),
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
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.border,
                  width: 1.8,
                ),
              ),
              alignment: Alignment.center,
              child: selected
                  ? Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
