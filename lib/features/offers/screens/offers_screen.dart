import 'package:flutter/material.dart';
import 'package:customer_app/shared/widgets/skeleton_box.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/core/money/money.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/responsive/responsive.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/app_snack_bar.dart';
import '../../../shared/widgets/coupon_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../state/providers.dart';
import 'package:customer_app/data/models/coupon.dart';

class OffersRoute extends ConsumerStatefulWidget {
  const OffersRoute({super.key});
  @override
  ConsumerState<OffersRoute> createState() => _OffersRouteState();
}

class _OffersRouteState extends ConsumerState<OffersRoute> {
  List<Coupon> _offers = [];
  bool _loading = true;

  static const Map<String, int> _discounts = {
    'offer1': 40,
    'offer2': 20,
    'offer3': 50,
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final catalog = await ref.read(catalogRepositoryProvider).getCatalog();
    if (!mounted) return;
    setState(() {
      _offers = catalog.offers;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedCoupon = ref.watch(couponProvider).coupon;
    return AppScaffold(
      title: AppStrings.offers,
      showBack: true,
      child: _loading
          ? const ContentFrame(child: ListSkeleton(itemCount: 4, imageSize: 56))
          : ContentFrame(
              child: _offers.isEmpty
                  ? const EmptyState(icon: Icons.local_offer, title: 'No offers', message: 'Check back soon for deals.')
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        const Text(
                          'Best Offers For You',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 12),
                        ..._offers.map((c) => CouponCard(
                              coupon: c,
                              showUseButton: true,
                              selected: selectedCoupon?.id == c.id,
                              onSelected: () {
                                ref.read(couponProvider.notifier).select(c, Money.rupees(_discounts[c.id] ?? 30));
                                showAppSnackBar(context, message: 'Code ${c.code} applied to your cart!');
                              },
                            )),
                      ],
                    ),
            ),
    );
  }
}
