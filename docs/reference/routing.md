# Routing reference

This application uses Expo Router's file-based routing. Route groups (`(app)`,
`(onboarding)`, and `(tabs)`) organise navigation but are **not** part of the
public URL. The paths in the **Access path** column are the paths to use for a
deep link or `router.push` call; the **Internal route** column shows the form
currently used by the app where it differs.

## Entry and access rules

| Access path | Route file | Behaviour |
| --- | --- | --- |
| `/` | `app/index.tsx` | Waits for persisted state, then redirects to `/home` for a signed-in user or `/splash` for a signed-out user. |
| All app routes | `app/_layout.tsx` | Wraps every screen in `AppStateProvider`; headers are hidden. |
| `/splash` through `/notifications` | `app/(onboarding)/_layout.tsx` | Unauthenticated stack. A signed-in user is redirected to `/home`. |
| `/home` through `/ordering/*` | `app/(app)/_layout.tsx` | Authenticated stack. A signed-out user is redirected to `/login`. |

## Onboarding routes

| Access path | Internal route | Route adapter | Screen component | Required parameters | Main transition |
| --- | --- | --- | --- | --- | --- |
| `/splash` | `/(onboarding)/splash` | `app/(onboarding)/splash.tsx` | `SplashScreen` | Ã¢â‚¬â€ | Automatically replaces to `/login` after 2.3 seconds. |
| `/login` | `/(onboarding)/login` | `app/(onboarding)/login.tsx` | `LoginScreen` | Ã¢â‚¬â€ | Valid 10-digit number continues to `/otp?phone=<number>`. |
| `/otp` | `/(onboarding)/otp` | `app/(onboarding)/otp.tsx` | `OtpScreen` | `phone` | Valid 6-digit OTP continues to `/profile?phone=<number>`. |
| `/profile` | `/(onboarding)/profile` | `app/(onboarding)/profile.tsx` | `ProfileScreen` | `phone` | Valid profile continues to `/location` with `phone`, `name`, and `email`. |
| `/location` | `/(onboarding)/location` | `app/(onboarding)/location.tsx` | `PermissionScreen` (`location`) | `phone`, `name`, `email` | Allow or Skip replaces to `/notifications`. |
| `/notifications` | `/(onboarding)/notifications` | `app/(onboarding)/notifications.tsx` | `PermissionScreen` (`notifications`) | `phone`, `name`, `email` | Allow or Skip saves the session and replaces to `/home`. |

## Authenticated tab routes

The tab layout is `app/(app)/(tabs)/_layout.tsx`. The visible bottom navigation
currently exposes Home, Search, Categories, Offers, and Profile. Cart, Orders,
and Favorites are valid routes but are intentionally hidden from that bar.

| Access path | Internal route | Route adapter | Screen component | Parameters / notes |
| --- | --- | --- | --- | --- |
| `/home` | `/(app)/(tabs)/home` | `app/(app)/(tabs)/home.tsx` | `HomeScreen` | Opens search, categories, a menu item, or cart. Shows a loader while catalog data is unavailable. |
| `/search?q=` | `/(app)/(tabs)/search` | `app/(app)/(tabs)/search.tsx` | `SearchScreen` | Query is shareable route state. Selecting an item opens `/menu/:itemId`. |
| `/categories/:categoryId` | `/(app)/categories/[categoryId]` | `app/(app)/categories/[categoryId].tsx` | `CategoriesScreen` | Category resource route; invalid IDs display a not-found state. |
| `/cart` | `/(app)/(tabs)/cart` | `app/(app)/(tabs)/cart.tsx` | `CartScreen` or `EmptyCartScreen` | Displays `EmptyCartScreen` when the persisted cart has no items. Checkout opens `/checkout/address`. |
| `/orders` | `/(app)/(tabs)/orders` | `app/(app)/(tabs)/orders.tsx` | `OrdersExperience` | Reorder actions add items to the persisted cart. |
| `/offers` | `/(app)/(tabs)/offers` | `app/(app)/(tabs)/offers.tsx` | `OffersScreen` | Selecting a code shows an alert, then opens `/cart`. |
| `/profile` | `/(app)/(tabs)/profile` | `app/(app)/(tabs)/profile.tsx` | `ProfileExperience` | Favorites opens `/favorites`; logout replaces to `/login`. |
| `/favorites` | `/(app)/(tabs)/favorites` | `app/(app)/(tabs)/favorites.tsx` | `FavoritesScreen` | Item selection opens `/menu/:itemId`; favorites persist in app state. |

## Menu and checkout routes

| Access path | Route adapter | Parameters / notes |
| --- | --- | --- |
| `/menu/:itemId` | `app/(app)/menu/[itemId].tsx` | Validates `itemId` against the catalog and shows a not-found state for unavailable items. |
| `/menu/:itemId/customize` | `app/(app)/menu/[itemId]/customize.tsx` | Customisation is nested under its menu item. |
| `/cart` | `app/(app)/(tabs)/cart.tsx` | Checkout opens `/checkout/address`; coupon selection opens `/checkout/coupon`. |
| `/checkout/address` | `app/(app)/checkout/address.tsx` | Select an address or open `/checkout/address/new`. |
| `/checkout/address/new` | `app/(app)/checkout/address/new.tsx` | Saves then continues to payment. |
| `/checkout/payment` | `app/(app)/checkout/payment.tsx` | Creates a persisted mock order ID before navigating to confirmation. |
| `/checkout/coupon` | `app/(app)/checkout/coupon.tsx` | Coupon selection belongs to the checkout flow. |
| `/orders/:orderId/confirmation` | `app/(app)/orders/[orderId]/confirmation.tsx` | Resolves the persisted order and shows not-found for an unknown order. |
| `/orders/:orderId/tracking` | `app/(app)/orders/[orderId]/tracking.tsx` | Tracking is scoped to an order ID. |
| `/orders/:orderId/live-tracking` | `app/(app)/orders/[orderId]/live-tracking.tsx` | Correctly spelled, order-scoped live tracking route. |

The legacy `/ordering/*` adapters remain as temporary redirects. Old confirmation and tracking links without an order ID redirect to `/orders` because they cannot safely identify a resource.
## Reusable components

Components do not have their own routes; screens access them by importing them.
Use the listed import path when composing a new route or screen.

| Component | Import path | Used for |
| --- | --- | --- |
| `PrimaryButton` | `@/components/ui/PrimaryButton` | Primary form and action buttons, including loading and disabled states. |
| `BrandMark` | `@/components/brand/BrandMark` | Restaurant logo mark. |
| `BottomNavigation` | `@/features/discovery/components/BottomNavigation` | Custom tab bar for authenticated tab routes. |
| `FoodListItem` | `@/features/discovery/components/FoodListItem` | Menu list rows, add-item action, and favorite action. |
| `OrderHeader` | `@/features/ordering/components/OrderHeader` | Ordering-screen header with back and optional right action. |
| `CartItemRow` | `@/features/ordering/components/CartItemRow` | Cart line item, quantity, and remove actions. |
| `QuantityStepper` | `@/features/ordering/components/QuantityStepper` | Reusable item quantity control. |

## Screen components without a route adapter

These exported screen components are available for reuse but are not currently
rendered by an `app/` route file: `OnboardingCompleteScreen`,
`AddedToCartScreen`, and `RewardsScreen`.

## Adding a route

Create an adapter in `app/` that reads route parameters and app state, then
renders a presentational component from `features/`. For example, a new
authenticated route at `app/(app)/rewards.tsx` would be available publicly as
`/rewards` and should be protected automatically by the `(app)` layout.
