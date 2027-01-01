import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:customer_app/core/config/app_config.dart';
import 'package:customer_app/core/money/money.dart';
import 'package:customer_app/core/network/customer_api_exception.dart';
import 'package:customer_app/core/routing/route_paths.dart';
import 'package:customer_app/core/services/razorpay_payment_service.dart';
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
  String _selectedId = 'upi';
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

  OnlinePaymentChannel? get _selectedOnlineChannel {
    switch (_selectedId) {
      case 'upi':
        return OnlinePaymentChannel.upi;
      case 'card':
        return OnlinePaymentChannel.card;
      case 'netbanking':
        return OnlinePaymentChannel.netbanking;
      default:
        return null;
    }
  }

  static const _onlineMethods = [
    (
      id: 'upi',
      section: 'UPI',
      title: 'Pay via UPI',
      sub: 'Google Pay, PhonePe, Paytm, BHIM & all UPI apps',
      badge: 'UPI',
      color: Color(0xFFEA580C),
    ),
    (
      id: 'card',
      section: 'Cards',
      title: 'Credit / Debit Card',
      sub: 'Visa, Mastercard, RuPay & Maestro',
      badge: 'CARD',
      color: Color(0xFF1D4ED8),
    ),
    (
      id: 'netbanking',
      section: 'Netbanking',
      title: 'Internet Banking',
      sub: 'HDFC, ICICI, SBI, Axis & 50+ Indian banks',
      badge: 'BANK',
      color: Color(0xFF0F766E),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    final coupon = ref.watch(couponProvider);
    final config = ref.watch(appConfigProvider);
    final isLive = config.isLiveApiEnabled;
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
    final toPayPaise = quote != null
        ? (quote.grandTotal * 100).round()
        : (bill.toPay.paise < 0 ? 0 : bill.toPay.paise);
    final toPayRupees = (toPayPaise / 100).round();
    final amountDisplay = Money(toPayPaise).format();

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
              onPressed: () => _placeOrder(toPayRupees, toPayPaise),
              loading: _placing,
            ),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_rounded, size: 13, color: AppColors.success),
                SizedBox(width: 5),
                Text(
                  'Secured by Razorpay',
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
            if (!config.isRazorpayConfigured) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primaryTint,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, size: 18, color: AppColors.primary),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Online payment key is not configured yet. Pass RAZORPAY_KEY_ID at build time or choose Cash on Delivery.',
                        style: TextStyle(fontSize: 12, color: AppColors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            ..._onlineMethods.map(
              (opt) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      opt.section,
                      style: const TextStyle(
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
                        border: Border.all(
                          color: _selectedId == opt.id
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                      ),
                      child: _MethodRow(
                        title: opt.title,
                        subtitle: opt.sub,
                        badgeText: opt.badge,
                        badgeColor: opt.color,
                        selected: _selectedId == opt.id,
                        onTap: () => setState(() => _selectedId = opt.id),
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
                  border: Border.all(
                    color: _selectedId == 'cod'
                        ? AppColors.primary
                        : AppColors.border,
                  ),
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

  Future<void> _placeOrder(int finalTotalRupees, int amountPaise) async {
    final appState = ref.read(appStateProvider);
    final config = ref.read(appConfigProvider);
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

    final onlineChannel = _selectedOnlineChannel;
    final paymentMethod =
        onlineChannel == null ? ApiPaymentMethod.cod : ApiPaymentMethod.online;

    if (onlineChannel != null && !config.isRazorpayConfigured) {
      showAppSnackBar(
        context,
        message: 'Online payment is not configured yet. Please select Cash on Delivery.',
      );
      return;
    }

    setState(() => _placing = true);
    try {
      final order =
          await ref.read(appStateProvider.notifier).placeCustomerOrder(
                paymentMethod: paymentMethod,
                addressId: widget.addressId ?? appState.selectedAddressId,
                idempotencyKey: _idempotencyKey,
                fallbackFinalTotalRupees: finalTotalRupees,
              );
      if (!mounted) return;
      if (order == null) {
        setState(() => _placing = false);
        return;
      }

      if (onlineChannel != null) {
        final session = ref.read(appStateProvider).session;
        final razorpayOrderId = order.payments.isNotEmpty
            ? order.payments.first.providerOrderId
            : null;
        final authoritativeTotal = order.grandTotal ?? order.total.toDouble();
        final checkoutPaise = authoritativeTotal > 0
            ? (authoritativeTotal * 100).round()
            : amountPaise;

        final result =
            await ref.read(razorpayPaymentServiceProvider).openCheckout(
                  keyId: config.razorpayKeyId,
                  amountPaise: checkoutPaise,
                  channel: onlineChannel,
                  merchantName: 'Vashnavi Cafe',
                  description: 'Order ${order.displayCode}',
                  orderId: razorpayOrderId,
                  customerName: session?.name,
                  customerPhone: session?.phone,
                  customerEmail: session?.email,
                );

        if (!mounted) return;
        if (!result.isSuccess) {
          setState(() => _placing = false);
          showAppSnackBar(
            context,
            message: result.message ?? 'Payment was not completed.',
          );
          return;
        }
        showAppSnackBar(
          context,
          message: 'Payment received — confirming your order.',
        );
      }

      ref.read(couponProvider.notifier).clear();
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
              width: 42,
              height: 28,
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
