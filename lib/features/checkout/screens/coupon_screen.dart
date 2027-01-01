import 'package:flutter/material.dart';
import 'package:customer_app/shared/widgets/skeleton_box.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:customer_app/core/config/app_config.dart';
import 'package:customer_app/core/money/money.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/responsive/responsive.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/app_snack_bar.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../state/providers.dart';
import 'package:customer_app/data/models/coupon.dart';

class CouponRoute extends ConsumerStatefulWidget {
  const CouponRoute({super.key});
  @override
  ConsumerState<CouponRoute> createState() => _CouponRouteState();
}

class _CouponRouteState extends ConsumerState<CouponRoute> {
  final _codeController = TextEditingController();
  List<Coupon> _offers = [];
  bool _loading = true;
  String? _error;

  static const _extraTickets = [
    Coupon(
      id: 'flat20',
      title: 'Flat 20% OFF',
      subtitle: 'On orders above ₹199',
      code: 'FLAT20',
      color: '#ECFDF5',
      emoji: '🏷️',
    ),
    Coupon(
      id: 'welcome10',
      title: 'Flat 10% OFF',
      subtitle: 'On orders above ₹99',
      code: 'WELCOME10',
      color: '#FEF2F2',
      emoji: '🎉',
    ),
    Coupon(
      id: 'save30',
      title: 'Flat ₹30 OFF',
      subtitle: 'On orders above ₹249',
      code: 'SAVE30',
      color: '#F0FDF4',
      emoji: '💚',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final catalog = await ref.read(catalogRepositoryProvider).getCatalog();
      if (!mounted) return;
      setState(() {
        _offers = [..._extraTickets, ...catalog.offers];
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load offers. Please check your connection and try again.';
      });
    }
  }

  int _subtotalRupees() {
    final cart = ref.read(appStateProvider).cart;
    return cart.fold(0, (sum, e) => sum + e.lineTotal);
  }

  (int minOrder, Money? discount) _evaluateCoupon(Coupon coupon, int subtotal) {
    switch (coupon.code.toUpperCase()) {
      case 'VAISH20':
      case 'FLAT20':
        if (subtotal < 199) return (199, null);
        return (199, Money.rupees((subtotal * 0.20).round()));
      case 'WELCOME10':
        if (subtotal < 99) return (99, null);
        return (99, Money.rupees((subtotal * 0.10).round()));
      case 'SAVE30':
        if (subtotal < 249) return (249, null);
        return (249, Money.rupees(30));
      case 'WELCOME50':
        return (0, Money.rupees(50.clamp(0, subtotal)));
      case 'FREE99':
        final minOrder = AppConfig.freeDeliveryThreshold.paise ~/ 100;
        if (subtotal < minOrder) return (minOrder, null);
        return (minOrder, AppConfig.deliveryFee);
      default:
        return (0, null);
    }
  }

  void _applyCoupon(Coupon coupon) {
    final subtotal = _subtotalRupees();
    final (minOrder, discount) = _evaluateCoupon(coupon, subtotal);
    if (discount == null) {
      showAppSnackBar(
        context,
        message: minOrder > 0
            ? 'Minimum order of ₹$minOrder required for ${coupon.code}'
            : 'Invalid coupon code',
      );
      return;
    }
    ref.read(couponProvider.notifier).select(coupon, discount);
    showAppSnackBar(context, message: '${coupon.code} applied');
    context.pop();
  }

  void _applyTypedCode() {
    final typed = _codeController.text.trim().toUpperCase();
    if (typed.isEmpty) {
      showAppSnackBar(context, message: 'Enter a coupon code');
      return;
    }
    final matched = _offers.where((o) => o.code.toUpperCase() == typed).firstOrNull;
    if (matched == null) {
      showAppSnackBar(context, message: 'Invalid coupon code');
      return;
    }
    _applyCoupon(matched);
  }

  @override
  Widget build(BuildContext context) {
    final activeCoupon = ref.watch(couponProvider);
    final savingRupees = activeCoupon.discount.paise ~/ 100;

    return AppScaffold(
      title: 'Apply Coupon',
      showBack: true,
      stickyFooter: savingRupees > 0
          ? Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.successTint,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                children: [
                  const Icon(Icons.local_offer_rounded, size: 17, color: AppColors.success),
                  const SizedBox(width: 8),
                  Text(
                    'You are saving ₹$savingRupees on this order',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.success),
                  ),
                ],
              ),
            )
          : null,
      child: _loading
          ? const ContentFrame(child: ListSkeleton(itemCount: 4, imageSize: 52))
          : _error != null
              ? Center(child: ErrorState(message: _error!, onRetry: _load))
              : ContentFrame(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _codeController,
                              textCapitalization: TextCapitalization.characters,
                              decoration: InputDecoration(
                                hintText: 'Enter coupon code',
                                hintStyle: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(AppRadius.md),
                                  borderSide: const BorderSide(color: AppColors.border),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            height: 46,
                            child: ElevatedButton(
                              onPressed: _applyTypedCode,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(84, 46),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                                elevation: 0,
                              ),
                              child: const Text('Apply', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Best Offers For You',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 12),
                      ..._offers.map((c) {
                        final selected = activeCoupon.coupon?.id == c.id;
                        return InkWell(
                          onTap: () => _applyCoupon(c),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: selected ? AppColors.primaryTint.withValues(alpha: 0.45) : AppColors.background,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(
                                color: selected ? AppColors.primary : AppColors.border,
                                width: selected ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: AppColors.surface,
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(color: AppColors.border),
                                        ),
                                        child: Text(
                                          c.code,
                                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        c.title,
                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.danger),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        c.subtitle,
                                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                      ),
                                      const SizedBox(height: 6),
                                      const Text('T&C', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: selected ? AppColors.primary : Colors.transparent,
                                    border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: 1.5),
                                  ),
                                  child: selected ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
    );
  }
}
