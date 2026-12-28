# Implementation Spec: Batch D — Food Details, Customize & Checkout Screens

**Status:** Ready for Codex implementation  
**Folder:** `lib/features/food/`, `lib/features/checkout/`  
**Target screens:** MenuItemRoute (`/menu/:itemId`), CustomizeRoute (`/menu/:itemId/customize`), CheckoutAddressRoute, AddAddressRoute, PaymentRoute, CouponRoute, OrderConfirmationRoute, OrderTrackingRoute  
**Dependencies:** `food_card.dart`, `quantity_stepper.dart`, `app_chip.dart`, `coupon_card.dart`, `coin_badge.dart`, `confirm_dialog.dart`, `app_bottom_sheet.dart`, `pricing.dart`

---

## 1. Food Details Screen — `lib/features/food/screens/menu_item_screen.dart`

### Route registration
Replace `MenuItemRoute` placeholder. Accepts `itemId` path param.

### Layout structure
```
Scaffold(
  body: CustomScrollView(slivers: [
    SliverAppBar(expanded: true, flexibleSpace: image network, pinned: true),
    SliverToBoxAdapter(child: ContentFrame(child: Column([
      Text(name, h2), SizedBox(8),
      Row: [rating star, reviews text, category chip],
      SizedBox(16),
      Text(description, body),
      SizedBox(24),
      // Customize section
      Text customizeYourOrder (h3),
      SizedBox(12),
      // Quantity
      Row: [Text chooseQuantity, Spacer, QuantityStepper],
      SizedBox(16),
      // Spice
      Row: [Text spiceLevel, ...AppChip Mild/Medium/Spicy],
      SizedBox(16),
      // Extras
      Text addExtras (h3),
      Wrap of AppChip for extras (from item description or hardcoded ["Extra cheese", "Extra paneer"]),
      SizedBox(24),
      // Total
      Row: [Text total (bold), Spacer, Text price.rupee (primary, large)],
      SizedBox(16),
      AppButton(text: addToCart, onPressed: addToCart, fullWidth: true),
      SizedBox(32),
    ])))
  ])
)
```

### Behavior
- Load item via `ref.read(catalogRepositoryProvider).getItem(itemId)` — show `SkeletonBox` while loading, `ErrorState` on failure.
- Quantity default 1, range 1–10.
- Spice selection: Mild/Medium/Spicy chips, default Mild.
- Extras: hardcoded list (e.g., Extra cheese ₹20, Extra paneer ₹30); each adds to price.
- Total = basePrice × quantity + extras sum.
- Add to cart: `ref.read(appStateProvider.notifier).addCartItems([CartItem(food: item, quantity, size, spice, extras)])` then `context.go('/cart')` or show snackbar "Added to cart".

### Responsive
- Image height: 200 phone, 300 tablet.
- Content centered max 640 tablet.
- Buttons full width phone, max 500 tablet centered.

---

## 2. Customize Screen — `lib/features/food/screens/customize_screen.dart`

### Route registration
Replace `CustomizeRoute` placeholder. Accepts `itemId`.

### Layout
Similar to food details but full-screen bottom sheet or dedicated page:
- Item image + name at top.
- Quantity stepper.
- Spice chips.
- Extras list with checkboxes.
- "Add to Cart" button at bottom sticky.

Reuse patterns from menu_item_screen. Can be implemented as `showModalBottomSheet` using `AppBottomSheet` wrapper or a full route. Prefer full route for tablets.

---

## 3. Checkout Address Screen — `lib/features/checkout/screens/checkout_address_screen.dart`

### Route registration
Replace `CheckoutAddressRoute` placeholder.

### Layout
```
AppScaffold(title: selectAddress, stickyFooter: proceed button)
  child: Column([
    List of saved addresses from addressRepository (mock returns empty or sample)
      each: AddressCard(label, name, address, phone, pincode, radio selected, onTap: select)
    SizedBox
    TextButton(addNew) -> /checkout/address/new
    if empty: EmptyState
  ])
```

### Behavior
- Select address: store selected address id in local state; enable proceed button.
- Proceed: `context.go('/checkout/payment')` with selected address passed via query or state.
- Add New: navigates to add address form.

### Add Address Screen
Fields: label (Home/Office/Other chip), name, phone (10-digit validation), address line, pincode (6 digits).
Save: `ref.read(addressRepositoryProvider).saveAddress(...)` then pop back.

---

## 4. Checkout Payment Screen — `lib/features/checkout/screens/payment_screen.dart`

### Route registration
Replace `PaymentRoute` placeholder.

### Layout
```
AppScaffold(title: payment)
  child: Column([
    List of payment methods: UPI, Card, Cash on Delivery (radio tiles with icons)
    SizedBox
    Order summary card (item total, packaging, delivery, discount, gst, toPay)
    SizedBox
    AppButton(text: pay / placeOrder, onPressed: placeOrder)
  ])
```

### Behavior
- Payment method selection: UPI/Card/COD radio.
- Place order: `ref.read(appStateProvider.notifier).createOrder()` returns Order; on success `context.go('/orders/${order.id}/confirmation')`.
- Show `ConfirmDialog` if cart empty.

---

## 5. Checkout Coupon Screen — `lib/features/checkout/screens/coupon_screen.dart`

### Route registration
Replace `CouponRoute` placeholder.

### Layout
- List of available offers from catalog (mock: 3 coupons).
- Each: CouponCard with title, subtitle, code, onSelected.
- On select: apply coupon, store discount, pop back with result.

---

## 6. Order Confirmation Screen — `lib/features/checkout/screens/order_confirmation_screen.dart`

### Route registration
Replace `OrderConfirmationRoute` placeholder. Accepts `orderId`.

### Layout
- Big checkmark icon (success green).
- Text: orderConfirmed.
- Order summary: order id, date, items, total.
- Buttons: trackOrder -> /orders/:id/tracking, backToHome -> /home.

---

## 7. Order Tracking Screen — `lib/features/checkout/screens/order_tracking_screen.dart`

### Route registration
Replace `OrderTrackingRoute` placeholder. Accepts `orderId`.

### Layout
- OrderHeader with status.
- Vertical timeline using OrderStatusCard for stages: placed, accepted, preparing, ready, riderAssigned, outForDelivery, delivered.
- Current stage highlighted (primary), done stages (success), pending (textSecondary).
- Buttons: contactSupport, cancelOrder (if still placed/accepted).

---

## 8. Acceptance criteria

- [] Food details loads item, shows image/name/rating/description, customize options, total.
- [] Add to cart from food details works and navigates to cart.
- [] Checkout address: select/saved/add new flows work.
- [] Payment: UPI/Card/COD selection; place order creates order via StateNotifier.
- [] Coupon: select offer, apply discount.
- [] Confirmation: shows order details, track/home buttons.
- [] Tracking: timeline shows correct stages, current highlighted.
- [] Responsive: all screens ≤640dp tablet, portrait phone, text scale clamp 1.3×.
- [] Error states use ErrorState widget; loading uses SkeletonBox/RouteLoading.
