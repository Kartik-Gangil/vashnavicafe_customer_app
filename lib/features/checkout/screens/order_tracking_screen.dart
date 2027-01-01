import 'dart:async';
import 'package:flutter/material.dart';
import 'package:customer_app/shared/widgets/skeleton_box.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:customer_app/core/routing/route_paths.dart';
import 'package:customer_app/core/strings/app_strings.dart';
import 'package:customer_app/core/theme/app_tokens.dart';
import 'package:customer_app/data/models/order.dart';
import 'package:customer_app/shared/widgets/app_button.dart';
import 'package:customer_app/shared/widgets/app_scaffold.dart';
import 'package:customer_app/shared/widgets/app_snack_bar.dart';
import 'package:customer_app/shared/widgets/confirm_dialog.dart';
import 'package:customer_app/shared/widgets/delivery_otp_card.dart';
import 'package:customer_app/shared/widgets/error_state.dart';
import 'package:customer_app/shared/widgets/route_loading.dart';
import 'package:customer_app/state/providers.dart';

class OrderTrackingRoute extends ConsumerStatefulWidget {
  final String orderId;
  const OrderTrackingRoute({required this.orderId, super.key});
  @override
  ConsumerState<OrderTrackingRoute> createState() => _OrderTrackingRouteState();
}

class _OrderTrackingRouteState extends ConsumerState<OrderTrackingRoute> {
  Order? _order;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final fromState = ref
        .read(appStateProvider)
        .orders
        .where((o) => o.id == widget.orderId)
        .firstOrNull;
    if (fromState != null && !ref.read(appConfigProvider).isLiveApiEnabled) {
      setState(() {
        _order = fromState;
        _loading = false;
      });
      return;
    }
    try {
      final order =
          await ref.read(appStateProvider.notifier).fetchOrderDetail(widget.orderId);
      if (!mounted) return;
      final resolved = order ?? fromState;
      setState(() {
        _order = resolved;
        _loading = false;
        _error = resolved == null ? AppStrings.notFound : null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _order = fromState;
        _loading = false;
        _error = fromState == null ? AppStrings.somethingWentWrong : null;
      });
    }
  }

  void _cancel(Order order) {
    showDialog<void>(
      context: context,
      builder: (_) => ConfirmDialog(
        title: AppStrings.cancelOrder,
        message: 'Are you sure you want to cancel this order?',
        destructive: true,
        onConfirm: () {
          ref.read(appStateProvider.notifier).cancelOrder(order.id);
          Navigator.of(context).pop();
          showAppSnackBar(context, message: 'Order ${order.displayCode} cancelled');
          context.go(Paths.orders);
        },
      ),
    );
  }

  Future<void> _callRider(String phone, String name) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (mounted) {
      showAppSnackBar(context, message: 'Calling $name ($phone)...');
    }
  }

  String _fmtTime(DateTime? dt, String fallback) {
    if (dt == null) return fallback;
    return DateFormat('hh:mm a').format(dt.toLocal());
  }

  int _stageRank(OrderStatus s) {
    switch (s) {
      case OrderStatus.placed:
        return 0;
      case OrderStatus.accepted:
        return 1;
      case OrderStatus.preparing:
        return 2;
      case OrderStatus.ready:
        return 3;
      case OrderStatus.riderAssigned:
        return 4;
      case OrderStatus.outForDelivery:
        return 5;
      case OrderStatus.delivered:
        return 6;
      case OrderStatus.cancelled:
        return -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const RouteLoading(child: OrderTrackingSkeleton());
    if (_error != null || _order == null) {
      return AppScaffold(
        title: AppStrings.orderTracking,
        showBack: true,
        child: ErrorState(message: _error ?? AppStrings.notFound, onRetry: _load),
      );
    }

    final order = _order!;
    final rank = _stageRank(order.status);
    final del = order.delivery;
    final rider = del?.rider;

    final steps = order.status == OrderStatus.cancelled
        ? [
            (
              title: AppStrings.placed,
              time: _fmtTime(order.createdAt, 'Order placed'),
              sub: null,
              icon: Icons.check_rounded,
              done: true,
              active: false,
            ),
            (
              title: AppStrings.cancelled,
              time: 'Cancelled',
              sub: 'This order has been cancelled.',
              icon: Icons.close_rounded,
              done: false,
              active: true,
            ),
          ]
        : [
            (
              title: AppStrings.placed,
              time: _fmtTime(order.createdAt, 'Confirmed'),
              sub: null,
              icon: Icons.check_rounded,
              done: rank >= 0,
              active: rank == 0,
            ),
            (
              title: AppStrings.accepted,
              time: rank >= 1 ? 'Accepted by kitchen' : 'Pending',
              sub: null,
              icon: Icons.check_rounded,
              done: rank >= 1,
              active: rank == 1,
            ),
            (
              title: AppStrings.preparing,
              time: rank >= 2 ? 'In kitchen' : 'Pending',
              sub: 'We are preparing your delicious food',
              icon: Icons.restaurant_rounded,
              done: rank >= 2,
              active: rank == 2,
            ),
            (
              title: AppStrings.ready,
              time: _fmtTime(del?.pickedUpAt, rank >= 3 ? 'Ready' : 'Pending'),
              sub: null,
              icon: Icons.inventory_2_outlined,
              done: rank >= 3,
              active: rank == 3,
            ),
            (
              title: AppStrings.riderAssigned,
              time: _fmtTime(
                del?.assignedAt,
                rank >= 4 ? 'Assigned' : 'Pending',
              ),
              sub: rider != null ? 'Assigned to ${rider.name}' : null,
              icon: Icons.person_pin_circle_outlined,
              done: rank >= 4,
              active: rank == 4,
            ),
            (
              title: AppStrings.outForDelivery,
              time: _fmtTime(
                del?.outForDeliveryAt,
                rank >= 5 ? 'On the way' : 'Pending',
              ),
              sub: 'Rider is on the way to deliver your order',
              icon: Icons.delivery_dining_rounded,
              done: rank >= 6,
              active: rank == 5,
            ),
            (
              title: AppStrings.delivered,
              time: _fmtTime(del?.deliveredAt, 'Yet to be delivered'),
              sub: null,
              icon: Icons.home_outlined,
              done: rank >= 6,
              active: false,
            ),
          ];

    final etaLabel = del?.estimatedMinutes != null
        ? '${del!.estimatedMinutes} mins'
        : '25-30 mins';

    return AppScaffold(
      title: AppStrings.orderTracking,
      showBack: true,
      rightLabel: 'Help',
      onRightTap: () => context.push('/support'),
      stickyFooter: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppButton(
              text: 'View Live Map',
              onPressed: () =>
                  context.push(Paths.orderLiveTrackingPath(order.id)),
            ),
            const SizedBox(height: 10),
            if (order.canCancel)
              AppButton(
                text: AppStrings.cancelOrder,
                variant: AppButtonVariant.outline,
                onPressed: () => _cancel(order),
              )
            else
              AppButton(
                text: AppStrings.contactSupport,
                variant: AppButtonVariant.outline,
                onPressed: () => context.push('/support'),
              ),
          ],
        ),
      ),
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _load,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Order ID : ${order.displayCode}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Text(
                    'Estimated Delivery',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    etaLabel,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              if (del?.hasVisibleOtp == true) ...[
                const SizedBox(height: 16),
                DeliveryOtpCard(delivery: del!),
              ],
              const SizedBox(height: 22),
              ...List.generate(steps.length, (i) {
                final s = steps[i];
                final isLast = i == steps.length - 1;
                final dotColor = s.done
                    ? AppColors.success
                    : s.active
                        ? AppColors.primary
                        : AppColors.surface;
                final iconColor = (s.done || s.active)
                    ? Colors.white
                    : AppColors.textSecondary;

                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: dotColor,
                              shape: BoxShape.circle,
                              border: (!s.done && !s.active)
                                  ? Border.all(color: AppColors.border)
                                  : null,
                            ),
                            child: Icon(s.icon, size: 16, color: iconColor),
                          ),
                          if (!isLast)
                            Expanded(
                              child: Container(
                                width: 2,
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                color: s.done
                                    ? AppColors.success
                                    : AppColors.border,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.title,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: (s.done || s.active)
                                      ? AppColors.textPrimary
                                      : AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                s.time,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              if (s.sub != null) ...[
                                const SizedBox(height: 3),
                                Text(
                                  s.sub!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 20),
              if (rider != null || !ref.read(appConfigProvider).isLiveApiEnabled)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 22,
                            backgroundColor: AppColors.primaryTint,
                            child: Icon(
                              Icons.person_rounded,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  rider?.name ?? 'Delivery Partner',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  rider?.vehicleNumber != null
                                      ? '${rider!.vehicleType ?? 'Rider'} · ${rider.vehicleNumber}'
                                      : 'Your Delivery Partner',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Text(
                            '4.8',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 3),
                          const Icon(
                            Icons.star_rounded,
                            color: AppColors.warning,
                            size: 17,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: (rider?.phone.isNotEmpty ?? false)
                                  ? () {
                                      final phone = rider!.phone;
                                      final name = rider.name;
                                      unawaited(_callRider(phone, name));
                                    }
                                  : null,
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.border),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.sm),
                                ),
                                minimumSize: const Size.fromHeight(40),
                              ),
                              child: const Icon(
                                Icons.call_outlined,
                                size: 19,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => context.push('/support'),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.border),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.sm),
                                ),
                                minimumSize: const Size.fromHeight(40),
                              ),
                              child: const Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: 19,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.delivery_dining_outlined,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Assigning a delivery partner to your order...',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
