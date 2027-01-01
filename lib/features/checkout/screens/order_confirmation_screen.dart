import 'package:flutter/material.dart';
import 'package:customer_app/shared/widgets/skeleton_box.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/strings/app_strings.dart';
import 'package:customer_app/core/money/money.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/routing/route_paths.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/route_loading.dart';
import '../../../state/providers.dart';
import 'package:customer_app/data/models/order.dart';

class OrderConfirmationRoute extends ConsumerStatefulWidget {
  final String orderId;
  const OrderConfirmationRoute({required this.orderId, super.key});
  @override
  ConsumerState<OrderConfirmationRoute> createState() => _OrderConfirmationRouteState();
}

class _OrderConfirmationRouteState extends ConsumerState<OrderConfirmationRoute> {
  Order? _order;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final stateOrder = ref.read(appStateProvider).orders.where((o) => o.id == widget.orderId).firstOrNull ??
        ref.read(appStateProvider).latestOrder;
    if (stateOrder != null && stateOrder.id == widget.orderId) {
      setState(() {
        _order = stateOrder;
        _loading = false;
      });
      return;
    }
    try {
      final order = await ref.read(orderRepositoryProvider).getOrder(widget.orderId);
      if (!mounted) return;
      setState(() {
        _order = order ?? stateOrder;
        _loading = false;
        if (_order == null) _error = AppStrings.notFound;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.somethingWentWrong;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const RouteLoading(child: DetailSkeleton());
    if (_error != null || _order == null) {
      return AppScaffold(
        title: 'Confirmation',
        showBack: true,
        child: ErrorState(message: _error ?? AppStrings.notFound, onRetry: _load),
      );
    }

    final order = _order!;
    final payment = order.payments.isNotEmpty ? order.payments.first : null;
    final paymentLabel = payment != null
        ? '${payment.mode} (${payment.status.apiValue})  •  ${Money.rupees(order.total).format()}'
        : 'Paid  •  ${Money.rupees(order.total).format()}';
    final selectedAddress = ref.watch(appStateProvider).selectedAddress;
    final addressDisplay = order.address?.address.split(',').take(2).join(',') ??
        selectedAddress?.address.split(',').take(2).join(',') ??
        'Vaishali Nagar, Jaipur';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ContentFrame(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              children: [
                const SizedBox(height: 24),
                Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_rounded, color: Colors.white, size: 48),
                    ),
                    const Positioned(top: -8, left: -12, child: _ConfettiDot(color: AppColors.primary, size: 8)),
                    const Positioned(top: 6, right: -18, child: _ConfettiDot(color: AppColors.warning, size: 9)),
                    const Positioned(bottom: 0, left: -16, child: _ConfettiDot(color: Color(0xFF3B82F6), size: 7)),
                    const Positioned(bottom: -6, right: -10, child: _ConfettiDot(color: AppColors.success, size: 8)),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  AppStrings.orderConfirmed,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Yay! Your delicious food is\non the way',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.45),
                ),
                const SizedBox(height: 28),
                InkWell(
                  onTap: () => context.push('/orders/${order.id}/details'),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Text('Order ID', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                        const Spacer(),
                        Text(
                          order.displayCode,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _detailRow('Order Date', order.date),
                _detailRow('Payment', paymentLabel),
                _detailRow('Delivery Address', addressDisplay),
                const SizedBox(height: 36),
                AppButton(
                  text: AppStrings.trackOrder,
                  onPressed: () => context.go(Paths.orderTrackingPath(order.id)),
                ),
                const SizedBox(height: 12),
                AppButton(
                  text: AppStrings.backToHome,
                  variant: AppButtonVariant.outline,
                  onPressed: () => context.go(Paths.home),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            const Spacer(),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
      );
}

class _ConfettiDot extends StatelessWidget {
  const _ConfettiDot({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
