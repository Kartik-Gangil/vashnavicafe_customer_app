# Implementation Spec: Batch B — Home & Search Screens

**Status:** Ready for Codex implementation  
**Folder:** `lib/features/home/` and `lib/features/search/`  
**Target screens:** HomeRoute (`/home`), SearchRoute (`/search`)  
**Do not modify:** Already-completed Batch A (bootstrap, splash, login, otp, register, permissions) and shared widgets unless a spec bug is found.

---

## 1. Context & Constraints

- **Framework:** Flutter stable, Dart 3, Material 3.
- **State:** Riverpod (StateNotifier + Provider). Use `ref.watch`/`ref.read`.
- **Routing:** go_router with `StatefulShellRoute.indexedStack` (4 tab branches).
- **Responsive:** Phone portrait lock. Content capped at 640dp via `ContentFrame`. Tablet screens 768×1024 / 1024×768 center content. Text scale clamped to 1.3×.
- **Design source:** Match PNG assets `p_1_login_flow.png` … `p_6_profile_support.png` exactly where applicable.
- **Money:** `Money` class, paise-based. Format with `item.price.rupee` → "₹XX". `Money.rupees(int)` constructor.
- **Widgets available:** `AppScaffold`, `AppBottomNav`, `FoodCard`, `AppChip`, `CouponCard`, `CoinBadge`, `ScreenHeader`, `EmptyState`, `ErrorState`, `SkeletonBox`, `AppTextField`, `AppButton`, `BrandMark`, `QuantityStepper`, `OrderHeader`, `OrderStatusCard`, `AppBottomSheet`, `AppSnackBar`, `ConfirmDialog`, `RouteLoading`.

---

## 2. Home Screen — `lib/features/home/screens/home_screen.dart`

### Route registration (in `app_router.dart`)
Replace the `HomeRoute` placeholder class with a real `ConsumerWidget`/`ConsumerStatefulWidget` that imports `home_screen.dart`.

### Layout structure
```
AppScaffold(
  title: AppStrings.home,
  child: ContentFrame(
    child: SingleChildScrollView(
      child: Column(
        children: [
          // Delivery address chip row
          Row: [Icon(location_on), Text(AppStrings.deliverTo), TextButton(AppStrings.change, onTap: goto checkoutAddress)]
          SizedBox(16)
          // Search bar
          AppTextField(label: AppStrings.searchForFood, hint: ..., onTap: goto /search?q=)
          SizedBox(24)
          // Promo banner (orange gradient-ish, use primary tint bg)
          Container height 96, borderRadius lg, color primaryTint, child: Row [BrandMark, Text hotAndFresh / tryNow, AppButton tryNow]
          SizedBox(24)
          // Top Categories section header + horizontal scroll
          Row [Text topCategories, Spacer, TextButton viewAll -> /categories]
          SizedBox(12)
          SingleChildScrollView scrollDirection horizontal: Row of AppChip/category cards (emoji + name + itemCount)
          SizedBox(24)
          // Popular Near You / Today's Special section
          Section header
          GridView.builder (shrinkWrap, physics NeverScrollable) using categoryColumns(context)
            itemBuilder: FoodCard(onTap: goto menuItemPath(item.id), onAdd: addToCart)
          SizedBox(24)
          // Offers carousel (horizontal) using CouponCard
          Section header bestOffersForYou
          SizedBox(12)
          Horizontal list of CouponCard(onSelected: apply coupon)
          SizedBox(32)
      ]
    )
  )
)
```

### Responsive details
- Phone: category columns = 2 (compact) / 3 (regular). Tablet: 4–5.
- Home delivery address row full width on phone; centered within ContentFrame on tablet.
- Promo banner: full width on phone; maxWidth 640 centered on tablet.

### Behavior
- `AppTextField` onTap navigates to `/search`.
- `viewAll` navigates to `/categories`.
- FoodCard `onAdd` calls `ref.read(appStateProvider.notifier).addCartItems([...])` with a `CartItem` (size default "4 Pcs" or first available, spice default "Mild", extras []).
- `onTap` navigates to `Paths.menuItemPath(item.id)`.

---

## 3. Search Screen — `lib/features/search/screens/search_screen.dart`

### Route registration
Replace `SearchRoute` placeholder. Accepts `q` query param from `StatefulShellBranch`.

### Layout structure
```
AppScaffold(
  title: AppStrings.search,
  showBack: true,
  child: Column([
    AppTextField(autofocus: true, label: searchForFood, onSubmitted: performSearch),
    SizedBox(16),
    if (results.isEmpty && query.length>=2) EmptyState(icon: search, title: 'No results', subtitle: ...)
    else Expanded(child: ListView.builder(itemBuilder: FoodCardCompact))
  ])
)
```

### Behavior
- Debounce text changes (300ms) then call `ref.read(catalogRepositoryProvider).searchItems(query)`.
- Show `SkeletonBox` while loading.
- On result tap: `context.go(Paths.menuItemPath(item.id))`.
- On add: same add-to-cart pattern as home.

### Responsive
- Search field full width phone; maxWidth 640 tablet.
- List results full width phone; centered ContentFrame tablet.

---

## 4. Code patterns to follow (copy from existing screens)

See `otp_screen.dart`, `register_screen.dart`, `login_screen.dart` for:
- `ConsumerStatefulWidget` boilerplate
- `ref.read(appStateProvider)` and `ref.read(appStateProvider.notifier)`
- `context.go(...)` / `context.pop()`
- Validation `setState(() => _error = ...)` pattern
- `AppButton(loading: _loading)`
- `TextEditingController` + `dispose`

See `app_router.dart` for how to replace placeholder classes with real imports.

---

## 5. Acceptance criteria (Codex self-check)

- [] Home and Search routes compile without errors.
- [] `flutter analyze` passes (no new errors) — if Flutter SDK available.
- [] Home renders delivery chip, search bar, promo banner, categories horizontal scroll, popular grid, offers.
- [] Search shows results, empty state, loading skeleton.
- [] Add-to-cart updates cart count in `AppBottomNav` (cartCount from `appStateProvider.cart.length`).
- [] Responsive: content never exceeds 640dp; tablet centers content; phone portrait only.
- [] Text scale respects 1.3× clamp (no overflow at max scale).
