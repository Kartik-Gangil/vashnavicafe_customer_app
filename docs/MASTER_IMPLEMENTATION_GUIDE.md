# Master Implementation Guide — Vaishnavi Café Flutter Port

**Audience:** Codex (implementation agent)  
**Mode:** Analysis/instructions only — the senior agent does NOT write code. Codex writes code from these specs.  
**Project:** `F:\projects\vashnavi_cafe_application\customer_app_flutter`  
**Status:** Batch A complete (onboarding). Batches B–E pending implementation.

---

## What is already done (do not re-implement)

| Area | Files | Status |
|------|-------|--------|
| Project scaffold | `pubspec.yaml`, `main.dart`, `app.dart` | Done |
| Design system | `app_tokens.dart`, `app_theme.dart`, `responsive.dart` | Done |
| Strings | `app_strings.dart` | Done |
| Config | `app_config.dart` (fees, OTP, coins) | Done |
| Money | `money.dart` (paise-based, en_IN format) | Done |
| View state | `view_state.dart` | Done |
| Storage | `storage_service.dart` (secure + shared prefs) | Done |
| Routing + guards | `route_paths.dart`, `route_guards.dart`, `app_router.dart` | Done (placeholders for screens) |
| State | `app_state.dart`, `app_state_notifier.dart`, `providers.dart` | Done |
| Models | menu_item, category, coupon, delivery_address, cart_item, order_item, order, session, registration_draft | Done |
| Repositories + mocks | auth, catalog, order, address (mock impls) | Done |
| Pricing | `pricing.dart` (computeBill, defaultPricingConfig, Bill) | Done |
| Shared widgets (25+) | `shared/widgets/*.dart` | Done |
| Batch A onboarding | bootstrap, splash, login, otp, register, permissions | Done |

**Key patterns Codex must follow** (copy from existing files):
- `ConsumerStatefulWidget` for stateful screens (see `otp_screen.dart`, `register_screen.dart`)
- `ref.read(appStateProvider)` / `ref.read(appStateProvider.notifier)` for state
- `context.go('/route')` / `context.pop()` for navigation
- `setState(() => _error = '...')` for validation errors
- `AppButton(loading: _loading)` for async actions
- `TextEditingController` + `dispose()` in dispose()

---

## Remaining work by batch

### Batch B — Home & Search
**Spec:** `IMPLEMENTATION_SPEC_BATCH_B_HOME_SEARCH.md`  
**Screens:** HomeRoute (`/home`), SearchRoute (`/search`)  
**Files to create:**
- `lib/features/home/screens/home_screen.dart`
- `lib/features/search/screens/search_screen.dart`  
**Edit:** `lib/core/routing/app_router.dart` — replace `HomeRoute` and `SearchRoute` placeholder classes with real imports.

### Batch C — Cart & Orders
**Spec:** `IMPLEMENTATION_SPEC_BATCH_C_CART_ORDERS.md`  
**Screens:** CartRoute (`/cart`), OrdersRoute (`/orders`)  
**Files to create:**
- `lib/features/cart/screens/cart_screen.dart`
- `lib/features/orders/screens/orders_screen.dart`  
**Edit:** `app_router.dart` — replace `CartRoute` and `OrdersRoute` placeholders.

### Batch D — Food Details, Customize, Checkout
**Spec:** `IMPLEMENTATION_SPEC_BATCH_D_FOOD_CHECKOUT.md`  
**Screens:** MenuItemRoute, CustomizeRoute, CheckoutAddressRoute, AddAddressRoute, PaymentRoute, CouponRoute, OrderConfirmationRoute, OrderTrackingRoute  
**Files to create:**
- `lib/features/food/screens/menu_item_screen.dart`
- `lib/features/food/screens/customize_screen.dart`
- `lib/features/checkout/screens/checkout_address_screen.dart`
- `lib/features/checkout/screens/add_address_screen.dart`
- `lib/features/checkout/screens/payment_screen.dart`
- `lib/features/checkout/screens/coupon_screen.dart`
- `lib/features/checkout/screens/order_confirmation_screen.dart`
- `lib/features/checkout/screens/order_tracking_screen.dart`  
**Edit:** `app_router.dart` — replace all checkout/food/order placeholders.

### Batch E — Profile, Favorites, Categories
**Spec:** `IMPLEMENTATION_SPEC_BATCH_E_PROFILE_FAVORITES_CATEGORIES.md`  
**Screens:** ProfileRoute, FavoritesRoute, CategoriesRoute, CategoryListingRoute  
**Files to create:**
- `lib/features/profile/screens/profile_screen.dart`
- `lib/features/favorites/screens/favorites_screen.dart`
- `lib/features/categories/screens/categories_screen.dart`
- `lib/features/categories/screens/category_listing_screen.dart`  
**Edit:** `app_router.dart` — replace profile/favorites/categories placeholders.

---

## Non-negotiable requirements

### Responsive layout
- **Phone portrait lock** only (no landscape).
- **Content capped at 640dp** — wrap scrollable content in `ContentFrame` (already defined in `responsive.dart`).
- **Tablet:** 768×1024 portrait / 1024×768 landscape — center content via `ContentFrame`, use 4–5 category columns.
- **Text scale:** clamped to 1.3× max — test no overflow at max scale.
- **Screen ratios:** 320×568, 390×844, 412×915 (phones); 768×1024 / 1024×768 (tablets).

### Design replication
Match PNG design references `p_1_login_flow.png` … `p_6_profile_support.png` (in `reference/rn-app/source_assets/`). Key visual cues:
- Primary color `#FF6A00` (orange) — `AppColors.primary`
- Background white `#FFFFFF`
- Surface `#F9FAFB`, border `#E5E7EB`
- Bottom nav with 4 tabs: Home, Search, Cart (badge), Orders
- Food cards: image 88×88, name, rating ★, price ₹XX
- Cart sticky footer with item total, packaging ₹10, delivery ₹40/FREE, GST 5%, toPay

### Money & pricing
- All money in **paise** (integer). `Money.rupees(100)` = ₹1.00.
- Format: `price.rupee` → "₹100".
- Packaging ₹10, delivery ₹40, free delivery ≥₹299, GST 5%.
- `computeBill()` from `pricing.dart` — use it for cart/checkout totals.

### State management
- Cart lives in `AppStateNotifier` (Riverpod StateNotifier). Use `addCartItems`, `updateQuantity`, `removeFromCart`, `clearCart`.
- Session from `appStateProvider.session`. Logout via `logout()`.
- Favorites via `toggleFavorite(id)`.
- Registration draft cleared after permissions complete.

### Navigation rules
- Tab screens (home/search/cart/orders) use `StatefulShellRoute.indexedStack` — preserve tab state.
- Non-tab screens (profile, favorites, categories, menu item, checkout, confirmation, tracking) use `parentNavigatorKey: rootNavigatorKey`.
- After permissions granted → `/home`. After logout → `/login`.

### Error / loading states
- Loading: `SkeletonBox` or `RouteLoading`.
- Error: `ErrorState` widget with retry.
- Empty: `EmptyState` widget with appropriate illustration/title.

---

## File naming & structure conventions

```
lib/features/<feature>/screens/<screen>_screen.dart   (route widget)
lib/features/<feature>/widgets/                        (feature-specific widgets, if needed)
```

Route widgets are `ConsumerStatefulWidget` or `ConsumerWidget` classes named `<ScreenName>Route` matching the placeholder class names in `app_router.dart`.

---

## Acceptance checklist (Codex self-verification)

Before declaring Batch B–E complete, verify:

- [ ] All 20+ route placeholders in `app_router.dart` replaced with real screen widgets.
- [ ] `flutter analyze` reports no new errors (if Flutter SDK available).
- [ ] Home shows delivery chip, search bar, promo banner, categories, popular grid, offers.
- [ ] Search debounces, shows results/empty/loading states.
- [ ] Cart computes correct totals (packaging, delivery, GST, toPay) with free delivery ≥₹299.
- [ ] Cart add/remove/quantity persists and updates bottom-nav badge.
- [ ] Orders show status chips with correct colors; reorder/track/cancel work.
- [ ] Food details load item, customize options (qty, spice, extras), add to cart.
- [ ] Checkout: address select/add-new → payment (UPI/Card/COD) → place order → confirmation.
- [ ] Coupon selection applies discount.
- [ ] Confirmation shows order details; track/home buttons work.
- [ ] Tracking timeline shows stages, current stage highlighted.
- [ ] Profile shows session data, coins, logout confirm dialog.
- [ ] Favorites toggle persists; grid shows favorited items.
- [ ] Categories grid; category listing filters items.
- [ ] All screens responsive: ≤640dp tablet, portrait phone, no overflow at 1.3× text scale.
- [ ] Design matches PNG references (colors, spacing, typography from `app_tokens.dart`).

---

## How Codex should proceed

1. Read the relevant batch spec file.
2. Read existing screen files (e.g., `otp_screen.dart`) to copy patterns.
3. Create screen files under `lib/features/<feature>/screens/`.
4. Edit `app_router.dart` to replace placeholder classes with real imports/widgets.
5. Verify against acceptance checklist.
6. Move to next batch.

All spec files are in: `C:\Users\Hp\AppData\Local\Claude-3p\local-agent-mode-sessions\15c255f9\00000000\f9de3793\outputs\`
