import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'route_paths.dart';
import 'route_guards.dart';
import '../../state/providers.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../features/onboarding/screens/bootstrap_screen.dart';
import '../../features/onboarding/screens/splash_screen.dart';
import '../../features/onboarding/screens/login_screen.dart';
import '../../features/onboarding/screens/otp_screen.dart';
import '../../features/onboarding/screens/register_screen.dart';
import '../../features/onboarding/screens/permission_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/search/screens/search_screen.dart';
import '../../features/cart/screens/cart_screen.dart';
import '../../features/orders/screens/orders_screen.dart';
import '../../features/orders/screens/order_details_screen.dart';
import '../../features/orders/screens/repeat_order_screen.dart';
import '../../features/orders/screens/rate_order_screen.dart';
import '../../features/orders/screens/rewards_screen.dart';
import '../../features/orders/screens/notifications_screen.dart';
import '../../features/food/screens/menu_item_screen.dart';
import '../../features/food/screens/customize_screen.dart';
import '../../features/food/screens/added_to_cart_screen.dart';
import '../../features/checkout/screens/checkout_screen.dart';
import '../../features/checkout/screens/checkout_address_screen.dart';
import '../../features/checkout/screens/add_address_screen.dart';
import '../../features/checkout/screens/payment_screen.dart';
import '../../features/checkout/screens/coupon_screen.dart';
import '../../features/checkout/screens/use_coins_screen.dart';
import '../../features/checkout/screens/order_confirmation_screen.dart';
import '../../features/checkout/screens/order_tracking_screen.dart';
import '../../features/checkout/screens/live_tracking_screen.dart';
import '../../features/offers/screens/offers_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';
import '../../features/profile/screens/settings_screen.dart';
import '../../features/profile/screens/support_chat_screen.dart';
import '../../features/profile/screens/faq_screen.dart';
import '../../features/profile/screens/about_us_screen.dart';
import '../../features/profile/screens/logout_screen.dart';
import '../../features/favorites/screens/favorites_screen.dart';
import '../../features/categories/screens/categories_screen.dart';
import '../../features/categories/screens/category_listing_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final goRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(appStateProvider, (_, __) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Paths.root,
    refreshListenable: refresh,
    redirect: (context, state) => guardRedirect(ref, state.matchedLocation),
    errorBuilder: (context, state) => const RouteNotFoundWidget(),
    routes: [
      GoRoute(path: Paths.root, builder: (_, __) => const BootstrapScreen()),
      GoRoute(path: Paths.splash, builder: (_, __) => const SplashScreenRoute()),
      GoRoute(path: Paths.login, builder: (_, __) => const LoginRoute()),
      GoRoute(path: Paths.otp, builder: (_, __) => const OtpRoute()),
      GoRoute(path: Paths.register, builder: (_, __) => const RegisterRoute()),
      GoRoute(path: Paths.permissionsLocation, builder: (_, __) => const PermissionLocationRoute()),
      GoRoute(path: Paths.permissionsNotifications, builder: (_, __) => const PermissionNotificationsRoute()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: Paths.home, builder: (_, __) => const HomeRoute())]),
          StatefulShellBranch(routes: [GoRoute(path: Paths.search, builder: (_, s) => SearchRoute(q: s.uri.queryParameters['q'] ?? ''))]),
          StatefulShellBranch(routes: [GoRoute(path: Paths.cart, builder: (_, __) => const CartRoute())]),
          StatefulShellBranch(routes: [GoRoute(path: Paths.orders, builder: (_, __) => const OrdersRoute())]),
          StatefulShellBranch(routes: [GoRoute(path: Paths.profile, builder: (_, __) => const ProfileRoute())]),
        ],
      ),
      GoRoute(path: Paths.editProfile, builder: (_, __) => const EditProfileRoute(), parentNavigatorKey: rootNavigatorKey),
      GoRoute(path: Paths.settings, builder: (_, __) => const SettingsRoute(), parentNavigatorKey: rootNavigatorKey),
      GoRoute(path: Paths.support, builder: (_, __) => const SupportChatRoute(), parentNavigatorKey: rootNavigatorKey),
      GoRoute(path: Paths.faq, builder: (_, __) => const FaqRoute(), parentNavigatorKey: rootNavigatorKey),
      GoRoute(path: Paths.about, builder: (_, __) => const AboutUsRoute(), parentNavigatorKey: rootNavigatorKey),
      GoRoute(path: Paths.logout, builder: (_, __) => const LogoutRoute(), parentNavigatorKey: rootNavigatorKey),
      GoRoute(path: Paths.rewards, builder: (_, __) => const RewardsRoute(), parentNavigatorKey: rootNavigatorKey),
      GoRoute(path: Paths.notifications, builder: (_, __) => const NotificationsRoute(), parentNavigatorKey: rootNavigatorKey),
      GoRoute(path: Paths.favorites, builder: (_, __) => const FavoritesRoute(), parentNavigatorKey: rootNavigatorKey),
      GoRoute(path: Paths.offers, builder: (_, __) => const OffersRoute(), parentNavigatorKey: rootNavigatorKey),
      GoRoute(path: Paths.categories, builder: (_, __) => const CategoriesRoute(), parentNavigatorKey: rootNavigatorKey),
      GoRoute(
        path: Paths.categoryListing,
        builder: (_, s) => CategoryListingRoute(categoryId: s.pathParameters['categoryId'] ?? ''),
        parentNavigatorKey: rootNavigatorKey,
      ),
      GoRoute(
        path: Paths.menuItem,
        builder: (_, s) => MenuItemRoute(itemId: s.pathParameters['itemId'] ?? ''),
        parentNavigatorKey: rootNavigatorKey,
      ),
      GoRoute(
        path: Paths.menuItemCustomize,
        builder: (_, s) => CustomizeRoute(
          itemId: s.pathParameters['itemId'] ?? '',
          initialSpice: s.uri.queryParameters['spice'] ?? 'Medium',
          initialStyle: s.uri.queryParameters['style'] ?? 'Steamed',
        ),
        parentNavigatorKey: rootNavigatorKey,
      ),
      GoRoute(
        path: Paths.addedToCart,
        builder: (_, s) => AddedToCartRoute(
          itemName: s.uri.queryParameters['name'] ?? 'Paneer Momos',
          itemSize: s.uri.queryParameters['size'] ?? '8 Pcs',
          price: int.tryParse(s.uri.queryParameters['price'] ?? '80') ?? 80,
        ),
        parentNavigatorKey: rootNavigatorKey,
      ),
      GoRoute(path: Paths.checkout, builder: (_, __) => const CheckoutRoute(), parentNavigatorKey: rootNavigatorKey),
      GoRoute(path: Paths.checkoutAddress, builder: (_, __) => const CheckoutAddressRoute(), parentNavigatorKey: rootNavigatorKey),
      GoRoute(path: Paths.checkoutAddressNew, builder: (_, __) => const AddAddressRoute(), parentNavigatorKey: rootNavigatorKey),
      GoRoute(
        path: Paths.checkoutPayment,
        builder: (_, s) => PaymentRoute(
          addressId: s.uri.queryParameters['addressId'],
        ),
        parentNavigatorKey: rootNavigatorKey,
      ),
      GoRoute(path: Paths.checkoutCoupon, builder: (_, __) => const CouponRoute(), parentNavigatorKey: rootNavigatorKey),
      GoRoute(path: Paths.checkoutCoins, builder: (_, __) => const UseCoinsRoute(), parentNavigatorKey: rootNavigatorKey),
      GoRoute(
        path: Paths.orderConfirmation,
        builder: (_, s) => OrderConfirmationRoute(orderId: s.pathParameters['orderId'] ?? ''),
        parentNavigatorKey: rootNavigatorKey,
      ),
      GoRoute(
        path: Paths.orderTracking,
        builder: (_, s) => OrderTrackingRoute(orderId: s.pathParameters['orderId'] ?? ''),
        parentNavigatorKey: rootNavigatorKey,
      ),
      GoRoute(
        path: Paths.orderLiveTracking,
        builder: (_, s) => LiveTrackingRoute(orderId: s.pathParameters['orderId'] ?? ''),
        parentNavigatorKey: rootNavigatorKey,
      ),
      GoRoute(
        path: Paths.orderDetails,
        builder: (_, s) => OrderDetailsRoute(orderId: s.pathParameters['orderId'] ?? ''),
        parentNavigatorKey: rootNavigatorKey,
      ),
      GoRoute(
        path: Paths.orderRepeat,
        builder: (_, s) => RepeatOrderRoute(orderId: s.pathParameters['orderId'] ?? ''),
        parentNavigatorKey: rootNavigatorKey,
      ),
      GoRoute(
        path: Paths.orderRate,
        builder: (_, s) => RateOrderRoute(orderId: s.pathParameters['orderId'] ?? ''),
        parentNavigatorKey: rootNavigatorKey,
      ),
    ],
  );
});

class RouteNotFoundWidget extends StatelessWidget {
  const RouteNotFoundWidget({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              Text('Page not found', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => context.go(Paths.home),
                child: const Text('Go Home'),
              ),
            ],
          ),
        ),
      );
}

class AppShell extends ConsumerWidget {
  final StatefulNavigationShell shell;
  const AppShell({required this.shell, super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(appStateProvider).cartCount;
    return Scaffold(
      body: shell,
      bottomNavigationBar: AppBottomNav(
        currentIndex: shell.currentIndex,
        onTap: (index) => shell.goBranch(index),
        cartCount: cartCount,
      ),
    );
  }
}
