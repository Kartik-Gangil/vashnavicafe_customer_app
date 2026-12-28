# Deviations — RN behavior → Flutter behavior

| # | RN Behavior | Flutter Behavior | Decision ID |
|---|---|---|---|
| D-01 | Onboarding registration at `/profile` (query params phone/name/email) | Renamed to `/register`; draft held in memory, never in URL | §2 (conflict resolution) |
| D-02 | Permission routes `/location`, `/notifications` | Renamed to `/permissions/location`, `/permissions/notifications` | §2 (future notifications inbox collision) |
| D-03 | RN tabs: Home, Search, Categories, Offers, Profile (visible); Cart/Orders/Favorites hidden | Flutter tabs: Home, Search, Cart, Orders (4 visible); Profile via avatar | D-02 |
| D-04 | RN theme colors: primary `#FF6A00`, secondary `#222222`, text `#666666`, background `#FFFFFF` | Flutter tokens: primary `#FF6A00`, secondary `#111827`, textPrimary `#1F2937`, textSecondary `#6B7280`, background `#FFFFFF`, surface `#F9FAFB`, border `#E5E7EB` | D-10 |
| D-05 | RN spacing: screen 20, input 13, radius 7 | Flutter tokens: xs 4, sm 8, md 12, lg 16, xl 24, xxl 32; radius sm 8, md 12, lg 16, full 999 | D-10 |
| D-06 | Legacy `/ordering/*` redirect adapters kept in RN | Dropped in Flutter (fresh install) | §2 |
| D-07 | RN `AppState` persisted to AsyncStorage key `vaishnavi-customer-state` | Flutter: session → `flutter_secure_storage`; cart/favorites/lastOrder → `shared_preferences`; adds `schemaVersion` | §3.5 |
| D-08 | RN `useCatalog()` / `useOrders()` hooks | Flutter: Riverpod providers returning `ViewState<T>` | Phase 3 |
| D-09 | RN `createOrder()` id `VC` + 8 digits from `Date.now()` | Flutter: same id format `VC` + 8 digits | parity |
| D-10 | RN cart merge: `addCartItems` appends, existing item increments quantity | Flutter: same behavior (merge by food.id, increment qty) | parity |
| D-11 | RN `OtpScreen` resend countdown starts at 25s | Flutter: 30s resend countdown | D-01 |
| D-12 | RN valid OTP `243891` | Flutter: same valid OTP `243891` | parity |
| D-13 | RN phone validation `^\d{10}$` | Flutter: 10 digits, first digit 6–9, fixed `+91` | D-01 |
| D-14 | RN `ProfileForm` validation: name ≥ 2, email optional valid format | Flutter: name 2–50 chars (letters, spaces, ., ', -), email optional valid format, DOB DD/MM/YYYY not future | D-15 |
| D-15 | RN `createOrder` called on payment; clears cart, coupon, coins on success | Flutter: same; idempotency key (UUID) per checkout attempt | Phase 5 |
| D-16 | RN categories screen used for both "all categories" and category listing | Flutter: `/categories` (all) and `/categories/:categoryId` (listing) | §4 route map |
