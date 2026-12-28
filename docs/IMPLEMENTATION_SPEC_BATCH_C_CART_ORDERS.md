# Implementation Spec: Batch C — Cart & Orders Screens

**Status:** Ready for Codex implementation  
**Folder:** `lib/features/cart/`, `lib/features/orders/`  
**Target screens:** CartRoute (`/cart`), OrdersRoute (`/orders`)  
**Dependencies:** `pricing.dart` (`computeBill`, `defaultPricingConfig`, `Bill`), `cart_item_row.dart`, `order_status_card.dart`, `order_header.dart`, `coupon_card.dart`, `coin_badge.dart`

---

## 1. Cart Screen — `lib/features/cart/screens/cart_screen.dart`

### Route registration
Replace `CartRoute` placeholder in `app_router.dart` with real widget import.

### Layout structure
```
AppScaffold(
  title: AppStrings.myCart,
  stickyFooter: CartTotalBar,  // bottom bar always visible
  child: ContentFrame(
    child: Column([
      if (cart.isEmpty)
        EmptyState(icon: shopping_cart_outlined, title: yourCartIsEmpty, subtitle: looksLikeYouHaventAddedAnything, button: exploreMenu -> /home)
      else
        ListView.builder(
          itemBuilder: CartItemRow(
            item: cartItem,
            onQuantity: (qty) => ref.read(appStateProvider.notifier).updateQuantity(foodId, qty),
            onRemove: () => ref.read(appStateProvider.notifier).removeFromCart(foodId),
          )
        )
    ])
  )
)
```

### CartTotalBar (sticky footer)
```
Container(padding: 16, decoration: BoxDecoration(color: white, boxShadow: [shadow]),
  child: Column(mainAxisSize: min, children: [
    Row: [Text itemTotal, Spacer, Text itemTotalPrice.rupee]
    Row: [Text packagingFee, Spacer, Text ₹10]
    Row: [Text deliveryFee, Spacer, Text deliveryWaived ? FREE : ₹40]
    Row: [Text discount, Spacer, Text -₹XX]  // if coupon applied
    Row: [Text coinDiscount, Spacer, Text -₹XX]  // if coins redeemed
    Row: [Text gst, Spacer, Text ₹XX]
    Divider
    Row: [Text toPay (bold, primary color), Spacer, Text toPayAmount.rupee (bold, large)]
    AppButton(text: proceedToCheckout, onPressed: goto checkoutAddress, fullWidth: true)
  ])
)
```

### Pricing computation
Use `computeBill(itemTotal: Money(totalPaise), cfg: defaultPricingConfig())` where `totalPaise = cart.fold(0, (sum, e) => sum + e.lineTotal)`.
- `deliveryWaived` → show FREE instead of ₹40 when itemTotal >= ₹299.
- GST 5% shown as separate line.
- `toPay` is final amount.

### Coins (D-11)
- Coins earned = itemTotal.rupees ~/ 10 (1 coin per full ₹10).
- Min 20 coins to redeem. 1 coin = ₹1.
- UI: `CoinBadge` showing available coins near total or in header.

### Behavior
- Quantity stepper min 1, max 10 (`AppConfig.maxQtyPerLine`).
- Remove shows `ConfirmDialog` or inline undo snackbar (`AppSnackBar`).
- Cart count badge in `AppBottomNav` reflects `appStateProvider.cart.length`.

---

## 2. Orders Screen — `lib/features/orders/screens/orders_screen.dart`

### Route registration
Replace `OrdersRoute` placeholder.

### Layout structure
```
AppScaffold(
  title: AppStrings.myOrders,
  child: Column([
    SegmentedControl: [all, ongoing, completed, cancelled]  // app_segmented_control.dart
    SizedBox(16)
    Expanded(child: ListView.builder(itemBuilder: OrderCard))
  ])
)
```

### OrderCard
```
Container(margin: bottom 12, decoration: surface bg + borderRadius md,
  child: Column(crossAxisAlignment: start, children: [
    OrderHeader(orderId: order.id, date: order.date, statusChip: statusChip(order.status))
    SizedBox(12)
    ...order.items.map((item) => ListTile(leading: image, title: name, subtitle: size+spice, trailing: qty×price))
    Divider
    Row: [Text total, Spacer, Text total.rupee (bold)]
    SizedBox(12)
    Row buttons:
      if ongoing: trackOrder -> /orders/:id/tracking, cancelOrder -> confirm dialog
      if completed: reorder -> add items back to cart + goto /home
  ])
)
```

### Status chip colors (from `status_chip.dart`)
- placed/accepted/preparing/ready/riderAssigned/outForDelivery → primary or warning
- delivered → success
- cancelled → danger

### Behavior
- Load orders from `appStateProvider.latestOrder` (mock) — for now show single order or empty state.
- Reorder: `ref.read(appStateProvider.notifier).addCartItems([...])` then `context.go('/home')`.
- Cancel: `ConfirmDialog(title: 'Cancel order?', onConfirm: () { update status to cancelled; context.pop(); })`.

### Responsive
- Orders list full width phone; ContentFrame (max 640) tablet.
- Segmented control scrolls horizontally on narrow phones if needed.

---

## 3. Acceptance criteria

- [] Cart computes item total, packaging ₹10, delivery ₹40 (FREE ≥₹299), GST 5%, toPay.
- [] Cart empty state shows explore menu button navigating to /home.
- [] Quantity update persists in Riverpod state and updates footer totals.
- [] Remove item shows snackbar with undo option.
- [] Orders screen lists orders with status chips and correct colors.
- [] Reorder adds items to cart and navigates home.
- [] Track order navigates to `/orders/:orderId/tracking`.
- [] Responsive: footer sticky, content ≤640dp tablet, no overflow.
