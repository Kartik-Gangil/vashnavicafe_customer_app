import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:customer_app/core/money/money.dart';
import 'package:customer_app/core/strings/app_strings.dart';
import 'package:customer_app/core/theme/app_tokens.dart';
import 'package:customer_app/data/models/order.dart';
import 'package:customer_app/shared/widgets/app_scaffold.dart';
import 'package:customer_app/shared/widgets/app_segmented_control.dart';
import 'package:customer_app/shared/widgets/empty_state.dart';
import 'package:customer_app/shared/widgets/delivery_otp_card.dart';
import 'package:customer_app/shared/widgets/food_image.dart';
import 'package:customer_app/shared/widgets/status_chip.dart';
import 'package:customer_app/state/app_state.dart';
import 'package:customer_app/state/providers.dart';

class OrdersRoute extends ConsumerStatefulWidget {
  const OrdersRoute({super.key});
  @override
  ConsumerState<OrdersRoute> createState() => _OrdersRouteState();
}

class _OrdersRouteState extends ConsumerState<OrdersRoute> {
  int _tab = 0;
  static const _tabs = [
    AppStrings.all,
    AppStrings.ongoing,
    AppStrings.completed,
    AppStrings.cancelled,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(appConfigProvider).isLiveApiEnabled) {
        unawaited(ref.read(appStateProvider.notifier).refreshOrders());
      }
    });
  }

  static bool _isOngoing(OrderStatus status) {
    switch (status) {
      case OrderStatus.placed:
      case OrderStatus.accepted:
      case OrderStatus.preparing:
      case OrderStatus.ready:
      case OrderStatus.riderAssigned:
      case OrderStatus.outForDelivery:
        return true;
      case OrderStatus.delivered:
      case OrderStatus.cancelled:
        return false;
    }
  }

  List<Order> _orders(AppState appState) {
    final all = appState.orders;
    switch (_tab) {
      case 0:
        return all;
      case 1:
        return all.where((o) => _isOngoing(o.status)).toList();
      case 2:
        return all.where((o) => o.status == OrderStatus.delivered).toList();
      case 3:
        return all.where((o) => o.status == OrderStatus.cancelled).toList();
      default:
        return all;
    }
  }

  String _statusLabel(OrderStatus status) {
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
    final appState = ref.watch(appStateProvider);
    final orders = _orders(appState);

    return AppScaffold(
      title: AppStrings.myOrders,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: AppSegmentedControl(
              items: _tabs,
              selectedIndex: _tab,
              onSelected: (i) => setState(() => _tab = i),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () =>
                  ref.read(appStateProvider.notifier).refreshOrders(),
              child: orders.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 80),
                        EmptyState(
                          icon: Icons.receipt_outlined,
                          title: 'No orders',
                          message: 'No orders found in this category.',
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: orders.length,
                      itemBuilder: (_, i) {
                        final order = orders[i];
                        final parts = order.date.split('·');
                        final dateHeader = parts.first.trim();
                        final timePart =
                            parts.length > 1 ? parts.last.trim() : '';
                        final firstItem =
                            order.items.isNotEmpty ? order.items.first : null;
                        final title = firstItem != null
                            ? '${firstItem.food.name} (${firstItem.size})'
                            : (order.restaurant?.name ?? 'Vaishnavi Café Order');

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8, top: 4),
                              child: Text(
                                dateHeader,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () =>
                                  context.push('/orders/${order.id}/details'),
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.lg),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  children: [
                                    FoodImage(
                                      url: firstItem?.food.image ?? '',
                                      width: 62,
                                      height: 62,
                                      borderRadius: AppRadius.md,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            title,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textPrimary,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            'Order ID: ${order.displayCode}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '${Money.rupees(order.total).format()}${timePart.isNotEmpty ? '  •  $timePart' : ''}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 4,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              StatusChip(
                                                status:
                                                    _statusLabel(order.status),
                                              ),
                                              if (order.delivery?.hasVisibleOtp ==
                                                  true)
                                                DeliveryOtpBadge(
                                                  delivery: order.delivery!,
                                                ),
                                            ],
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
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
