import 'package:flutter/material.dart';
import 'package:customer_app/shared/widgets/skeleton_box.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/routing/route_paths.dart';
import '../../../shared/widgets/food_card.dart';
import '../../../shared/widgets/food_image.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/route_loading.dart';
import '../../../shared/widgets/app_snack_bar.dart';
import '../../../state/providers.dart';
import 'package:customer_app/data/models/cart_item.dart';
import 'package:customer_app/data/models/delivery_address.dart';
import 'package:customer_app/data/models/menu_item.dart';
import 'package:customer_app/data/repositories/catalog_repository.dart';

class HomeRoute extends ConsumerStatefulWidget {
  const HomeRoute({super.key});
  @override
  ConsumerState<HomeRoute> createState() => _HomeRouteState();
}

class _HomeRouteState extends ConsumerState<HomeRoute> {
  CatalogResult? _catalog;
  DeliveryAddress? _activeAddress;
  bool _loading = true;
  String? _error;
  final _bannerController = PageController();
  int _bannerIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final catalogFuture = ref.read(catalogRepositoryProvider).getCatalog();
      final isSignedIn = ref.read(appStateProvider).session != null;
      final addressesFuture = isSignedIn
          ? ref.read(addressRepositoryProvider).getAddresses().catchError((_) => <DeliveryAddress>[])
          : Future.value(<DeliveryAddress>[]);
      final catalog = await catalogFuture;
      final addresses = await addressesFuture;
      if (!mounted) return;
      final notifier = ref.read(appStateProvider.notifier);
      if (catalog.restaurant != null) {
        notifier.setRestaurant(catalog.restaurant);
      }
      if (addresses.isNotEmpty) {
        notifier.setAddresses(addresses);
      }
      final selectedId = ref.read(appStateProvider).selectedAddressId;
      final matched = addresses.where((a) => a.id == selectedId).firstOrNull ??
          addresses.where((a) => a.isDefault).firstOrNull ??
          addresses.firstOrNull;
      setState(() {
        _catalog = catalog;
        _activeAddress = matched;
        _loading = false;
        _error = null;
      });
    } catch (e, st) {
      if (!mounted) return;
      debugPrint('HOME_LOAD_ERR: $e');
      debugPrint('HOME_LOAD_STACK: $st');
      setState(() {
        _error = AppStrings.unableToLoadMenu;
        _loading = false;
      });
    }
  }

  void _addToCart(MenuItem item) {
    ref.read(appStateProvider.notifier).addCartItems([
      CartItem(food: item, quantity: 1, size: '8 Pcs', spice: 'Mild', extras: const []),
    ]);
    showAppSnackBar(context, message: '${item.name} added to cart');
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const RouteLoading(child: HomeSkeleton());
    if (_error != null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(child: ErrorState(message: _error!, onRetry: _loadData)),
      );
    }

    final catalog = _catalog!;
    final appState = ref.watch(appStateProvider);
    final activeAddr = appState.selectedAddress ?? _activeAddress;
    final addressLine = activeAddr != null
        ? activeAddr.address.split(',').take(2).join(',')
        : (catalog.restaurant?.city ?? 'Vaishali Nagar, Jaipur');

    final firstImg = catalog.menuItems.isNotEmpty ? catalog.menuItems.first.image : '';
    final promoSlides = [
      (
        tag: 'Hot & Fresh',
        title: 'Paneer Momos',
        cta: 'Try Now →',
        itemId: catalog.menuItems.isNotEmpty ? catalog.menuItems.first.id : 'paneer-momos',
        image: catalog.menuItems.where((m) => m.id == 'paneer-momos').firstOrNull?.image ?? firstImg,
        colors: [const Color(0xFF9A3412), const Color(0xFFFF6A00)],
      ),
      (
        tag: 'Flat 20% Off',
        title: 'Special Pav Bhaji',
        cta: 'Order Now →',
        itemId: catalog.menuItems.where((m) => m.id == 'pav-bhaji').firstOrNull?.id ??
            (catalog.menuItems.isNotEmpty ? catalog.menuItems.first.id : 'pav-bhaji'),
        image: catalog.menuItems.where((m) => m.id == 'pav-bhaji').firstOrNull?.image ?? firstImg,
        colors: [const Color(0xFF7C2D12), const Color(0xFFEA580C)],
      ),
      (
        tag: 'Chef Choice',
        title: 'Tandoori Momos',
        cta: 'Explore →',
        itemId: catalog.menuItems.where((m) => m.id == 'tandoori-momos').firstOrNull?.id ??
            (catalog.menuItems.isNotEmpty ? catalog.menuItems.first.id : 'tandoori-momos'),
        image: catalog.menuItems.where((m) => m.id == 'tandoori-momos').firstOrNull?.image ?? firstImg,
        colors: [const Color(0xFF1F2937), const Color(0xFFFF6A00)],
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ContentFrame(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _loadData,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => context.push(Paths.checkoutAddress),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          child: Row(
                            children: [
                              const Icon(Icons.location_on_rounded, size: 22, color: AppColors.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      AppStrings.deliverTo,
                                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                    ),
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            addressLine,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textPrimary,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 2),
                                        const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.textPrimary),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => context.push('/notifications'),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Icon(Icons.notifications_none_rounded, size: 22, color: AppColors.textPrimary),
                              if (appState.notificationsEnabled && appState.unreadNotificationCount > 0)
                                Positioned(
                                  top: 8,
                                  right: 9,
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: () => context.go(Paths.search),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Container(
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.search_rounded, size: 20, color: AppColors.textSecondary),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              AppStrings.searchForFood,
                              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(Icons.tune_rounded, size: 19, color: AppColors.textSecondary),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 144,
                    child: PageView.builder(
                      controller: _bannerController,
                      itemCount: promoSlides.length,
                      onPageChanged: (i) => setState(() => _bannerIndex = i),
                      itemBuilder: (_, i) {
                        final slide = promoSlides[i];
                        return InkWell(
                          onTap: () => context.push(Paths.menuItemPath(slide.itemId)),
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: slide.colors,
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        slide.tag,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white.withValues(alpha: 0.9),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        slide.title,
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        slide.cta,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  width: 104,
                                  height: 104,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 3),
                                  ),
                                  child: ClipOval(
                                    child: FoodImage(
                                      url: slide.image,
                                      width: 104,
                                      height: 104,
                                      borderRadius: 999,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(promoSlides.length, (i) {
                      final active = i == _bannerIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: active ? 16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: active ? AppColors.primary : AppColors.border,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 18),
                  _SectionHeader(
                    title: AppStrings.topCategories,
                    onViewAll: () => context.push(Paths.categories),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 92,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: catalog.categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 14),
                      itemBuilder: (_, i) {
                        final c = catalog.categories[i];
                        return InkWell(
                          onTap: () => context.push(Paths.categoryListingPath(c.id)),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: SizedBox(
                            width: 64,
                            child: Column(
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(c.emoji, style: const TextStyle(fontSize: 28)),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  c.name,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  InkWell(
                    onTap: () => context.push(Paths.offers),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTint,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.local_offer_rounded, color: AppColors.primary, size: 20),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Best Offers For You • Save up to ₹50',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                            ),
                          ),
                          Text(
                            'View Offers',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
                          ),
                          SizedBox(width: 2),
                          Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.primary),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _SectionHeader(
                    title: AppStrings.popularNearYou,
                    onViewAll: () => context.push(Paths.categoryListingPath('momos')),
                  ),
                  const SizedBox(height: 10),
                  ...catalog.menuItems.map((item) => FoodListCard(
                        item: item,
                        oldPrice: item.price + 20,
                        showReviewsCount: false,
                        onTap: () => context.push(Paths.menuItemPath(item.id)),
                        onAdd: () => _addToCart(item),
                      )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.onViewAll});
  final String title;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const Spacer(),
        if (onViewAll != null)
          InkWell(
            onTap: onViewAll,
            child: const Text(
              AppStrings.viewAll,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
      ],
    );
  }
}
