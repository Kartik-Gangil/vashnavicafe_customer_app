# Phase 0 Inventory — React Native Reference App

**Source:** `reference/rn-app/` (Expo Router + TypeScript, read-only)
**Target:** Flutter customer app for Vaishnavi Café & Restaurant

## Routes

| RN File | Public Path | Params | Notes |
|---|---|---|---|
| `app/index.tsx` | `/` | — | Bootstrap; waits for hydration, redirects |
| `app/(onboarding)/splash.tsx` | `/splash` | — | Auto → /login after 2.3s |
| `app/(onboarding)/login.tsx` | `/login` | — | Phone OTP login |
| `app/(onboarding)/otp.tsx` | `/otp` | `phone` | 6-digit OTP verify |
| `app/(onboarding)/profile.tsx` | `/profile` | `phone` | Registration form → renamed to `/register` in Flutter |
| `app/(onboarding)/location.tsx` | `/location` | phone/name/email | → `/permissions/location` in Flutter |
| `app/(onboarding)/notifications.tsx` | `/notifications` | phone/name/email | → `/permissions/notifications` in Flutter |
| `app/(app)/(tabs)/home.tsx` | `/home` | — | Tab |
| `app/(app)/(tabs)/search.tsx` | `/search?q=` | `q` | Tab; query is route state |
| `app/(app)/(tabs)/cart.tsx` | `/cart` | — | Tab; badge count |
| `app/(app)/(tabs)/orders.tsx` | `/orders` | — | Tab |
| `app/(app)/(tabs)/profile.tsx` | `/profile` | — | Pushed from avatar |
| `app/(app)/(tabs)/favorites.tsx` | `/favorites` | — | From Profile |
| `app/(app)/(tabs)/offers.tsx` | `/offers` | — | From Home |
| `app/(app)/(tabs)/categories.tsx` | `/categories` | — | All categories |
| `app/(app)/categories/[categoryId].tsx` | `/categories/:categoryId` | `categoryId` | Validated against catalog |
| `app/(app)/menu/[itemId].tsx` | `/menu/:itemId` | `itemId` | Food details |
| `app/(app)/menu/[itemId]/customize.tsx` | `/menu/:itemId/customize` | `itemId` | Customization |
| `app/(app)/checkout/address.tsx` | `/checkout/address` | — | Address list |
| `app/(app)/checkout/address/new.tsx` | `/checkout/address/new` | — | Add address |
| `app/(app)/checkout/payment.tsx` | `/checkout/payment` | — | Payment → creates order |
| `app/(app)/checkout/coupon.tsx` | `/checkout/coupon` | — | Coupon selection |
| `app/(app)/orders/[orderId]/confirmation.tsx` | `/orders/:orderId/confirmation` | `orderId` | Order confirmation |
| `app/(app)/orders/[orderId]/tracking.tsx` | `/orders/:orderId/tracking` | `orderId` | Order tracking |
| `app/(app)/orders/[orderId]/live-tracking.tsx` | `/orders/:orderId/live-tracking` | `orderId` | Live tracking |
| `app/(app)/ordering/*` | legacy redirects | — | **Dropped** in Flutter (fresh install) |

**Tabs (per `app/(app)/(tabs)/_layout.tsx`):** Home, Search, Cart, Orders (4 tabs — matches D-02).
**Profile:** opened from top-right avatar on Home and Orders headers (not a tab).
**Legacy `/ordering/*` adapters:** dropped (Dropped reason: Flutter is a fresh install; no old deep links to support).

## Screens

| Component | File | Props | Local State | Navigation Calls |
|---|---|---|---|---|
| SplashScreen | `features/onboarding/screens/SplashScreen.tsx` | — | — | auto → /login |
| LoginScreen | `features/onboarding/screens/LoginScreen.tsx` | phone, error, loading, onChangePhone, onSubmit | phone, error, loading | → /otp |
| OtpScreen | `features/onboarding/screens/OtpScreen.tsx` | otp, phone, error, loading, seconds, onChange, onVerify, onResend, onBack | otp, error, loading, seconds | → /register |
| ProfileScreen (register) | `features/onboarding/screens/ProfileScreen.tsx` | form, error, loading, onChange, onSubmit, onBack | form, error, loading | → /location |
| PermissionScreen | `features/onboarding/screens/PermissionScreen.tsx` | type, status, onAllow, onSkip | status | → /notifications / /home |
| HomeScreen | `features/discovery/screens/HomeScreen.tsx` | onSearch, onCategory, onAdd, onCart | — | → search, categories, menu, cart |
| SearchScreen | `features/discovery/screens/SearchScreen.tsx` | query, onQueryChange, onBack, onAdd | query | → back, menu |
| CategoriesScreen | `features/discovery/screens/CategoriesScreen.tsx` | selected, onSelect, onBack, onAdd | — | → category listing, menu |
| CategoriesScreen (listing) | `features/discovery/screens/CategoriesScreen.tsx` | selected=categoryId, onSelect, onBack, onAdd | — | → menu |
| SearchScreen (results) | `features/discovery/screens/SearchScreen.tsx` | — | — | → menu |
| OffersScreen | `features/discovery/screens/OffersScreen.tsx` | onBack, onUseCode | — | alert → /cart |
| FavoritesScreen | `features/discovery/screens/FavoritesScreen.tsx` | ids, onToggle, onAdd, onBack | — | → menu |
| ProfileExperience | `features/discovery/screens/ProfileExperience.tsx` | onExit, onFavorites, onLogout | — | → /favorites, /login |
| FoodDetailsScreen | `features/ordering/screens/FoodDetailsScreen.tsx` | food, onBack, onCustomize | — | → customize |
| CustomizationScreen | `features/ordering/screens/CustomizationScreen.tsx` | food, selection, onChange, onBack, onAdd | selection | → /cart |
| CartScreen | `features/ordering/screens/CartScreen.tsx` | items, onBack, onEdit, onQuantity, onRemove, onCoupon, onCheckout | subtotal | → coupon, address |
| EmptyCartScreen | `features/ordering/screens/EmptyCartScreen.tsx` | onExplore, onHome | — | → home |
| AddressSelectionScreen | `features/ordering/screens/CheckoutScreens.tsx` | onBack, onAdd, onSelect | selected id | → payment |
| AddressFormScreen | `features/ordering/screens/CheckoutScreens.tsx` | onBack, onSave | label, name, phone, address, pincode | → payment |
| PaymentScreen | `features/ordering/screens/CheckoutScreens.tsx` | items, onBack, onPay | — | → confirmation |
| CouponScreen | `features/ordering/screens/CouponScreen.tsx` | onBack, onApply | — | → cart |
| ConfirmationScreen | `features/ordering/screens/CheckoutScreens.tsx` | items, address, onTrack, onHome | — | → tracking, home |
| TrackingScreen | `features/ordering/screens/CheckoutScreens.tsx` | onBack, onLive, onCancel | — | → live-tracking, cart |
| LiveTrackingScreen | `features/ordering/screens/CheckoutScreens.tsx` | onBack | — | — |
| OrdersExperience | `features/orders/OrdersExperience.tsx` | onExit, onAddToCart | — | → home, cart |
| OnboardingCompleteScreen | `features/onboarding/screens/OnboardingCompleteScreen.tsx` | — | — | no route |
| AddedToCartScreen | `features/ordering/screens/AddedToCartScreen.tsx` | — | — | no route |
| RewardsScreen | `features/discovery/screens/RewardsScreen.tsx` | — | — | no route |

## Components

| Component | File | Used For |
|---|---|---|
| PrimaryButton | `components/ui/Button.tsx` | Primary actions (loading, disabled variants) |
| BrandMark | `components/brand/BrandMark.tsx` | Restaurant logo |
| BottomNavigation | `features/discovery/components/BottomNavigation.tsx` | Custom tab bar |
| FoodListItem | `features/discovery/components/FoodListItem.tsx` | Menu list rows |
| OrderHeader | `features/ordering/components/OrderHeader.tsx` | Ordering screen header |
| CartItemRow | `features/ordering/components/CartItemRow.tsx` | Cart line item |
| QuantityStepper | `features/ordering/components/QuantityStepper.tsx` | Item quantity control |
| ScreenHeader | `components/ui/ScreenHeader.tsx` | Screen header with back/title/action |
| Chip | `components/ui/Chip.tsx` | Spice/serving style tags |
| ConfirmDialog | `components/ui/ConfirmDialog.tsx` | Destructive action confirmation |
| RouteLoading | `components/ui/RouteState.tsx` | Loading route state |
| RouteNotFound | `components/ui/RouteState.tsx` | Not-found route state |
| BottomSheet | `@gorhom/bottom-sheet` | Customization bottom sheet |
| Toast | `components/ui/Toast.tsx` | Notifications |

## State (`state/AppState.tsx`)

Fields:
- `hydrated: boolean`
- `session: { phone, name, email } \| null`
- `cart: CartItem[]`
- `favorites: string[]`
- `registrationDraft: { phone, name, email } \| null` (in-memory only, not persisted)
- `latestOrder: { id, items, createdAt } \| null`

Actions:
- `setSession`, `setCart`, `toggleFavorite`, `addCartItems` (merge by food.id, increment qty), `setRegistrationDraft`, `createOrder` (id `VC` + 8 digits, persists, clears cart)

Persistence: AsyncStorage key `vaishnavi-customer-state`; stores session, cart, favorites, latestOrder. Hydrates on boot.

## Services & Hooks

| Service/Hook | File | Methods / Returns |
|---|---|---|
| catalogService | `services/catalog.service.ts` | `getCatalog()` → {categories, menuItems, offers}; `getItem(id)` → FoodItem |
| authService | `services/auth.service.ts` | `sendOtp(phone)`, `verifyOtp(code)` (valid `243891`), `saveProfile()`, `requestPermission()` |
| ordersService | `services/orders.service.ts` | `getOrders()` → Order[] (1 mock order `VC24751236`, total ₹210) |
| addressService | `services/address.service.ts` | `getAddresses()` → DeliveryAddress[] (3 hardcoded Jaipur) |
| useCatalog | `hooks/useCatalog.ts` | `{ data, loading, error, empty }` |
| useOrders | `hooks/useOrders.ts` | `{ data, loading, error, empty }` |

## Mock Data

**Catalog (`features/discovery/data/mockCatalog.ts`):**
- Categories: momos(12), cheela(8), pav-bhaji(6), manchurian(10), drinks(9), combos(11), sides(7), desserts(5)
- 7 menu items: veg-momos ₹60, paneer-momos ₹80, tandoori-momos ₹100, kukkure-momos ₹90, cheela ₹70, pav-bhaji ₹80, cold-coffee ₹50
- Images: Unsplash URLs
- 6 offers (FLAT 20% OFF, FREE DELIVERY, ₹50 OFF ×4)

**Types (`features/ordering/types/ordering.ts`):**
- `CartItem { food, quantity, size("4 Pcs"|"8 Pcs"|"12 Pcs"), spice(Mild|Medium|Spicy), extras[] }`
- `DeliveryAddress { id, label("Home"|"Office"|"Other"), address, name, phone, pincode }`
- `Order { id, date, items, total, status("Delivered"|"Cancelled"|"Ongoing") }`
- `FoodItem { id, name, category, description, rating, reviews, price, image }`
- `ProfileForm { name, email, dateOfBirth }`

## Assets

- Icon: brand logo (fork+spoon in circle), primary color `#FF6A00`
- Images: Unsplash remote URLs for food items
- Font: system (Inter referenced in design docs)
- No local image assets, no Lottie, no SVG in RN source

## Native/Expo Modules

- expo-router (file-based routing)
- @react-native-async-storage/async-storage (persistence)
- expo-haptics (haptic feedback)
- expo-linking, expo-web-browser
- react-native-safe-area-context (safe areas)
- react-native-screens, @react-navigation/native
- expo-splash-screen, expo-status-bar
- @gorhom/bottom-sheet (bottom sheets)
- react-native-reanimated, react-native-gesture-handler (animations)

## Config Values (`app.json`)

- App name: customer_app / Vaishnavi Café & Restaurant
- Primary color: `#FF6A00`
- Package/bundle: to be confirmed from app.json (default `com.vaishnavi.cafe`)

## Design Tokens (RN `constants/theme.ts`)

- primary: `#FF6A00`, secondary: `#222222`, text: `#666666`, background: `#FFFFFF`, border: `#E7E7E7`, muted: `#A0A0A0`, danger: `#D92D20`, success: `#2F9E44`, surface: `#F9F9F9`
- spacing: screen 20, input 13, radius 7

> These RN tokens are **superseded** by Flutter design tokens in `docs/design.md` (primary `#FF6A00`, secondary `#111827`, etc.). See `DEVIATIONS.md` for token mapping.
