# design.md — Customer App (Flutter)

Vaishnavi Café & Restaurant · Customer App · v0.2 (Flutter)
Companion to: SRS-00 (shared foundation) and SRS-01 (customer app).
Rule: **no screen may hardcode a color, font size, spacing or radius.** Everything comes from `lib/core/theme/`.

Legend: **[Fixed]** = taken from approved design/SRS decisions. **[Proposed]** = my recommendation, confirm with designer.

---

## 1. Platform & stack

- Flutter (stable channel) + Dart, Material 3 (`useMaterial3: true`), one codebase for Android and iOS. **[Fixed]**
- Navigation: `go_router` (deep links for notifications, ShellRoute for the 4-tab bar). **[Proposed]**
- State management: Riverpod (or Bloc, pick one and use it everywhere). **[Proposed]**
- Networking: `dio` with interceptors for auth, timeout (15 s, 30 s for order/payment) and retry (CUS-GEN-005/006). **[Proposed]**
- Models: `freezed` + `json_serializable`. **[Proposed]**
- Secure storage: `flutter_secure_storage` (Keychain/Keystore) for tokens (CUS-NFR-SEC-002).
- Images: `cached_network_image`; loading: `shimmer` or a custom `SkeletonBox`.
- Maps: `google_maps_flutter` (provider TBD). Push: `firebase_messaging` (FCM/APNs).
- Orientation: portrait only on phones (`shortestSide < 600`), free rotation on tablets (CUS-NFR-COMP-003).

## 2. Design tokens

### 2.1 Colors **[Fixed]**

| Token | Value | Use |
|---|---|---|
| `primary` | `#FF6A00` | Primary buttons, active tab, links, accents |
| `secondary` | `#111827` | Dark surfaces, headings on light |
| `textPrimary` | `#1F2937` | Body and titles |
| `textSecondary` | `#6B7280` | Captions, hints, inactive icons |
| `background` | `#FFFFFF` | Screen background |

### 2.2 Supporting colors **[Proposed]**

| Token | Value | Use |
|---|---|---|
| `primaryTint` | `#FFF1E6` | Selected chip/card background |
| `border` | `#E5E7EB` | Dividers, input borders |
| `surface` | `#F9FAFB` | Cards on white, skeleton base |
| `success` | `#16A34A` | Veg badge, delivered, confirmed |
| `danger` | `#DC2626` | Errors, cancelled, destructive |
| `warning` | `#F59E0B` | Coins, rating star |
| `overlay` | `#80111827` (50%) | Modal / bottom-sheet scrim |

Contrast: white on `#FF6A00` is borderline for small text. Use **16 px semibold or larger** on primary buttons (CUS-NFR-USE-001).

### 2.3 Typography **[Proposed]**

Font: Inter (bundled in `assets/fonts`, fallback: system). Weights 400, 500, 600, 700.

| Token | Size / line height | Weight | Use |
|---|---|---|---|
| `h1` | 24 / 32 | 700 | Hero screen titles |
| `h2` | 20 / 28 | 600 | Section titles |
| `h3` | 16 / 24 | 600 | Card titles, button text |
| `body` | 14 / 20 | 400 | Default text |
| `caption` | 12 / 16 | 400 | Meta, helper text |
| `price` | 16 / 24 | 700 | Prices |

Rules:
- Minimum 12 px; body never below 14 px.
- Respect system text scaling but **clamp to 1.3×** at the app root (see §3.3).
- Currency `₹` with Indian grouping via `intl` (`NumberFormat.currency(locale: 'en_IN', symbol: '₹')`). Dates `DD/MM/YYYY`, time 12-hour (CUS-GEN-014).

### 2.4 Spacing, radius, elevation **[Proposed]**

- Spacing (4-pt): `xs 4 · sm 8 · md 12 · lg 16 · xl 24 · xxl 32`.
- Screen horizontal padding: **16** (phones), **24** (tablets).
- Radius: `sm 8` (chips, inputs) · `md 12` (buttons, cards) · `lg 16` (bottom sheets, hero cards) · `full 999` (pills, avatars).
- Elevation: `0` flat, `1` cards, `2` sticky bars and sheets. Prefer a 1 px border over shadow for list cards.
- Touch target: at least **44 × 44** (Flutter's `kMinInteractiveDimension` is 48, keep it). Never shrink `IconButton` / `InkWell` hit areas below that.

---

## 3. Code foundation

### 3.1 Tokens

```dart
// lib/core/theme/app_tokens.dart
import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFFFF6A00);
  static const secondary = Color(0xFF111827);
  static const textPrimary = Color(0xFF1F2937);
  static const textSecondary = Color(0xFF6B7280);
  static const background = Color(0xFFFFFFFF);
  // proposed
  static const primaryTint = Color(0xFFFFF1E6);
  static const border = Color(0xFFE5E7EB);
  static const surface = Color(0xFFF9FAFB);
  static const success = Color(0xFF16A34A);
  static const danger = Color(0xFFDC2626);
  static const warning = Color(0xFFF59E0B);
  static const overlay = Color(0x80111827);
}

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class AppRadius {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const full = 999.0;
}
```

### 3.2 Theme

```dart
// lib/core/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'app_tokens.dart';

TextStyle _t(double size, double lineHeight, FontWeight weight, [Color? color]) =>
    TextStyle(
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      color: color ?? AppColors.textPrimary,
    );

ThemeData buildLightTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppColors.primary,
    onPrimary: Colors.white,
    secondary: AppColors.secondary,
    surface: AppColors.background,
    onSurface: AppColors.textPrimary,
    error: AppColors.danger,
    outline: AppColors.border,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: 'Inter',
    textTheme: TextTheme(
      headlineMedium: _t(24, 32, FontWeight.w700), // h1
      titleLarge: _t(20, 28, FontWeight.w600),     // h2
      titleMedium: _t(16, 24, FontWeight.w600),    // h3
      bodyMedium: _t(14, 20, FontWeight.w400),     // body
      bodySmall: _t(12, 16, FontWeight.w400, AppColors.textSecondary), // caption
      labelLarge: _t(16, 24, FontWeight.w700),     // price
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        textStyle: _t(16, 24, FontWeight.w600, Colors.white),
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: const Size.fromHeight(48),
        side: const BorderSide(color: AppColors.primary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: false,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.background,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.background,
      indicatorColor: AppColors.primaryTint,
      height: 64,
    ),
  );
}
```

### 3.3 Responsive helpers and text-scale clamp

```dart
// lib/core/responsive/responsive.dart
import 'package:flutter/material.dart';

enum SizeClass { compact, regular, large }

const kMaxContentWidth = 640.0;

SizeClass sizeClassOf(BuildContext context) {
  final w = MediaQuery.sizeOf(context).width;
  if (w < 360) return SizeClass.compact;
  if (w < 600) return SizeClass.regular;
  return SizeClass.large;
}

double screenPadding(BuildContext context) =>
    sizeClassOf(context) == SizeClass.large ? 24 : 16;

int categoryColumns(BuildContext context) {
  final c = sizeClassOf(context);
  final w = MediaQuery.sizeOf(context).width;
  return switch (c) {
    SizeClass.compact => 2,
    SizeClass.regular => 3,
    SizeClass.large => w >= 900 ? 5 : 4,
  };
}

/// Centers content and caps its width on tablets.
class ContentFrame extends StatelessWidget {
  const ContentFrame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
          child: child,
        ),
      );
}
```

```dart
// lib/app.dart (inside MaterialApp.router)
builder: (context, child) {
  final mq = MediaQuery.of(context);
  return MediaQuery(
    data: mq.copyWith(textScaler: mq.textScaler.clamp(maxScaleFactor: 1.3)),
    child: child!,
  );
},
```

---

## 4. Screen size classes

Use width, never device names. Read with `MediaQuery.sizeOf(context)` (rebuilds only on size change) or `LayoutBuilder` when the widget's own box matters (e.g. inside a bottom sheet).

| Class | Width (dp) | Typical devices |
|---|---|---|
| `compact` | < 360 | Small Androids, iPhone SE |
| `regular` | 360 – 599 | Most phones |
| `large` | ≥ 600 | Tablets, foldables unfolded |

Test matrix (minimum): 320×568, 360×800, 390×844, 412×915, 768×1024 (tablet portrait), 1024×768 (tablet landscape). Test at system font scale 100% and 130%.

---

## 5. Responsive rules

1. **Layout with flex and constraints, not fixed sizes.** Use `Expanded`, `Flexible`, `Wrap`, `AspectRatio`, `FractionallySizedBox`. No hardcoded widths for containers.
2. **Do not scale fonts with screen width** (avoid `flutter_screenutil`-style global scaling). The type scale is fixed (§2.3); only layout changes by size class.
3. **Cap content width on `large`** with `ContentFrame` (max 640).
4. **Grids by size class:**

| Component | compact | regular | large |
|---|---|---|---|
| Category grid | 2 | 3 | 4–5 |
| Menu item list (listing, search) | 1 | 1 | 2 |
| Favorites | 1 | 1 | 2 |
| Coupon cards | 1 | 1 | 2 |

   Use `SliverGrid` with `SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: categoryColumns(context))`.
5. **Lists:** `ListView.builder` / `SliverList` for anything long. Never `Column` inside `SingleChildScrollView` for long data (CUS-NFR-PERF-003).
6. **Images:** `AspectRatio` (food hero 16:10, list thumbnail 1:1 at 72–88), `fit: BoxFit.cover`, placeholder color `surface`, error widget so a broken URL never leaves a hole (CUS-GEN-015).
7. **Safe areas:** every screen is wrapped by a shared `AppScaffold` that applies `SafeArea`. Sticky bottom bars use `SafeArea(top: false)` so they clear the home indicator.
8. **Keyboard:** forms use `Scaffold(resizeToAvoidBottomInset: true)` inside a `SingleChildScrollView` with `padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom)`; primary action stays reachable above the keyboard.
9. **Long text:** `maxLines: 2` + `overflow: TextOverflow.ellipsis` on titles; prices and buttons never wrap (`maxLines: 1`, `FittedBox` only for prices if needed).
10. **No fixed heights on text containers**, use `ConstrainedBox(minHeight)` so 130% text scale does not clip.
11. **Bottom navigation:** `NavigationBar` (Material 3), 4 destinations (Home, Search, Cart, Orders), height 64 + safe area. On `large` keep bottom bar (no rail in MVP).
12. **Rebuild discipline:** prefer `const` constructors, `MediaQuery.sizeOf` (not `MediaQuery.of`) and `select` on providers to avoid layout-wide rebuilds.

---

## 6. Core widgets (`lib/shared/widgets/`)

All widgets take only token-based values and are used by every feature.

| Widget | Spec **[Proposed]** |
|---|---|
| `AppButton` (primary) | Height 48, radius 12, bg `primary`, text white 16/24 semibold. States: default, pressed, loading (spinner, disabled), disabled (opacity 0.5). Full width by default. |
| `AppButton.outline` | Same size, 1 px `primary` border, text `primary`. |
| `AppTextField` | Height 48, radius 8, 1 px `border`; focus `primary`; error `danger` + caption below. Label above, "(Optional)" tag when applicable. |
| `PhoneField` | Fixed `+91` prefix, 10-digit numeric input, `keyboardType: TextInputType.number`, `inputFormatters: [FilteringTextInputFormatter.digitsOnly]`. |
| `OtpField` | 6 boxes (`pinput` or custom), auto-advance, paste, `autofillHints: [AutofillHints.oneTimeCode]`, resend countdown text. |
| `QuantityStepper` | `−  n  +`, visual 32–36, tap area 44, min 1, max 10 (config). |
| `AppChip` | Height 32, `full` radius, selected = `primaryTint` bg + `primary` border/text. |
| `AppSegmentedControl` | Orders tabs (All, Ongoing, Completed, Cancelled); horizontally scrollable on `compact`. |
| `FoodCard` | Thumbnail 80×80 radius 12, title (2 lines), meta, rating, price, round `+` button (36 visual, 44 tap). |
| `CouponCard` | Dashed border, code in `primary`, title, condition, radio. |
| `CoinBadge` | Gold coin icon (`warning`) + number. |
| `StatusChip` | Delivered `success`, Cancelled `danger`, Ongoing `primary`. |
| `OrderStatusCard` | Icon + stage + time; done = `success`, current = `primary`, pending = `textSecondary`. |
| `AppBottomSheet` | `showModalBottomSheet(isScrollControlled: true)`, `DraggableScrollableSheet` max 90%, handle, scrim `overlay`. Used for customization. |
| `EmptyState` | Illustration (max 160), title, text, one primary action. |
| `ErrorState` | Icon, message, **Retry** button. |
| `SkeletonBox` | `surface` block with shimmer; same size as the real content. |
| `AppSnackBar` | Floating, above the nav bar, 3 s; success / error variants. |
| `ConfirmDialog` | For destructive actions (cancel order, logout, delete): title, text, destructive + cancel. |
| `AppScaffold` | `SafeArea`, screen padding from `screenPadding`, `ContentFrame`, optional sticky footer. |

---

## 7. Navigation & screen structure **[Fixed per SRS-00 BR-2]**

Bottom tabs (4): **Home · Search · Cart · Orders**. Profile via top-right avatar on Home and Orders headers. Categories and Offers are reached from Home. Cart tab shows a `Badge` with item count (`9+` max).

Every screen:

```
AppScaffold
 ├─ AppBar (back / title / action)        ← 56 high
 ├─ Body (ListView / CustomScrollView)    ← horizontal padding from screenPadding()
 └─ Sticky footer (AppButton)             ← only where needed, inside SafeArea
```

---

## 8. Screen-by-screen notes

| Screen | Layout rules |
|---|---|
| Splash | Centered logo (max 120), tagline below, 3 loader dots. |
| Login | `PhoneField` + Continue; social buttons not built (CUS-OOS-001). Terms/Privacy links at bottom. |
| OTP | 6 boxes centered, resend countdown, number pad from OS. |
| Registration | Name required; email and DOB optional; Continue sticky above keyboard. |
| Permissions | Illustration (max 40% height), primary + skip actions. |
| Home | Delivery location header, search bar, banner carousel (16:7, `PageView`), Top Categories (horizontal `ListView`), Popular, Today's Special, Reorder, Offers entry. |
| Search | Recent + Trending; results use `FoodCard` list with filter chips and a filter sheet. |
| Categories / listing | Grid per §5; listing has chips (All, Veg, sub-filters). |
| Offers | Full-width `CouponCard`. |
| Food details | `SliverAppBar` hero image (16:10) with indicator, name, veg badge, rating, time; sticky footer with price + Customize/Add. |
| Customization | `AppBottomSheet`: portion, spice, style, extras (checkbox list), quantity; sticky footer with total + Add to Cart. |
| Cart | Item rows with stepper, bill breakdown, coupon, coins, instructions; sticky "Proceed to Checkout". |
| Checkout / Address / Payment | Address cards (radio), payment list (UPI, Card, COD), sticky Pay button with amount. |
| Confirmation | Success animation (Lottie or implicit animation), order ID, Track Order + Back to Home. |
| Tracking | Status cards; map with rider card pinned at the bottom (call). |
| Orders / details / reorder | Segmented control + list; details show items, bill, address, Reorder. |
| Rating | 5-star control (≥ 32 per star), text field with counter (max 200). |
| Rewards | Coin card, "How it works", transactions. |
| Notifications | Grouped by Today / Yesterday / This week; unread dot. |
| Profile / Settings / Support / FAQ / About / Logout | List-tile based; chat uses bubbles + sticky input; Logout uses `ConfirmDialog`. |

---

## 9. States (required on every data screen)

| State | Behavior |
|---|---|
| Loading | `SkeletonBox` matching final layout; full-screen spinner only for payment/submit. |
| Empty | `EmptyState` with one clear action. |
| Error | `ErrorState` with Retry; keep cached content visible. |
| Offline | Banner at top "No internet connection"; network actions disabled. |
| Success | Snackbar or full success screen. |
| Restaurant closed | "We're Closed" with reopening time; checkout disabled. |
| Submitting | Button spinner, disabled to prevent duplicate taps (CUS-GEN-011). |

Model screen state as a sealed class (`Loading`, `Data`, `Empty`, `Error`) so no screen can forget a state.

---

## 10. Motion **[Proposed]**

- Durations: 150 ms (press), 250 ms (sheets, transitions), 400 ms (success).
- Use implicit animations (`AnimatedContainer`, `AnimatedSwitcher`) first; `Hero` for food image to details.
- Honor reduce motion: check `MediaQuery.disableAnimationsOf(context)` and skip shimmer and big animations.
- Haptics (`HapticFeedback.lightImpact`) only on add to cart and order placed.

## 11. Accessibility

- Every icon-only control has a `Semantics` label / `tooltip`; images have `semanticLabel`.
- Color is never the only signal (status chips also carry text).
- Touch targets ≥ 44; contrast WCAG AA.
- Logical focus order for TalkBack/VoiceOver; error messages announced with `SemanticsService.announce`.
- Layouts verified at 130% text scale.

## 12. Folder structure **[Proposed]**

```
lib/
  core/
    theme/          app_tokens.dart, app_theme.dart
    responsive/     responsive.dart
    network/        dio client, interceptors
    config/         remote config, environments
  shared/
    widgets/        AppButton, AppTextField, FoodCard, ...
  features/
    auth/  home/  search/  catalog/  offers/  favorites/
    food/  cart/  checkout/  orders/  rewards/  profile/  support/
      data/ domain/ presentation/
  app.dart
  main.dart
```

## 13. Testing for design consistency

- **Golden tests** for each shared widget and key screens at widths 320, 390 and 768, and at text scale 1.0 and 1.3.
- Widget tests assert no overflow (Flutter reports `RenderFlex overflowed` as a test failure).
- Lint: custom lint / review rule that fails on `Color(0x…)`, raw `fontSize:` or raw spacing numbers outside `core/theme`.
- `integration_test` for the critical flows listed in CUS-NFR-QA-002.

## 14. Definition of done (per screen)

- [ ] Uses only tokens and `shared/widgets`.
- [ ] Verified at 320, 360, 390, 412, 768 widths and 130% text scale (golden tests pass).
- [ ] `SafeArea` and keyboard behavior correct on iOS and Android.
- [ ] Loading, empty, error and offline states implemented.
- [ ] Touch targets ≥ 44, semantics labels set.
- [ ] No overflow, no clipped text, prices never wrap.
- [ ] Uses `const` where possible; no unnecessary full-screen rebuilds.