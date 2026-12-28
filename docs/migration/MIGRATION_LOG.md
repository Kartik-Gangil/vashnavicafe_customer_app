# Migration Log — RN file → Flutter file

| # | RN File | Flutter File | Status |
|---|---|---|---|
| 1 | `app/index.tsx` | `lib/app.dart` (BootstrapScreen) | todo |
| 2 | `app/(onboarding)/_layout.tsx` | `lib/app.dart` (onboarding branch guards) | todo |
| 3 | `app/(onboarding)/splash.tsx` | `lib/features/onboarding/screens/splash_screen.dart` | todo |
| 4 | `app/(onboarding)/login.tsx` | `lib/features/onboarding/screens/login_screen.dart` | todo |
| 5 | `app/(onboarding)/otp.tsx` | `lib/features/onboarding/screens/otp_screen.dart` | todo |
| 6 | `app/(onboarding)/profile.tsx` | `lib/features/onboarding/screens/register_screen.dart` | todo (renamed /register) |
| 7 | `app/(onboarding)/location.tsx` | `lib/features/onboarding/screens/permission_screen.dart` (location) | todo (path /permissions/location) |
| 8 | `app/(onboarding)/notifications.tsx` | `lib/features/onboarding/screens/permission_screen.dart` (notifications) | todo (path /permissions/notifications) |
| 9 | `app/(app)/_layout.tsx` | `lib/app.dart` (auth branch guards) | todo |
| 10 | `app/(app)/(tabs)/_layout.tsx` | `lib/features/home/screens/app_shell.dart` (AppShell + AppBottomNav) | todo |
| 11 | `app/(app)/(tabs)/home.tsx` | `lib/features/home/screens/home_route.dart` | todo |
| 12 | `app/(app)/(tabs)/search.tsx` | `lib/features/search/screens/search_route.dart` | todo |
| 13 | `app/(app)/(tabs)/cart.tsx` | `lib/features/cart/screens/cart_route.dart` | todo |
| 14 | `app/(app)/(tabs)/orders.tsx` | `lib/features/orders/screens/orders_route.dart` | todo |
| 15 | `app/(app)/(tabs)/profile.tsx` | `lib/features/profile/screens/profile_route.dart` | todo |
| 16 | `app/(app)/(tabs)/favorites.tsx` | `lib/features/favorites/screens/favorites_route.dart` | todo |
| 17 | `app/(app)/(tabs)/offers.tsx` | `lib/features/offers/screens/offers_route.dart` | todo |
| 18 | `app/(app)/(tabs)/categories.tsx` | `lib/features/catalog/screens/categories_route.dart` | todo |
| 19 | `app/(app)/categories/[categoryId].tsx` | `lib/features/catalog/screens/category_listing_route.dart` | todo |
| 20 | `app/(app)/menu/[itemId].tsx` | `lib/features/food/screens/food_details_route.dart` | todo |
| 21 | `app/(app)/menu/[itemId]/customize.tsx` | `lib/features/food/screens/customize_route.dart` | todo |
| 22 | `app/(app)/checkout/address.tsx` | `lib/features/checkout/screens/address_list_route.dart` | todo |
| 23 | `app/(app)/checkout/address/new.tsx` | `lib/features/checkout/screens/add_address_route.dart` | todo |
| 24 | `app/(app)/checkout/payment.tsx` | `lib/features/checkout/screens/payment_route.dart` | todo |
| 25 | `app/(app)/checkout/coupon.tsx` | `lib/features/checkout/screens/coupon_route.dart` | todo |
| 26 | `app/(app)/orders/[orderId]/confirmation.tsx` | `lib/features/orders/screens/confirmation_route.dart` | todo |
| 27 | `app/(app)/orders/[orderId]/tracking.tsx` | `lib/features/orders/screens/tracking_route.dart` | todo |
| 28 | `app/(app)/orders/[orderId]/live-tracking.tsx` | `lib/features/orders/screens/live_tracking_route.dart` | todo |
| 29 | `app/(app)/ordering/*` | — | dropped(reason: fresh install, no legacy deep links) |
| 30 | `features/onboarding/screens/SplashScreen.tsx` | `lib/features/onboarding/screens/splash_screen.dart` | todo |
| 31 | `features/onboarding/screens/LoginScreen.tsx` | `lib/features/onboarding/screens/login_screen.dart` | todo |
| 32 | `features/onboarding/screens/OtpScreen.tsx` | `lib/features/onboarding/screens/otp_screen.dart` | todo |
| 33 | `features/onboarding/screens/ProfileScreen.tsx` | `lib/features/onboarding/screens/register_screen.dart` | todo |
| 34 | `features/onboarding/screens/PermissionScreen.tsx` | `lib/features/onboarding/screens/permission_screen.dart` | todo |
| 35 | `features/onboarding/screens/OnboardingCompleteScreen.tsx` | — | dropped(reason: no route in RN) |
| 36 | `features/discovery/screens/HomeScreen.tsx` | `lib/features/home/screens/home_screen.dart` | todo |
| 37 | `features/discovery/screens/SearchScreen.tsx` | `lib/features/search/screens/search_screen.dart` | todo |
| 38 | `features/discovery/screens/CategoriesScreen.tsx` | `lib/features/catalog/screens/categories_screen.dart` | todo |
| 39 | `features/discovery/screens/OffersScreen.tsx` | `lib/features/offers/screens/offers_screen.dart` | todo |
| 40 | `features/discovery/screens/FavoritesScreen.tsx` | `lib/features/favorites/screens/favorites_screen.dart` | todo |
| 41 | `features/discovery/screens/ProfileExperience.tsx` | `lib/features/profile/screens/profile_screen.dart` | todo |
| 42 | `features/discovery/screens/RewardsScreen.tsx` | — | dropped(reason: no route in RN) |
| 43 | `features/ordering/screens/FoodDetailsScreen.tsx` | `lib/features/food/screens/food_details_screen.dart` | todo |
| 44 | `features/ordering/screens/CustomizationScreen.tsx` | `lib/features/food/screens/customize_screen.dart` | todo |
| 45 | `features/ordering/screens/CartScreen.tsx` | `lib/features/cart/screens/cart_screen.dart` | todo |
| 46 | `features/ordering/screens/EmptyCartScreen.tsx` | `lib/features/cart/screens/empty_cart_screen.dart` | todo |
| 47 | `features/ordering/screens/AddedToCartScreen.tsx` | — | dropped(reason: no route in RN) |
| 48 | `features/ordering/screens/CheckoutScreens.tsx` | multiple files under `lib/features/checkout/screens/` | todo |
| 49 | `features/orders/OrdersExperience.tsx` | `lib/features/orders/screens/orders_screen.dart` | todo |
| 50 | `features/discovery/components/BottomNavigation.tsx` | `lib/shared/widgets/app_bottom_nav.dart` | todo |
| 51 | `features/discovery/components/FoodListItem.tsx` | `lib/shared/widgets/food_card.dart` | todo |
| 52 | `features/ordering/components/CartItemRow.tsx` | `lib/shared/widgets/cart_item_row.dart` | todo |
| 53 | `features/ordering/components/QuantityStepper.tsx` | `lib/shared/widgets/quantity_stepper.dart` | todo |
| 54 | `features/ordering/components/OrderHeader.tsx` | `lib/shared/widgets/order_header.dart` | todo |
| 55 | `components/ui/Button.tsx` | `lib/shared/widgets/app_button.dart` | todo |
| 56 | `components/ui/ScreenHeader.tsx` | `lib/shared/widgets/screen_header.dart` | todo |
| 57 | `components/ui/Chip.tsx` | `lib/shared/widgets/app_chip.dart` | todo |
| 58 | `components/ui/ConfirmDialog.tsx` | `lib/shared/widgets/confirm_dialog.dart` | todo |
| 59 | `components/ui/RouteState.tsx` | `lib/shared/widgets/route_loading.dart`, `route_not_found.dart` | todo |
| 60 | `components/brand/BrandMark.tsx` | `lib/shared/widgets/brand_mark.dart` | todo |
| 61 | `components/ui/Toast.tsx` | `lib/shared/widgets/app_snack_bar.dart` | todo |
| 62 | `state/AppState.tsx` | `lib/state/app_state.dart`, `app_state_notifier.dart`, `providers.dart` | todo |
| 63 | `services/catalog.service.ts` | `lib/data/repositories/catalog_repository.dart`, `lib/data/mock/catalog_repository_mock.dart` | todo |
| 64 | `services/auth.service.ts` | `lib/data/repositories/auth_repository.dart`, `lib/data/mock/auth_repository_mock.dart` | todo |
| 65 | `services/orders.service.ts` | `lib/data/repositories/order_repository.dart`, `lib/data/mock/order_repository_mock.dart` | todo |
| 66 | `services/address.service.ts` | `lib/data/repositories/address_repository.dart`, `lib/data/mock/address_repository_mock.dart` | todo |
| 67 | `hooks/useCatalog.ts` | `lib/features/catalog/providers/catalog_provider.dart` | todo |
| 68 | `hooks/useOrders.ts` | `lib/features/orders/providers/orders_provider.dart` | todo |
| 69 | `features/discovery/data/mockCatalog.ts` | `lib/data/mock/mock_data.dart` | todo |
| 70 | `features/ordering/types/ordering.ts` | `lib/data/models/cart_item.dart`, `delivery_address.dart`, `order.dart` | todo |
| 71 | `types/onboarding.ts` | `lib/data/models/registration_draft.dart` | todo |
| 72 | `constants/theme.ts` | `lib/core/theme/app_tokens.dart`, `app_theme.dart` | todo |
| 73 | `app.json` | `pubspec.yaml`, `android/app/src/main/AndroidManifest.xml`, `ios/Runner/Info.plist` | todo |
| 74 | `source_assets/p_*.png` | `assets/images/` (design refs only, not shipped) | todo |
