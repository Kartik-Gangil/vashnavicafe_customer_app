# MIGRATION_INSTRUCTIONS.md

## Expo / React Native → Flutter · Vaishnavi Café & Restaurant · Customer App

**Audience:** Codex (an autonomous coding agent). Read this whole file before writing any code.
**Goal:** Produce a Flutter app that reproduces the existing React Native (Expo Router) customer app, applies the finalized product decisions in §3, runs on Android and iOS without errors, and has a responsive UI that follows `docs/design.md` (Flutter v0.2).
**Place this file at the repo root of the new Flutter repo.** Suggested prompt: _"Read MIGRATION_INSTRUCTIONS.md fully, then execute Phase 0 to Phase 8 in order. Do not skip a gate."_

---

## 0. Working rules (apply to every phase)

1. **Phases are sequential. Each phase ends with a gate.** Do not start the next phase until every gate command passes. If a gate fails, fix it in the same phase.
2. **Never invent features.** Implement only: (A) parity with the React Native app, and (B) the decisions in §3. Anything else is out of scope (§3.3), even if it looks useful.
3. **When something is ambiguous, do not stop.** Take the documented default in this file, record it in `docs/migration/ASSUMPTIONS.md` (one line: what, why, file), and continue. Stop and report **only** for blockers: the reference repo is missing, the Flutter SDK is missing, or a gate cannot pass after 3 honest attempts.
4. **Read the React Native source yourself.** This file describes the app from its documentation only. Where this file says "inspect", the source code is the truth for parity (copy, labels, mock data, flows), unless a §3 decision overrides it. Log every override in `docs/migration/DEVIATIONS.md` (RN behaviour → Flutter behaviour → decision ID).
5. **Commit after each phase** with message `phase-N: <summary>`. Keep commits buildable.
6. **Keep `docs/migration/MIGRATION_LOG.md` current**: a table of every RN file (screen, component, hook, service, state file, asset) → Flutter file → status (`todo | done | dropped(reason)`). Phase 8 must show zero `todo`.
7. **Text encoding:** all files UTF-8, no BOM. The RN docs contain corrupted characters (e.g. `â€”`, `Ã¢â€`). **Never copy those.** Use a real em dash or a hyphen. The rupee sign is `₹`.
8. **No secrets, no API keys, no Firebase, no Google Maps SDK** in this migration. Everything is mock-backed behind interfaces (§6).
9. Use the **latest stable Flutter and Dart** available in the environment. Use `flutter pub add` to add packages (do not hand-write version numbers from memory). Prefer null-safe, Dart 3 features (sealed classes, records, switch expressions).

---

## 1. Inputs and repository layout

The user provides these before you start:

```
<new-flutter-repo>/
├─ MIGRATION_INSTRUCTIONS.md          (this file)
├─ reference/rn-app/                  READ-ONLY copy of the Expo/React Native repo
└─ docs/
   ├─ design.md                       Flutter design.md v0.2  (AUTHORITATIVE for UI)
   ├─ reference/
   │   ├─ ARCHITECTURE.md
   │   ├─ routing.md
   │   ├─ route-migration-approach.md
   │   └─ improvements.md
   └─ srs/ (optional)                 SRS-00.md, SRS-01.md exports, if provided
```

**Preconditions check (do first):**

- If `reference/rn-app/` does not exist or has no `app/` folder → **stop and report**.
- If `docs/design.md` begins with "React Native" (the old v0.1) → it is stale. Do not follow it. Use the Flutter rules in §7 of this file and tell the user the file must be replaced.
- If `docs/srs/` is missing, continue. §3 of this file is self-contained.

Never modify `reference/`. Exclude it from analysis (§Phase 1).

---

## 2. What the existing app is (from its docs; verify in source)

- **Stack:** Expo Router, TypeScript. Routes live in `app/` as thin adapters; presentational screens live in `features/<domain>/screens/`; shared components in `components/`.
- **Global state:** `state/AppState.tsx` (`AppStateProvider`, `useAppState`). It holds the persisted **session**, **cart**, **favorite IDs** and the **most recent mock order**, plus an in-memory-only **`registrationDraft`** (phone, name, email) used across the onboarding steps. State hydrates from AsyncStorage before any route renders.
- **Data:** mock services behind `services/*.service.ts` (`auth`, `catalog`, addresses, orders) and hooks `use<Domain>()` exposing `loading`, `error`, `empty`, `data` (e.g. `useCatalog()`).
- **Guards:** `app/index.tsx` waits for hydration, then redirects to `/home` (signed in) or `/splash` (signed out). `(onboarding)` layout redirects signed-in users to `/home`; `(app)` layout redirects signed-out users to `/login`.
- **Route groups** `(app)`, `(tabs)`, `(onboarding)` are file-organisation only and are not in public URLs.
- **Components named in docs:** `PrimaryButton`, `BrandMark`, `BottomNavigation`, `FoodListItem`, `OrderHeader`, `CartItemRow`, `QuantityStepper`. Screens named: `SplashScreen`, `LoginScreen`, `OtpScreen`, `ProfileScreen` (onboarding), `PermissionScreen` (location/notifications), `HomeScreen`, `SearchScreen`, `CategoriesScreen`, `CartScreen`, `EmptyCartScreen`, `OrdersExperience`, `OffersScreen`, `ProfileExperience`, `FavoritesScreen`, `FoodDetailsScreen`, plus customize, coupon, address list, add address, payment, confirmation, track order and live tracking screens. `OnboardingCompleteScreen`, `AddedToCartScreen`, `RewardsScreen` exist but have no route today.

**Documentation conflicts already found, and how to resolve them:**

| Conflict                                                                                                                              | Resolution                                                                                                                      |
| ------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------- |
| `routing.md` says the bottom bar is Home, Search, Categories, Offers, Profile; `ARCHITECTURE.md` says Cart and Orders tabs are active | **Decision D-02 (§3.2) overrides both**: tabs are Home, Search, Cart, Orders.                                                   |
| `routing.md` still shows `phone/name/email` as onboarding query params                                                                | Outdated. `route-migration-approach.md` is newer: use the in-memory `registrationDraft`. **Never put onboarding data in URLs.** |
| Two routes both map to the public path `/profile` (onboarding profile form and the Profile tab)                                       | **Rename the onboarding form to `/register`.** Profile screen stays `/profile`. Log in DEVIATIONS.                              |
| Onboarding permission routes are `/location` and `/notifications`; a future notifications inbox would collide with `/notifications`   | Use `/permissions/location` and `/permissions/notifications`. Log in DEVIATIONS.                                                |
| Legacy `/ordering/*` redirect adapters exist for old deep links                                                                       | **Do not port them.** The Flutter app is a fresh install. Log as `dropped`.                                                     |
| Uploaded `design.md` is the old React Native v0.1                                                                                     | Use Flutter v0.2 (`docs/design.md` after replacement).                                                                          |

---

## 3. Scope

### 3.1 A: Parity (must match the RN app)

Every screen, route, flow, label, mock data set, validation and state behaviour present in the RN source, except where §3.2 overrides it. Parity includes persistence across restart (session, cart, favorites, last order) and the not-found / loading route states.

### 3.2 B: Finalized decisions (override RN where they differ)

Apply each decision **only on screens that exist in the RN app**, plus the new entry points explicitly named. Use mock-backed values from a single `AppConfig` (§6.4), never literals in widgets.

| ID   | Decision                                                                                                                                                                                                                                                                                                                                                                                 |
| ---- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| D-01 | **OTP is 6 digits.** Resend countdown 30 s; resend enabled only at 0. Wrong OTP: inline error "Incorrect OTP", clear boxes, refocus the first box. Mobile number: 10 digits, first digit 6 to 9, fixed `+91`.                                                                                                                                                                            |
| D-02 | **Bottom tabs (4): Home, Search, Cart, Orders.** Profile opens from a **top-right avatar** on Home and Orders headers. Categories and Offers are reached from Home (sections plus "View All"). Favorites opens from Profile. Cart tab shows a count badge (`9+` max).                                                                                                                    |
| D-03 | **Login is mobile OTP only.** Hide Google and Apple buttons if present in RN.                                                                                                                                                                                                                                                                                                            |
| D-04 | **Payment methods: UPI, Card, Cash on Delivery.** Remove wallets and Pay Later if present in RN. Pay button shows the amount (`Pay ₹210`, `Place Order` for COD).                                                                                                                                                                                                                        |
| D-05 | **Order status stages (7) plus Cancelled:** Placed → Accepted → Preparing → Ready → Rider Assigned → Out for Delivery → Delivered. Model as an enum. Tracking shows all stages as status cards.                                                                                                                                                                                          |
| D-06 | **Fees:** packaging ₹10; delivery ₹40, free when item total ≥ ₹299 (checked on the item total **before** discounts). Values come from `AppConfig`.                                                                                                                                                                                                                                       |
| D-07 | **Bill lines:** Item Total, Packaging Fee, Delivery Fee (struck through with FREE when waived), Discount, Coin Discount, GST, To Pay. Cart has a **Special Instructions** field (max 200 chars with counter). GST uses `AppConfig.gstPercent`: reuse the RN value if the RN mock has one, otherwise default 5 and mark `// TODO(OQ-2): GST rate not confirmed`.                          |
| D-08 | **Home** shows, in addition to RN sections: **Today's Special** and **Reorder** (last delivered orders, max 3). Each is hidden when it has no data.                                                                                                                                                                                                                                      |
| D-09 | **Menu content:** the mock catalog must use the café menu (momos, cheela, pav bhaji, drinks, combos, sides, desserts). If the RN mock already does, keep it. If it contains placeholder items (pizza, burger), replace them with café items and log it.                                                                                                                                  |
| D-10 | **Design tokens** are the ones in `docs/design.md` (§2). They replace any different values in the RN theme (log differences).                                                                                                                                                                                                                                                            |
| D-11 | **Coins** (only if the RN app has a coins UI in cart or rewards): 1 coin per full ₹10 paid, 1 coin = ₹1, minimum 20 coins per redemption, never exceeding the balance or the payable amount. If RN has no coins UI in a routed screen, do not build it.                                                                                                                                  |
| D-12 | **Cancel rule:** the customer can cancel only before the order reaches Preparing. After that the button is replaced by "Contact Support" (which may be a stub that shows a message).                                                                                                                                                                                                     |
| D-13 | **Restaurant closed:** `AppConfig.isOpen` (default true) and `opensAt`. When false, Home shows a "We're Closed" banner with the reopening time and checkout is disabled with the same message.                                                                                                                                                                                           |
| D-14 | **Coupons:** one coupon per order; coupon and coins may be combined. A second coupon replaces the first; the active coupon can be removed.                                                                                                                                                                                                                                               |
| D-15 | **Session rules:** the session (token and basic profile) is stored in secure storage and survives restart. Registration requires Full Name (2 to 50 chars: letters, spaces, `.`, `'`, `-`); email optional (valid format); DOB optional (DD/MM/YYYY, not in the future). Location and notification permission screens are skippable and shown once per install after first registration. |
| D-16 | **Formatting:** `₹` with Indian grouping (`NumberFormat.currency(locale: 'en_IN', symbol: '₹')`), dates `DD/MM/YYYY`, time 12-hour, English only. **All user-visible strings live in one place** (`lib/core/strings/app_strings.dart`), none hardcoded in widgets.                                                                                                                       |

### 3.3 C: Out of scope (do NOT build)

Google/Apple login, wallets, Pay Later, scheduled orders, dark theme, other languages, rider chat, voice search, tipping, group orders, subscriptions, table reservations, referral/loyalty tiers, multi-restaurant, guest browsing, phone-number change, account deletion, support chat backend, notification inbox screen, real maps SDK, push (FCM), analytics, remote config, force-update, deep-link-after-login, double-back-to-exit, search filters/sort beyond what RN has, address serviceability, minimum order value, profile photo upload.
These belong to later work. **Structure the code so they can be added, but do not add them.**

---

## 4. Public route map

Paths are the public contract. Keep them exactly as listed (including the renames in §2).

**Onboarding (signed-out only)**

| Path                         | Screen                                         | Notes                                                                                |
| ---------------------------- | ---------------------------------------------- | ------------------------------------------------------------------------------------ |
| `/`                          | Bootstrap                                      | Shows brand loader until hydration completes, then redirects.                        |
| `/splash`                    | SplashScreen                                   | Auto `go('/login')` after 2.3 s (keep RN timing).                                    |
| `/login`                     | LoginScreen                                    | Valid number → `/otp` (phone stored in `registrationDraft`).                         |
| `/otp`                       | OtpScreen                                      | Requires `registrationDraft.phone`, else redirect `/login`. Valid OTP → `/register`. |
| `/register`                  | RegisterScreen (RN onboarding `ProfileScreen`) | Requires draft phone. → `/permissions/location`.                                     |
| `/permissions/location`      | PermissionScreen(location)                     | Allow or Skip → `/permissions/notifications`.                                        |
| `/permissions/notifications` | PermissionScreen(notifications)                | Allow or Skip → save session, then `go('/home')`.                                    |

Each onboarding step redirects to `/login` when the draft it needs is missing. The draft is **in memory only**.

**Authenticated: tab shell (4 branches)**

| Path         | Screen                                                      |
| ------------ | ----------------------------------------------------------- |
| `/home`      | HomeScreen                                                  |
| `/search?q=` | SearchScreen (query is route state, see §6.5)               |
| `/cart`      | CartScreen, or EmptyCartScreen when the cart is empty       |
| `/orders`    | OrdersExperience (reorder adds items to the persisted cart) |

**Authenticated: pushed routes (full screen, no tab bar)**

| Path                             | Screen                                                               |
| -------------------------------- | -------------------------------------------------------------------- |
| `/profile`                       | ProfileExperience (opened from the avatar; logout → `/login`)        |
| `/favorites`                     | FavoritesScreen                                                      |
| `/offers`                        | OffersScreen (selecting a code → apply and open `/cart`)             |
| `/categories`                    | CategoriesScreen (all categories)                                    |
| `/categories/:categoryId`        | Category listing; invalid ID → RouteNotFound                         |
| `/menu/:itemId`                  | FoodDetailsScreen; invalid ID → RouteNotFound                        |
| `/menu/:itemId/customize`        | Customization (bottom sheet or full route as in RN); commits to cart |
| `/checkout/address`              | Address list                                                         |
| `/checkout/address/new`          | Add address, saves then continues to payment                         |
| `/checkout/payment`              | Payment; creates the order, then `replace` with confirmation         |
| `/checkout/coupon`               | Coupon selection                                                     |
| `/orders/:orderId/confirmation`  | Confirmation; invalid/unknown order → RouteNotFound                  |
| `/orders/:orderId/tracking`      | Tracking (status cards)                                              |
| `/orders/:orderId/live-tracking` | Live tracking (mock map)                                             |

**Guards (go_router `redirect`, driven by a `refreshListenable` tied to app state):**

1. Not hydrated → force `/`.
2. Hydrated, signed in, location is an onboarding path (or `/`) → `/home`.
3. Hydrated, signed out, location is an authenticated path → `/login`.
4. Unknown path → `errorBuilder` shows `RouteNotFound` with a "Go Home" action.

**Behaviour mapping:** `router.push` → `context.push`; `router.replace` → `context.replace` (or `go` when the stack should reset); `router.back` → `context.pop`; `useLocalSearchParams` → `state.pathParameters` / `state.uri.queryParameters`; `router.setParams` → `context.replace` with the updated URI (do not grow the back stack for each keystroke).

---

## 5. Phases

### Phase 0: Inventory (no Flutter code yet)

Read `reference/rn-app` fully. Produce, under `docs/migration/`:

1. `INVENTORY.md` with sections: **Routes** (file → public path → params), **Screens** (component → props → local state → navigation calls), **Components**, **State** (every field and every action in `AppState.tsx` with types), **Services and hooks** (method signatures and returned mock data shape), **Mock data** (catalog, categories, offers/coupons, addresses, orders, payments), **Assets** (images, fonts, icons, Lottie), **Icon library used**, **Animations used**, **Native/Expo modules used** (location, notifications, haptics, linking, etc.), **`app.json`/`app.config` values** (app name, slug, scheme, android.package, ios.bundleIdentifier, icon, splash colour, orientation, permissions strings).
2. `MIGRATION_LOG.md` seeded with one row per RN file.
3. `ASSUMPTIONS.md` and `DEVIATIONS.md` (empty headers).

**Gate:** every route in §4 is matched to an RN file or marked `new`; every RN route is matched or marked `dropped(reason)`.

### Phase 1: Scaffold and configuration

1. `flutter create` in the repo root. Use the **same application ID / bundle ID and app name** found in `app.json` (if absent, use `com.vaishnavi.cafe` and "Vaishnavi Café"; log it).
2. Add dependencies with `flutter pub add` (add only what the inventory needs; latest stable):
   - Core: `flutter_riverpod`, `go_router`, `intl`, `uuid`
   - Storage: `shared_preferences`, `flutter_secure_storage`
   - UI: `cached_network_image` (only if RN loads remote images), `shimmer`, `lottie` (only if RN uses Lottie), `flutter_svg` (only if RN uses SVG)
   - Device: `permission_handler`, `geolocator` (only if RN uses real location), `url_launcher`, `image_picker` (only if RN uses it)
   - Dev: `flutter_lints`, `mocktail`, `flutter_native_splash`, `flutter_launcher_icons`
   - Optional codegen: `freezed`, `freezed_annotation`, `json_serializable`, `build_runner`. If codegen causes trouble, hand-write the models. Do not let it block a phase.
3. Platform config: Android `minSdk 26`; iOS deployment target 15.0; portrait lock on phones (§7.9); location and notification permission strings in `AndroidManifest.xml` and `Info.plist` (copy wording from the RN config if present); app icon and native splash from the RN assets (brand colour `#FF6A00`).
4. `analysis_options.yaml`: include `flutter_lints`, enable `prefer_const_constructors`, `prefer_const_literals_to_create_immutables`, `avoid_print`, `unawaited_futures`, `always_use_package_imports`; `analyzer.exclude: [reference/**, build/**]`.
5. Folder structure (create the empty skeleton):

```
lib/
  main.dart
  app.dart
  core/
    theme/        app_tokens.dart  app_theme.dart
    responsive/   responsive.dart
    strings/      app_strings.dart
    config/       app_config.dart
    money/        money.dart
    routing/      app_router.dart  route_guards.dart  route_paths.dart
    storage/      storage_service.dart
    view_state.dart
  shared/
    widgets/      (AppScaffold, AppButton, ... see §7.4)
  data/
    models/       (domain models)
    repositories/ (interfaces)
    mock/         (mock implementations + mock data)
  state/          app_state.dart  app_state_notifier.dart  providers.dart
  features/
    onboarding/  home/  search/  catalog/  offers/  favorites/
    food/  cart/  checkout/  orders/  profile/
      screens/  widgets/  providers/
test/
  unit/  widget/  golden/
```

**Gate:** `flutter pub get`, `dart format --set-exit-if-changed .`, `flutter analyze` (zero issues), `flutter run` shows a blank branded screen on an Android emulator or iOS simulator (if neither is available, `flutter build apk --debug` must succeed).

### Phase 2: Design system and responsive foundation

Implement from `docs/design.md` (Flutter v0.2), do not re-design:

1. `app_tokens.dart`, `app_theme.dart`, `responsive.dart` exactly as in design.md §3 (colors, spacing, radius, typography, `SizeClass`, `ContentFrame`, `categoryColumns`, text-scale clamp in `MaterialApp.router.builder`). Bundle the Inter font in `assets/fonts` (use the RN font files if the app already bundles Inter; otherwise download Inter once and commit; **do not** use runtime Google Fonts fetching).
2. Shared widgets (names fixed): `AppScaffold`, `AppButton` (primary, outline, loading, disabled), `AppTextField`, `PhoneField`, `OtpField`, `QuantityStepper`, `AppChip`, `AppSegmentedControl`, `FoodCard`, `CouponCard`, `CoinBadge`, `StatusChip`, `OrderStatusCard`, `AppBottomSheet`, `EmptyState`, `ErrorState`, `SkeletonBox`, `AppSnackBar`, `ConfirmDialog`, `RouteLoading`, `RouteNotFound`, `BrandMark`, `AppBottomNav` (custom 4-tab bar), `OrderHeader`, `CartItemRow`.
3. Map RN components → Flutter widgets one-to-one by name where they exist (`PrimaryButton`→`AppButton`, `BottomNavigation`→`AppBottomNav`, `FoodListItem`→`FoodCard`, etc.). Record it in the log.
4. Add a **widget gallery screen** at `lib/dev/gallery.dart` (debug-only route `/dev/gallery`, excluded in release) that shows every shared widget in all states. It is the target of the golden tests.

**Gate:** analyze clean; golden tests for each shared widget at widths 320, 390, 768 and text scale 1.0 and 1.3 pass (generate baselines with `flutter test --update-goldens` after you have visually checked them); no `RenderFlex overflowed` errors.

### Phase 3: Domain, data and state

1. **Models** (immutable): `MenuItem`, `Category`, `Coupon`, `Address`, `CartLine` (item, options, quantity, unit price), `Cart`, `Order`, `OrderItem`, `OrderStatus` (enum, D-05), `PaymentMethod` (enum: upi, card, cod), `Session`, `RegistrationDraft`. Port the fields from the RN TypeScript types.
2. **Money:** all amounts are integer **paise** in the domain (`Money`); convert RN rupee numbers at the mock-data boundary. Format only at the UI edge.

```dart
// lib/core/money/money.dart
import 'package:intl/intl.dart';

class Money implements Comparable<Money> {
  const Money(this.paise);
  factory Money.rupees(num rupees) => Money((rupees * 100).round());
  static const zero = Money(0);
  final int paise;

  Money operator +(Money o) => Money(paise + o.paise);
  Money operator -(Money o) => Money(paise - o.paise);
  Money operator *(int q) => Money(paise * q);
  bool operator >=(Money o) => paise >= o.paise;
  bool operator <(Money o) => paise < o.paise;

  @override
  int compareTo(Money o) => paise.compareTo(o.paise);
  @override
  bool operator ==(Object other) => other is Money && other.paise == paise;
  @override
  int get hashCode => paise.hashCode;

  String format() => NumberFormat.currency(
        locale: 'en_IN',
        symbol: '₹',
        decimalDigits: paise % 100 == 0 ? 0 : 2,
      ).format(paise / 100);
}
```

3. **Pricing** is one pure function with unit tests, used by Cart, Checkout and Payment (never compute totals in widgets):

```dart
// lib/features/cart/pricing.dart
class PricingConfig {
  const PricingConfig({
    required this.packagingFee,
    required this.deliveryFee,
    required this.freeDeliveryThreshold,
    required this.gstPercent,
  });
  final Money packagingFee;
  final Money deliveryFee;
  final Money freeDeliveryThreshold;
  final double gstPercent; // TODO(OQ-2): not confirmed
}

class Bill {
  const Bill({
    required this.itemTotal,
    required this.packaging,
    required this.delivery,
    required this.deliveryWaived,
    required this.couponDiscount,
    required this.coinDiscount,
    required this.gst,
    required this.toPay,
  });
  final Money itemTotal, packaging, delivery, couponDiscount, coinDiscount, gst, toPay;
  final bool deliveryWaived;
}

Bill computeBill({
  required Money itemTotal,
  required PricingConfig cfg,
  Money couponDiscount = Money.zero,
  Money coinDiscount = Money.zero,
}) {
  final waived = itemTotal >= cfg.freeDeliveryThreshold; // before discounts (D-06)
  final delivery = waived ? Money.zero : cfg.deliveryFee;
  final taxable = itemTotal - couponDiscount - coinDiscount;
  final gst = Money((taxable.paise * cfg.gstPercent / 100).round());
  final toPay = itemTotal + cfg.packagingFee + delivery + gst - couponDiscount - coinDiscount;
  return Bill(
    itemTotal: itemTotal,
    packaging: cfg.packagingFee,
    delivery: delivery,
    deliveryWaived: waived,
    couponDiscount: couponDiscount,
    coinDiscount: coinDiscount,
    gst: gst,
    toPay: toPay,
  );
}
```

If the RN source already has its own totals logic, **reproduce its numbers where it does not conflict with D-06/D-07**, and note any difference. Unit tests must cover: ₹298 (delivery ₹40) vs ₹299 (free); coupon only; coins only; both; `toPay` never negative.

4. **Repositories** (interfaces in `data/repositories`, mock implementations in `data/mock`): `AuthRepository` (sendOtp, verifyOtp), `CatalogRepository` (home feed in **one call**, categories, items by category, item by id, search), `AddressRepository`, `OrderRepository` (createOrder with an idempotency key, getOrder, listOrders), `CouponRepository`. Port RN mock data and behaviour (including artificial delays and which OTP is accepted). Widgets never import `data/mock` directly; they use providers.
5. **App state** (`lib/state/`): port every field and action of `AppState.tsx` into an immutable `AppState` and a Riverpod `Notifier`. Required members: `hydrated`, `session`, `cart`, `favoriteIds`, `lastOrder`, `registrationDraft` (not persisted), actions `setSession`, `logout`, cart add/update-quantity/remove/clear, `toggleFavorite`, `createOrder`, draft setters. Keep the RN action names (camelCase Dart).
   - Persistence: `session` → `flutter_secure_storage` (JSON). `cart`, `favoriteIds`, `lastOrder` → `shared_preferences` (JSON string per key). Include a `schemaVersion` int; if decoding fails or the version is unknown, **reset that key and continue** (never crash on corrupt storage).
   - Hydrate once at startup; set `hydrated = true` when done. Persist on every change (debounce is not needed).
   - Cart behaviours: adding an item with identical options increases that line's quantity; quantity limits 1 to 10 per line (config); line total = (portion price + extras) × quantity.
6. **Hooks → providers.** Each RN `use<Domain>()` hook becomes a Riverpod provider returning `ViewState<T>`:

```dart
// lib/core/view_state.dart
sealed class ViewState<T> {
  const ViewState();
}
final class Loading<T> extends ViewState<T> {
  const Loading();
}
final class Data<T> extends ViewState<T> {
  const Data(this.value);
  final T value;
}
final class Empty<T> extends ViewState<T> {
  const Empty();
}
final class Failure<T> extends ViewState<T> {
  const Failure(this.message, {this.onRetry});
  final String message;
  final void Function()? onRetry;
}
```

Every data screen must render all four cases (design.md §9).

**Gate:** `flutter test test/unit` passes (Money, pricing, cart reducer behaviours, storage corruption recovery, redirect logic); analyze clean.

### Phase 4: Router, guards and tab shell

1. Create `route_paths.dart` with a constant for every path in §4 and typed helpers (`Paths.menuItem(id)`, `Paths.orderTracking(id)`). **No string literals for paths in screens.**
2. Build the router as a Riverpod provider. Use `StatefulShellRoute.indexedStack` with **4 branches** (home, search, cart, orders) and the custom `AppBottomNav`. Every pushed route uses the root navigator (`parentNavigatorKey: rootNavigatorKey`) so the tab bar is hidden on them. Skeleton:

```dart
final rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(appStateProvider, (_, __) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Paths.root,
    refreshListenable: refresh,
    redirect: (context, state) => guardRedirect(ref.read(appStateProvider), state.matchedLocation),
    errorBuilder: (context, state) => const RouteNotFound(),
    routes: [
      GoRoute(path: Paths.root, builder: (_, __) => const BootstrapScreen()),
      // onboarding routes ...
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: Paths.home, builder: (_, __) => const HomeRoute())]),
          StatefulShellBranch(routes: [GoRoute(path: Paths.search, builder: (_, s) => SearchRoute(q: s.uri.queryParameters['q']))]),
          StatefulShellBranch(routes: [GoRoute(path: Paths.cart, builder: (_, __) => const CartRoute())]),
          StatefulShellBranch(routes: [GoRoute(path: Paths.orders, builder: (_, __) => const OrdersRoute())]),
        ],
      ),
      // pushed routes with parentNavigatorKey: rootNavigatorKey ...
    ],
  );
});
```

3. Put the redirect logic in a **pure function** `guardRedirect(AppState, String location)` so it can be unit-tested (cases: not hydrated; signed in on `/login`; signed out on `/cart`; signed out on `/otp` without draft; unknown path).
4. Route adapters (`HomeRoute`, `MenuItemRoute`, ...) mirror the RN adapters: read params, validate (item ID against the catalog, category ID, order ID against persisted orders), render `RouteLoading` / `RouteNotFound` / the feature screen, and pass only UI callbacks and data down. **No HTTP, pricing or storage code in route adapters.**
5. `AppShell`: `Scaffold` with the 4-tab `AppBottomNav`; tab taps use `shell.goBranch(index, initialLocation: index == shell.currentIndex)`. Cart tab badge from the cart count.

**Gate:** router unit tests pass; running the app on a fresh install goes `/` → `/splash` → `/login`; with a stored session it goes straight to `/home`; every §4 path opens (use a temporary debug screen that lists links, remove before Phase 8).

### Phase 5: Screens (port in 5 batches; run the smoke flow after each)

For each screen: read the RN component and its `StyleSheet`; rebuild it with shared widgets and tokens (**not** pixel constants copied from `StyleSheet`); keep copy, order of elements, validation and navigation targets; add loading/empty/error states.

**Style conversion rule:** treat the RN layout as designed for a ~390 dp wide phone. Convert each style value to the nearest token (spacing, radius, type scale); if no token fits, use the closest token and log it in DEVIATIONS. Use flex, `AspectRatio`, `Wrap` and `ConstrainedBox` instead of fixed widths/heights. Never scale font sizes by screen width.

- **Batch A: Onboarding:** Bootstrap, Splash, Login, OTP, Register, Permissions (location, notifications). Apply D-01, D-03, D-15. Notifications screen saves the session then goes to `/home`.
- **Batch B: Discovery:** Home (with D-02 header: location, avatar; D-08 sections; D-13 closed banner), Search (debounce 300 ms, query sync), Categories, category listing, Offers, Favorites.
- **Batch C: Food and cart:** Food details, Customization (live total = (portion + extras) × quantity), Added-to-cart confirmation if RN has it, Cart / EmptyCart (D-06, D-07, D-14, D-11), Coupon.
- **Batch D: Checkout and orders:** Address list, Add address (validation: name 2 to 50, mobile 10 digits first 6 to 9, address 5 to 150, pincode exactly 6 digits), Payment (D-04), Confirmation, Tracking (D-05, D-12), Live tracking (mock map), Orders list with reorder.
- **Batch E: Profile:** Profile (coin card only if coins exist), Favorites entry, logout with `ConfirmDialog`; clears the session and goes to `/login`.

**Live tracking map:** reproduce what RN does (static/mock visual). Implement it behind a `LiveMapView` widget with an interface that a real map can replace later. Do not add a maps SDK.

**Search:** debounce user input (300 ms), search only with 2 or more characters; mirror the trimmed query into `?q=` using `context.replace` so the URL is restorable; keep results cached by `(query, page)` key.

**Order creation:** payment calls `OrderRepository.createOrder` with a fresh idempotency key (UUID) per checkout attempt; reuse the same key on retry of the same attempt. Navigate to confirmation **only after** the repository returns an order ID. Clear cart, coupon and coins on success; keep them on failure.

**Tracking updates:** if RN tracking is static, keep static data. Provide `AppConfig.mockProgressionEnabled` (default `false`) that, when true, advances the mock order status on a timer **only while a tracking screen is mounted** (use an `autoDispose` provider so it stops on leave).

**Gate (after each batch):** analyze clean; widget tests for the batch's screens (renders each ViewState; key interactions); manual smoke flow for the batch; no overflow exceptions at widths 320, 390, 768.

### Phase 6: Decision pass

Walk §3.2 line by line (D-01 to D-16). For each, add or confirm a test or a manual check, and tick it in `docs/migration/DECISIONS_CHECKLIST.md` (ID, file(s), test name, status). Fix anything missing. Verify nothing from §3.3 slipped in.

**Gate:** all D-items ticked; `flutter test` passes.

### Phase 7: Responsive hardening

1. For every screen add golden tests at widths 320, 360, 390, 412, 768, 1024 and text scale 1.0 and 1.3 (a loop in one test file per feature; keep baselines in `test/golden/goldens/`).
2. Fix every issue found: overflow, clipped text, tap targets under 44, unsafe-area collisions, content stretched edge to edge on tablets (must be capped at 640 via `ContentFrame`), grids not following the column table (design.md §5), keyboard covering the primary button.
3. Check on a real or emulated **tablet** (768×1024 and 1024×768) and a **small phone** (320×568).
4. Phones locked to portrait; tablets rotate.

**Gate:** all goldens pass; `flutter test` passes; zero `RenderFlex overflowed` or `RenderBox` exceptions in the logs of the full smoke flow at 320 and 768 widths.

### Phase 8: Final verification and documentation

1. Remove debug-only artifacts (link list, gallery from release).
2. Run: `dart format --set-exit-if-changed .`, `flutter analyze`, `flutter test`, `flutter build apk --release`, and (macOS) `flutter build ios --release --no-codesign`.
3. Run the **full smoke flow** and record the result in `docs/migration/SMOKE_RESULTS.md`:
   cold start → splash → login (invalid number blocked) → OTP (wrong OTP error, then correct) → register (name required) → location (skip) → notifications (skip) → home → search "momos" → item → customize → add to cart → cart (bill reconciles) → apply coupon → checkout address → add address → payment (each method) → confirmation → tracking → live tracking → orders → reorder → profile → favorites → logout → relaunch (login shown) → login again → relaunch (home shown, cart and favorites preserved).
4. **Persistence checks:** kill the app with items in the cart → cart restored; kill during onboarding → draft gone, user restarts at login; corrupt a storage value by hand → app still starts.
5. Write `README.md` (setup, run, test, structure, how to swap mock repositories for real API, how to add a route) and finish `MIGRATION_LOG.md`, `DEVIATIONS.md`, `ASSUMPTIONS.md`.

**Gate:** `MIGRATION_LOG.md` has zero `todo`; all commands above succeed; smoke results recorded.

---

## 6. Replacing the future backend (design rules, build now)

1. UI → providers → repository interfaces → mock implementation. **Only `data/mock` may change when the real API arrives.**
2. Add a `dio`-based `ApiClient` stub with interceptors for auth header, timeouts (15 s; 30 s for order and payment calls) and safe-GET retry (max 2). **Not wired to anything yet**; mocks stay active.
3. Cache keys mirror `improvements.md`: `home`, `search:{q}:{page}`, `category:{id}:{page}`, `menu-item:{id}`, `cart`, `addresses`, `order:{id}`. Use Riverpod `family` providers; after a mutation `ref.invalidate` only the affected keys.
4. `AppConfig` (single class, constants now, remote later): `packagingFee`, `deliveryFee`, `freeDeliveryThreshold`, `gstPercent`, `maxQtyPerLine`, `isOpen`, `opensAt`, `otpResendSeconds` (30), `mockProgressionEnabled`.
5. Route-level rules from `improvements.md`: validate IDs at the route boundary; resource routes show loading, error (with Retry) and not-found states; never pass onboarding data through URLs.

---

## 7. Responsive UI rules (authoritative summary; full detail in `docs/design.md`)

1. **Tokens only.** No `Color(0x…)`, raw `fontSize:` or raw spacing numbers outside `core/theme`. Add a CI check (a simple test that greps `lib/features` and `lib/shared` for these patterns).
2. **Size classes by width:** compact < 360, regular 360 to 599, large ≥ 600 (`MediaQuery.sizeOf`). Use `LayoutBuilder` when a widget's own box matters (bottom sheets).
3. **Cap content width** at 640 on large screens with `ContentFrame`; horizontal padding 16 (phones), 24 (tablets).
4. **Grids:** categories 2 / 3 / 4 to 5 columns; menu lists 1 / 1 / 2; favorites 1 / 1 / 2; coupons 1 / 1 / 2.
5. **Text scale** is clamped to 1.3 at the app root. No fixed heights on text containers; use `minHeight`.
6. **Safe areas** through `AppScaffold`; sticky bottom bars sit inside `SafeArea(top: false)`.
7. **Keyboard:** forms are scrollable, `resizeToAvoidBottomInset: true`, primary action reachable.
8. **Touch targets** at least 44 × 44 (Flutter default is 48; keep it).
9. **Orientation:** lock portrait when `shortestSide < 600` at startup; allow rotation on tablets.
10. **Images:** `AspectRatio` (hero 16:10, thumbnails 1:1), `BoxFit.cover`, `surface` placeholder, error widget (never an empty hole).
11. **Long lists** use `ListView.builder` / slivers. No `Column` in `SingleChildScrollView` for long data.
12. **Prices and buttons never wrap or clip** (`maxLines: 1`).
13. White text on `#FF6A00` only at 16 sp semibold or larger.

---

## 8. RN → Flutter mapping cheat sheet

| React Native / Expo                    | Flutter                                                                                              |
| -------------------------------------- | ---------------------------------------------------------------------------------------------------- |
| Expo Router file routes, route groups  | `go_router`, constants in `Paths`, groups are only folders                                           |
| `Tabs` + custom `BottomNavigation`     | `StatefulShellRoute.indexedStack` + `AppBottomNav`                                                   |
| `useLocalSearchParams`                 | `state.pathParameters` / `state.uri.queryParameters`                                                 |
| `router.push` / `replace` / `back`     | `context.push` / `context.replace` or `go` / `context.pop`                                           |
| `AppStateProvider`, `useAppState`      | Riverpod `Notifier` + `ref.watch(appStateProvider)`                                                  |
| AsyncStorage                           | `shared_preferences` (non-sensitive) and `flutter_secure_storage` (session)                          |
| `StyleSheet.create`                    | Widgets + tokens (`AppColors`, `AppSpacing`, `AppRadius`, theme text styles)                         |
| `View`, `Text`, `ScrollView`           | `Container`/`Padding`/`Column`/`Row`, `Text`, `SingleChildScrollView`                                |
| `FlatList`                             | `ListView.builder`, `SliverList`, `SliverGrid`                                                       |
| `TouchableOpacity`, `Pressable`        | `InkWell` / `AppButton` (min 44 tap area)                                                            |
| `Image` (local) / remote               | `Image.asset` / `CachedNetworkImage`                                                                 |
| `SafeAreaView`                         | `SafeArea` via `AppScaffold`                                                                         |
| `KeyboardAvoidingView`                 | `resizeToAvoidBottomInset` + scrollable body                                                         |
| `useWindowDimensions`                  | `MediaQuery.sizeOf(context)`                                                                         |
| `Animated`, `reanimated`               | Implicit animations (`AnimatedContainer`, `AnimatedSwitcher`), `Hero`, Lottie only if RN used Lottie |
| `Alert.alert`                          | `showDialog` / `ConfirmDialog`                                                                       |
| `Linking.openURL`                      | `url_launcher`                                                                                       |
| `expo-location`                        | `geolocator` + `permission_handler` (mirror RN behaviour; if RN fakes it, fake it)                   |
| `expo-notifications` (permission only) | `permission_handler` (`Permission.notification`)                                                     |
| `expo-haptics`                         | `HapticFeedback`                                                                                     |
| `useEffect` on mount / cleanup         | `initState` / `dispose`, or `ref.listen` / `autoDispose` providers                                   |
| `use<Domain>()` hooks                  | Riverpod providers returning `ViewState<T>`                                                          |
| Vector icons                           | Material Icons, or the closest equivalent; keep the same glyph meaning                               |

---

## 9. Definition of done

- [ ] Every RN route and screen is ported, or listed as `dropped(reason)`; the route table in §4 is implemented exactly.
- [ ] All decisions D-01 to D-16 are implemented and ticked; nothing from §3.3 was added.
- [ ] `flutter analyze` clean; `flutter test` passes (unit, widget, golden).
- [ ] Debug and release builds succeed for Android (and iOS if on macOS).
- [ ] Full smoke flow passes with persistence checks; results recorded.
- [ ] No overflow, clipped text or sub-44 tap target at widths 320, 360, 390, 412, 768, 1024 and text scale 1.0 and 1.3; tablet content capped at 640.
- [ ] No hardcoded color, font size, spacing, path string or user-visible string outside the theme, `Paths` and `AppStrings`.
- [ ] `README.md`, `MIGRATION_LOG.md`, `DEVIATIONS.md`, `ASSUMPTIONS.md`, `DECISIONS_CHECKLIST.md`, `SMOKE_RESULTS.md` exist and are complete.
