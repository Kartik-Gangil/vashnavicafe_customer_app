# Routing Improvements for Production

This document records recommended improvements to the Expo Router route structure. The goals are to make backend integration straightforward, minimise duplicate network calls, support deep links and app restarts, and keep route state suitable for a production customer application.

## Recommended route changes

| Current route | Recommended route | Reason |
| --- | --- | --- |
| `/search` with local query state | `/search?q=<query>` | Makes searches deep-linkable and restorable after an app restart. It also provides a stable key for paginated and cached search results. Debounce user input and fetch only after a meaningful query. |
| `/categories?id=snacks` | `/categories/:categoryId` | A category is a resource, so a path parameter is clearer, simpler to validate, and easier to cache. |
| `/ordering/customize?id=:id` | `/menu/:itemId/customize` | Customisation belongs to a menu item; nesting it under that item makes the resource relationship unambiguous. |
| `/ordering/coupon` | `/checkout/coupon` | Coupon selection is checkout state rather than general ordering state. |
| `/ordering/addressList` | `/checkout/address` | Groups address selection under a consistent checkout flow. |
| `/ordering/addAddress` | `/checkout/address/new` | Makes the parent checkout context explicit. |
| `/ordering/payment` | `/checkout/payment` | Keeps the checkout flow cohesive and easier to protect or resume. |
| `/ordering/Confirmation` | `/orders/:orderId/confirmation` | Confirmation should use a backend-created order identifier so it remains valid after refresh, deep-linking, or a support flow. |
| `/ordering/trackOrder` | `/orders/:orderId/tracking` | Tracking must use a persisted order ID, not current cart or local-only state. |
| `/ordering/liveTraking` | `/orders/:orderId/live-tracking` | Fixes the spelling issue and identifies the specific order being tracked. Keep a temporary redirect if the original deep link has already been released. |
| `/menu/:id` | `/menu/:itemId` | A descriptive parameter name improves readability and makes backend mapping clearer. |

## Recommended route structure

```text
/home
/search?q=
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

Use lowercase kebab-case names for all public route segments. In particular, rename `Confirmation` to `confirmation` and correct `liveTraking` to `live-tracking`.

## Route-state rules

Route parameters should contain only resource identity and shareable view state:

- Use route parameters for values such as `itemId`, `categoryId`, `orderId`, and search query `q`.
- Do not send onboarding data such as `phone`, `name`, and `email` from screen to screen as query parameters. Keep a short-lived registration draft in protected local state, then submit it once registration is complete.
- Validate all resource IDs at the route boundary and display a not-found state when a resource no longer exists or is unavailable.
- Each backend-owned resource route should provide loading, stale-data, error, and not-found states.

## Backend and network-call strategy

### Home

Use one aggregated discovery endpoint, for example `GET /v1/home`, that returns the data required by the Home screen: categories, featured items, offers, and menu highlights. This prevents multiple requests every time the user opens Home.

### Caching

Cache responses using stable keys based on route resources:

- `home`
- `search:{query}:{page}`
- `category:{categoryId}:{page}`
- `menu-item:{itemId}`
- `cart:{cartId}`
- `addresses`
- `order:{orderId}`

Allow cached content to render immediately while silently refreshing stale data. Invalidate only affected keys after mutations such as adding an item, updating quantity, applying a coupon, saving an address, or placing an order.

### Cart and checkout

Introduce a backend-managed active `cartId`. The `/cart` route should resolve this cart and all checkout screens should work against it. This allows checkout to survive application restarts and to be resumed on another signed-in device.

Coupons should be fetched as eligible offers for the active cart. Applying a coupon should update the cart through a mutation and return refreshed prices, discounts, taxes, and payable total; avoid showing an alert followed by navigation without updating cart data.

### Payment and order creation

When payment is submitted, create the order with an idempotency key. Navigate to `/orders/:orderId/confirmation` only after the backend returns the created order ID. This prevents duplicate orders if the user retries after a timeout or connectivity failure.

### Order tracking

Fetch order status using the order ID. Start polling only while `/orders/:orderId/live-tracking` is focused, and stop polling when the screen is blurred or closed. Prefer WebSocket, server-sent events, or push notifications when the backend can support them.

## Implementation notes

- Keep API queries and mutations in a service/repository layer rather than route adapters or presentational screens.
- Use a query-cache library suitable for React Native to handle deduplication, retries, stale times, mutation invalidation, and offline recovery.
- Prefetch a menu item's details when a user presses or hovers over a list item when feasible; do not prefetch the entire catalogue.
- Prevent duplicate request fan-out by sharing cached queries between Home, Search, Categories, Cart, and menu-detail screens.
- Add temporary redirects for renamed public routes until old deep links are retired.
- Correct the `â€”` encoding artifact in `DOCS/routing.md` to an em dash or a plain hyphen.
