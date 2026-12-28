# Project Architecture Overview

The app is now organised around Expo Router routes in `app/`, with existing visual screen components retained under `features/`. `state/AppState.tsx` owns the persisted session, cart, and favorite IDs. It hydrates from AsyncStorage before routes render.

## Routing & Navigation Deep Dive

```text
app/
Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ index.tsx                         redirects after persisted-state hydration
Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ (onboarding)/                     unauthenticated Stack
Ã¢â€â€š   Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ splash.tsx Ã¢â€ â€™ login.tsx Ã¢â€ â€™ otp.tsx Ã¢â€ â€™ profile.tsx
Ã¢â€â€š   Ã¢â€â€Ã¢â€â‚¬Ã¢â€â‚¬ location.tsx Ã¢â€ â€™ notifications.tsx
Ã¢â€â€Ã¢â€â‚¬Ã¢â€â‚¬ (app)/                            authenticated Stack guard
    Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ (tabs)/_layout.tsx            Expo Router Tabs with BottomNavigation
    Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ (tabs)/home.tsx, search.tsx, categories.tsx
    Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ (tabs)/cart.tsx, orders.tsx, offers.tsx, profile.tsx
    Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ (tabs)/favorites.tsx
    Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ menu/[itemId].tsx                 dynamic food-detail route
    Ã¢â€â€Ã¢â€â‚¬Ã¢â€â‚¬ menu/[itemId]/customize.tsx and checkout routes
```

`app/(onboarding)/_layout.tsx` redirects a restored session to `/(app)/(tabs)/home`;
 `app/(app)/_layout.tsx` redirects missing sessions to `/(onboarding)/login`. Route transitions use `router.push`, `router.replace`, and `router.back`, so native back gestures preserve stack history.

## Component & Screen Conventions

Keep the UI in `features/<domain>/screens/` and its `StyleSheet.create` declarations unchanged. Route files are focused adapters: they obtain params with `useLocalSearchParams`, read global state with `useAppState`, and pass only UI-level callbacks into the existing screen component. Cross-feature state must not be prop-drilled.

For example, `app/(app)/menu/[itemId].tsx` resolves `itemId` and sends the selected item to `FoodDetailsScreen`; `app/(app)/menu/[itemId]/customize.tsx` commits the item to the persisted cart.

## Data Flow Example

1. `app/(onboarding)/login.tsx` calls `authService.sendOtp`.
2. `otp.tsx` verifies through `authService.verifyOtp`; profile and permissions advance through real stack routes.
3. `notifications.tsx` calls `setSession`, which AsyncStorage persists and the app guard admits `/(app)`.
4. `app/(app)/(tabs)/home.tsx` consumes `useCatalog()`; that hook calls `services/catalog.service.ts`.
5. Menu detail receives its identifier through `/menu/[itemId]`; customization updates `state/AppState.tsx` rather than a parent flow.
6. `app/(app)/(tabs)/cart.tsx` reads the persisted cart and routes into checkout.

## How to Extend

Add a screen by creating an `app/` route adapter and preserving the visual component in its feature folder. For a data-backed screen, first add an async method to `services/<domain>.service.ts`, then add a `hooks/use<Domain>.ts` hook that exposes `loading`, `error`, `empty`, and `data`. For global values, add a typed action to `state/AppState.tsx`; keep form and animation state local.

## Migration Notes

The former `OnboardingFlow`, `DiscoveryExperience`, and `OrderingFlow` local screen switches have been replaced at the app entry points by protected Expo Router stacks, tabs, params, and persisted state. Cart and orders tabs are active in the real tab navigator. AsyncStorage now restores session/cart/favorites after restart. Catalog, addresses, and orders are being accessed through mock service boundaries so replacing transport does not require UI rewrites.