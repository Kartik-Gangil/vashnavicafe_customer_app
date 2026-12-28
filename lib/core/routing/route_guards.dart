import 'package:riverpod/riverpod.dart';
import 'route_paths.dart';
import '../../state/providers.dart';

String? guardRedirect(ProviderRef ref, String location) {
  final appState = ref.read(appStateProvider);

  if (!appState.hydrated) return Paths.root;

  final isOnboarding = [
    Paths.splash,
    Paths.login,
    Paths.otp,
    Paths.register,
    Paths.permissionsLocation,
    Paths.permissionsNotifications,
  ].contains(location);

  final isAuth = [
        Paths.home,
        Paths.search,
        Paths.cart,
        Paths.orders,
        Paths.profile,
        Paths.editProfile,
        Paths.settings,
        Paths.support,
        Paths.faq,
        Paths.about,
        Paths.logout,
        Paths.rewards,
        Paths.notifications,
        Paths.favorites,
        Paths.offers,
        Paths.categories,
        Paths.addedToCart,
        Paths.checkout,
        Paths.checkoutAddress,
        Paths.checkoutAddressNew,
        Paths.checkoutPayment,
        Paths.checkoutCoupon,
        Paths.checkoutCoins,
      ].contains(location) ||
      location.startsWith('/categories/') ||
      location.startsWith('/menu/') ||
      location.startsWith('/orders/');

  if (appState.session == null) {
    if (isAuth && !isOnboarding) return Paths.login;
    return null;
  }

  if (isOnboarding && location != Paths.root) return Paths.home;
  return null;
}
