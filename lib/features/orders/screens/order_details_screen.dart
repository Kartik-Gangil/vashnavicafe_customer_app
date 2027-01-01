import 'dart:async';
import 'package:flutter/material.dart';
import 'package:customer_app/shared/widgets/skeleton_box.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:customer_app/core/money/money.dart';
import 'package:customer_app/core/routing/route_paths.dart';
import 'package:customer_app/core/strings/app_strings.dart';
import 'package:customer_app/core/theme/app_tokens.dart';
import 'package:customer_app/data/models/order.dart';
import 'package:customer_app/shared/widgets/app_button.dart';
import 'package:customer_app/shared/widgets/app_scaffold.dart';
import 'package:customer_app/shared/widgets/app_snack_bar.dart';
import 'package:customer_app/shared/widgets/delivery_otp_card.dart';
import 'package:customer_app/shared/widgets/empty_state.dart';
import 'package:customer_app/shared/widgets/food_image.dart';
import 'package:customer_app/shared/widgets/route_loading.dart';
import 'package:customer_app/state/providers.dart';

class OrderDetailsRoute extends ConsumerStatefulWidget {
  const OrderDetailsRoute({super.key, required this.orderId});
  final String orderId;

  @override
  ConsumerState<OrderDetailsRoute> createState() => _OrderDetailsRouteState();
}

class _OrderDetailsRouteState extends ConsumerState<OrderDetailsRoute> {
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    if (!ref.read(appConfigProvider).isLiveApiEnabled) return;
    final hasCached =
        ref.read(appStateProvider).orders.any((o) => o.id == widget.orderId);
    if (!hasCached && mounted) setState(() => _loading = true);
    try {
      await ref.read(appStateProvider.notifier).fetchOrderDetail(widget.orderId);
    } catch (_) {
      // Fall back to cached order if offline.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _statusTitle(OrderStatus status) {
    switch (status) {
      case OrderStatus.placed:
        return AppStrings.placed;
      case OrderStatus.accepted:
        return AppStrings.accepted;
      case OrderStatus.preparing:
        return AppStrings.preparing;
      case OrderStatus.ready:
        return AppStrings.ready;
      case OrderStatus.riderAssigned:
        return AppStrings.riderAssigned;
      case OrderStatus.outForDelivery:
        return AppStrings.outForDelivery;
      case OrderStatus.delivered:
        return AppStrings.delivered;
      case OrderStatus.cancelled:
        return AppStrings.cancelled;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const RouteLoading(child: DetailSkeleton());
    final orders = ref.watch(appStateProvider).orders;
    final order = orders.where((o) => o.id == widget.orderId).firstOrNull;

    if (order == null) {
      return const AppScaffold(
        title: AppStrings.orderDetails,
        showBack: true,
        child: EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Order not found',
          message: 'Unable to find order details.',
        ),
      );
    }

    final isDelivered = order.status == OrderStatus.delivered;
    final isCancelled = order.status == OrderStatus.cancelled;
    final statusColor = isDelivered
        ? AppColors.success
        : isCancelled
            ? AppColors.danger
            : AppColors.primary;
    final statusBg = isDelivered
        ? AppColors.successTint
        : isCancelled
            ? AppColors.dangerTint
            : AppColors.primaryTint;
    final statusTitle = _statusTitle(order.status);

    final payment = order.payments.isNotEmpty ? order.payments.first : null;
    final subtotalDisplay = order.subtotal != null
        ? Money((order.subtotal! * 100).round()).format()
        : Money.rupees(order.total).format();
    final taxDisplay = order.taxTotal != null
        ? Money((order.taxTotal! * 100).round()).format()
        : null;
    final deliveryDisplay = order.deliveryFee != null
        ? (order.deliveryFee! <= 0
            ? AppStrings.free
            : Money((order.deliveryFee! * 100).round()).format())
        : null;

    return AppScaffold(
      title: AppStrings.orderDetails,
      showBack: true,
      rightLabel: 'Help',
      onRightTap: () => context.push('/support'),
      stickyFooter: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Row(
          children: [
            Expanded(
              child: AppButton(
                text: AppStrings.reorder,
                variant: AppButtonVariant.outline,
                onPressed: () => context.push('/orders/${order.id}/repeat'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppButton(
                text: isDelivered ? 'Rate Order' : AppStrings.trackOrder,
                onPressed: () {
                  if (isDelivered) {
                    context.push('/orders/${order.id}/rate');
                  } else {
                    context.push(Paths.orderTrackingPath(order.id));
                  }
                },
              ),
            ),
          ],
        ),
      ),
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isDelivered
                              ? Icons.check_circle_rounded
                              : isCancelled
                                  ? Icons.cancel_rounded
                                  : Icons.local_shipping_rounded,
                          color: statusColor,
                          size: 20,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          statusTitle,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isDelivered
                          ? 'Your order was delivered on ${order.date}'
                          : 'Order placed on ${order.date}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (order.delivery?.hasVisibleOtp == true) ...[
                const SizedBox(height: 16),
                DeliveryOtpCard(delivery: order.delivery!),
              ],
              const SizedBox(height: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Text(
                      'Order ID',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        order.displayCode,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        unawaited(
                          Clipboard.setData(ClipboardData(text: order.id)),
                        );
                        showAppSnackBar(context, message: 'Order ID copied');
                      },
                      child: const Text(
                        'Copy',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (payment != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Payment (${payment.mode})',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        payment.status.apiValue,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              const Text(
                'Items',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              ...order.items.map(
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
                        width: 48,
                        height: 48,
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
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              Money.rupees(item.unitPrice ?? item.food.price)
                                  .format(),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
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
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _billLine('Item Total', subtotalDisplay),
                    if (taxDisplay != null) _billLine('GST', taxDisplay),
                    if (deliveryDisplay != null)
                      _billLine('Delivery Fee', deliveryDisplay),
                    if (order.subtotal == null) ...[
                      _billLine('Packaging Fee', '₹10'),
                      _billLine('Delivery Fee', '₹20'),
                    ],
                    const Divider(height: 20, color: AppColors.border),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Paid',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          Money.rupees(order.total).format(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Delivery Address',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      order.address?.address ??
                          'Vaishali Nagar, Near Amrapali Circle, Jaipur - 302021',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _billLine(String label, String value, {Color? color}) => Padding(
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
                color: color ?? AppColors.textPrimary,
              ),
            ),
          ],
        ),
      );
}
