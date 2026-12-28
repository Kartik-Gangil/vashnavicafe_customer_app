# Route Migration Approach

## Purpose

This document describes how the customer app moved from UI-oriented ordering routes to resource-oriented Expo Router routes. The objective is to make URLs shareable, deep-link friendly, restorable after app restart, and ready for an API-backed implementation without coupling screen components to navigation details.

The implementation remains frontend-only. `AppState` provides persisted mock data where a backend would eventually provide the source of truth.

## Design principles

1. Public paths describe the resource being viewed, not the screen implementation.
2. Route parameters contain only resource identity or shareable view state.
3. Sensitive or short-lived form data does not appear in URLs.
4. Every route that resolves a resource validates its identifier and has a not-found state.
5. Checkout creates an order before order-specific routes are opened.
6. Existing public ordering links have temporary compatibility adapters while clients migrate.

## Route structure

```text
/home
/search?q=<query>
/categories/:categoryId
/menu/:itemId
/menu/:itemId/customize

/cart
/checkout/address
/checkout/address/new
/checkout/payment
/checkout/coupon

/orders
/orders/:orderId/confirmation
/orders/:orderId/tracking
/orders/:orderId/live-tracking
```

Expo Router route groups such as `(app)`, `(tabs)`, and `(onboarding)` only organise files. They do not appear in the public path.

## Migration map

| Previous path | Current path | How it changed |
| --- | --- | --- |
| `/search` | `/search?q=<query>` | The search term is route state rather than component-only state. |
| `/categories?id=snacks` | `/categories/:categoryId` | The selected category is now a validated resource path parameter. |
| `/menu/:id` | `/menu/:itemId` | The parameter was renamed to make its API meaning explicit. |
| `/ordering/customize?id=:id` | `/menu/:itemId/customize` | Customisation is nested below the menu item it modifies. |
| `/ordering/coupon` | `/checkout/coupon` | Coupon selection is checkout state. |
| `/ordering/addressList` | `/checkout/address` | Address selection is part of a single checkout namespace. |
| `/ordering/addAddress` | `/checkout/address/new` | New address creation explicitly retains checkout context. |
| `/ordering/payment` | `/checkout/payment` | Payment remains within checkout. |
| `/ordering/Confirmation` | `/orders/:orderId/confirmation` | Confirmation uses an ID returned after order creation. |
| `/ordering/trackOrder` | `/orders/:orderId/tracking` | Tracking is tied to a persisted order. |
| `/ordering/liveTraking` | `/orders/:orderId/live-tracking` | The typo was corrected and the order ID added. |

## File-based implementation

The following adapters implement the public paths:

| Public route | Adapter file |
| --- | --- |
| `/search?q=` | `app/(app)/(tabs)/search.tsx` |
| `/categories/:categoryId` | `app/(app)/categories/[categoryId].tsx` |
| `/menu/:itemId` | `app/(app)/menu/[itemId].tsx` |
| `/menu/:itemId/customize` | `app/(app)/menu/[itemId]/customize.tsx` |
| `/checkout/address` | `app/(app)/checkout/address.tsx` |
| `/checkout/address/new` | `app/(app)/checkout/address/new.tsx` |
| `/checkout/payment` | `app/(app)/checkout/payment.tsx` |
| `/checkout/coupon` | `app/(app)/checkout/coupon.tsx` |
| `/orders/:orderId/confirmation` | `app/(app)/orders/[orderId]/confirmation.tsx` |
| `/orders/:orderId/tracking` | `app/(app)/orders/[orderId]/tracking.tsx` |
| `/orders/:orderId/live-tracking` | `app/(app)/orders/[orderId]/live-tracking.tsx` |

Presentational feature screens remain outside `app/`. Route adapters read route state and app state, then pass only the required props to those screen components.

## Navigation flow

```text
Home / Favorites / Search
  -> /menu/:itemId
  -> /menu/:itemId/customize
  -> /cart
  -> /checkout/address
  -> /checkout/payment
  -> create order
  -> /orders/:orderId/confirmation
  -> /orders/:orderId/tracking
  -> /orders/:orderId/live-tracking
```

Payment calls `createOrder()` before navigation. In the current mock implementation it creates an ID in the form `VC########`, persists the order details, clears the cart, and then replaces the payment route with the confirmation route. A real backend must replace this method with an idempotent create-order mutation and use the returned server order ID.

## Route state and local state

### Route state

Use route state only for data that can safely be shared or restored:

- `q`: search query
- `categoryId`: category identity
- `itemId`: menu-item identity
- `orderId`: order identity

The search adapter mirrors its input into `q` with `router.setParams`, so search URLs can be copied, reopened, or restored by the router.

### Protected onboarding state

Phone number, name, and email were removed from onboarding query parameters. `AppState` now keeps a short-lived `registrationDraft` while the user moves through login, OTP, profile, location, and notification screens. Each step redirects to `/login` when the required draft is absent.

The draft is intentionally not written to AsyncStorage. Only completed session data is persisted.

### Persisted mock state

`AppState` persists the signed-in session, cart, favorites, and the most recently created mock order. This lets an order confirmation or tracking URL continue to resolve after an app restart in the frontend-only app.

## Validation and route states

Menu, category, and order adapters validate their dynamic parameter at the route boundary:

- Menu IDs are checked against the catalog.
- Category IDs are checked against the catalog categories.
- Order IDs are checked against the persisted mock order.

A valid but loading resource uses `RouteLoading`. A missing, invalid, or unavailable resource uses `RouteNotFound`. When real API calls are introduced, the same route boundaries should also distinguish cached/stale rendering, retryable errors, and server `404` responses.

## Legacy compatibility

The original `app/(app)/ordering/*` files were retained as temporary redirect adapters:

- Customisation forwards when an old `id` query parameter is available.
- Coupon, address, new-address, and payment routes redirect to their checkout equivalents.
- Old confirmation and tracking links cannot identify an order safely, so they redirect to `/orders` instead of guessing an order.

These compatibility adapters can be removed after analytics confirms that released deep links and saved links no longer use them.

## Backend replacement plan

When APIs are available, keep the route contracts unchanged and replace the mock implementation behind them:

1. Resolve `GET /v1/home` once for the home discovery payload.
2. Use cache keys that include route identity, such as `search:{q}:{page}`, `category:{categoryId}:{page}`, `menu-item:{itemId}`, and `order:{orderId}`.
3. Replace local cart storage with an active backend `cartId`; all checkout screens should operate on that cart.
4. Fetch eligible coupons for the active cart and update the cart totals after applying one.
5. Replace `createOrder()` with an idempotent order mutation. Navigate only after the server returns `orderId`.
6. Fetch tracking data by `orderId`; poll only while live tracking is focused, then stop on blur. Prefer a realtime channel when the backend supports it.

A query-cache library should own request deduplication, stale rendering, retries, invalidation, and offline recovery. Route adapters should not contain HTTP calls or pricing mutation logic.

## Adding a new resource route

1. Add a file under `app/(app)` with a descriptive dynamic segment, for example `stores/[storeId].tsx`.
2. Read and validate `storeId` with `useLocalSearchParams`.
3. Render loading, error, and not-found states before rendering the feature screen.
4. Keep fetches and mutations in a service or repository layer.
5. Navigate using a typed pathname object and the descriptive parameter name.
6. Add a legacy redirect only if a previously released path must remain supported.

## Verification performed

The route migration was checked with:

```powershell
npx tsc --noEmit
npx expo lint
git diff --check
```