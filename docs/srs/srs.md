# SRS-01: Customer App

**Project:** Vaishnavi Café & Restaurant — Food Ordering & Delivery Platform **Document:** SRS-01 Customer App (mobile, Flutter) **Version:** 0.1 (Draft) · **Status:** Draft · **Date:** 27 Nov 2026 **Prepared by:** Kartik · **Reviewed by:** TBD **Parent document:** SRS-00 Shared Foundation (business rules BR-1 to BR-10, design tokens, conventions) **Sources:** Architecture & Design PDF (IA, user flow, screen inventory, UX flow); design Parts 1–6 (Auth, Home & Discovery, Food Ordering, Checkout & Delivery, Orders & Rewards, Profile & Support); SRS-00 decisions.

## Revision History

| Version | Date | Author | Change |
| --- | --- | --- | --- |
| 0.1 | 27 Nov 2026 | Kartik | First full draft of Customer App requirements |

## 0. Scope Lock — How This Document Controls the Work

1. **Every requirement has a unique ID** in the form `CUS-<MODULE>-<NNN>` (functional) or `CUS-NFR-<AREA>-<NNN>` (non-functional). **If a piece of work has no ID, it is not in scope.**
2. **Priority (MoSCoW):** **Must** and **Should** = MVP release. **Could** = only if time remains, never at the cost of a Must/Should. **Won't** = explicitly out of this release (see §22).
3. Each row reads as "The app shall…". The last column is the **acceptance criteria (AC)**: a tester must be able to pass or fail it without asking anyone.
4. **\[IA\]** marks behaviour that depends on the backend and is an *interface assumption* to be confirmed in the backend phase. The frontend builds against a mocked API for these.
5. **Change control:** any new or changed work needs a change request `CR-<NN>` approved by the product owner. Approved CRs get a new ID here and bump the version. Developers must not build features without an ID.
6. **Golden rule per requirement:** who (the Customer), what (the shall), when/conditions (preconditions in the module intro), failure (the error/edge rows), verification (the AC).

## 1. Overview

**Purpose.** The Customer App lets a customer of Vaishnavi Café & Restaurant discover the menu, customise and order food, pay, track the delivery and manage their account, rewards and support.

**Users.** *Customer (registered):* full access to own data. *Guest (not logged in):* can only see Splash, Login, OTP and Registration. (Whether guests may browse the menu is open question OQ-3; until resolved, login is required before Home, matching the approved user flow.)

**Platform.** Android 8+ and iOS 15+ phones (tablets supported through responsive layout). Flutter (Dart). Visual rules are in `design.md` (customer app).

**Operating assumption.** Single restaurant, many customers (BR-1). The app talks only to the backend API **\[IA\]**; it never talks to the rider app or POS directly.

**Module index**

| Module | Name | Screens (PDF inventory #) | Source |
| --- | --- | --- | --- |
| AUTH | Authentication & registration | Splash (1), Login (2), OTP (3), Registration | PDF, Part 1 |
| PERM | Permissions | Location, Notification | Part 1 |
| HOME | Home | Home (4) | PDF, Part 2 |
| SRCH | Search | Search (5), Results | Part 2 |
| CAT | Categories & listing | Category listing (6) | Part 2 |
| OFR | Offers | Offer listing (7) | Part 2 |
| FAV | Favorites | Favorite items (21) | Part 2 |
| FOOD | Food details & customization | Food details (8), Customization sheet (9) | Part 3 |
| CART | Cart | Cart (10) | Part 3 |
| CPN | Coupons | Apply coupon | Part 3 |
| COIN | Reward coins | Use coins, Reward coins (20) | Parts 3, 5 |
| ADDR | Address management | Address management (19) | Part 4 |
| CHK | Checkout | Checkout (11) | Part 4 |
| PAY | Payment | Payment (12) | Part 4 |
| ORD | Order confirmation & tracking | Confirmation (13), Tracking (14), Delivery map (15), Delivered (16) | Part 4 |
| HIST | Order history, details, reorder | Order history (22), Order details (23), Repeat order | Part 5 |
| RATE | Rating & review | Rating (17) | Part 5 |
| NTF | Notifications | Notifications (24) | Part 5 |
| PROF | Profile | Profile (18), Edit profile, Payment methods | Part 6 |
| SET | Settings & account | Settings (26), Logout | Part 6 |
| SUP | Support, FAQ, About | Support chat (25), FAQ, About Us | Part 6 |
| GEN | Global behaviour | All screens | SRS-00 |

## 2. Authentication & Registration (AUTH)

**Preconditions:** app installed; internet available. **Postcondition:** user holds a valid session and a profile exists.

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-AUTH-001 | On launch the app shall show the Splash screen (logo, tagline) while it checks for a stored session and loads app config. | Must | Splash visible ≥ 1 s and ≤ 3 s beyond config response. No stored session → Login. Valid session → Home. If config call fails, app continues with cached config. |
| CUS-AUTH-002 | The Login screen shall accept a 10-digit Indian mobile number with a fixed +91 prefix. | Must | Continue is disabled until exactly 10 digits are entered and the first digit is 6–9. Non-numeric characters cannot be typed. |
| CUS-AUTH-003 | The Login screen shall show Terms & Conditions and Privacy Policy links. | Must | Each link opens its page in-app; back returns to Login with the number kept. |
| CUS-AUTH-004 | Tapping Continue shall request an OTP and show a loading state. | Must | Button shows spinner and is disabled until the response. On success the OTP screen opens showing the entered number. |
| CUS-AUTH-005 | The OTP screen shall provide 6 single-digit boxes with a numeric keypad, auto-advance, backspace support and paste of a 6-digit code. | Must | Typing 6 digits fills all boxes; pasting "123456" fills all; backspace moves to the previous box. |
| CUS-AUTH-006 | The app shall auto-submit the OTP when the 6th digit is entered. | Must | No extra tap required; a loading state is shown during verification. |
| CUS-AUTH-007 | The app shall support OTP autofill from SMS (Android SMS Retriever, iOS one-time-code). | Should | With a supported SMS, boxes fill without manual typing. |
| CUS-AUTH-008 | The OTP screen shall show a resend countdown (30 s); Resend is enabled only when it reaches 0. | Must | Countdown shows mm:ss; Resend tap restarts the countdown and sends a new OTP; old OTP stops working **\[IA\]**. |
| CUS-AUTH-009 | The app shall limit OTP resends to 3 per 15 minutes **\[IA\]**. | Should | 4th resend attempt shows "Too many attempts, try again later" with remaining wait time. |
| CUS-AUTH-010 | On an incorrect OTP the app shall show an inline error and clear the boxes. | Must | Message "Incorrect OTP"; focus returns to box 1; user can retry. |
| CUS-AUTH-011 | After 5 consecutive wrong OTPs the app shall block further attempts for 15 minutes **\[IA\]**. | Should | Locked message shows; Continue/verify disabled until the lock ends. |
| CUS-AUTH-012 | On an expired OTP (5 minutes) the app shall show "OTP expired" and enable Resend. | Must | Expired code returns the expiry message; Resend works. |
| CUS-AUTH-013 | On successful verification of an existing user the app shall go straight to Home (skipping registration and permission screens already completed). | Must | Existing user lands on Home within 1 s of success. |
| CUS-AUTH-014 | On successful verification of a new user the app shall open the Registration screen. | Must | New number → Registration. |
| CUS-AUTH-015 | Registration shall collect Full Name (required), Email (optional), Date of Birth (optional). | Must | Name 2–50 chars, letters, spaces and . ' - only. Email must be valid format if entered. DOB via date picker, DD/MM/YYYY, cannot be in the future. Continue disabled until Name is valid. |
| CUS-AUTH-016 | Registration shall save the profile and continue to the permission screens. | Must | On success profile exists on the account. On failure an error with Retry shows and all inputs are kept. |
| CUS-AUTH-017 | Back from OTP shall return to Login with the number retained; Registration shall not allow going back to OTP. | Must | OTP back keeps the number. System back on Registration asks "Exit sign-up?" and, if confirmed, logs the user out. |
| CUS-AUTH-018 | If the OTP request or verification fails because of no network or a server error, the app shall show an error with Retry and stay on the same screen. | Must | No navigation occurs; Retry repeats the same call; entered values kept. |
| CUS-AUTH-019 | The session token shall be stored in secure storage (Keychain / Keystore) and the user shall stay logged in until logout or session expiry. | Must | Killing and reopening the app keeps the user logged in; no token appears in logs or plain storage. |
| CUS-AUTH-020 | On an expired or revoked session the app shall return to Login without losing the cart. | Must | After re-login the cart contents are intact. |

## 3. Permissions (PERM)

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-PERM-001 | After first registration/login the app shall show a Location permission screen with "Use Current Location" and "Skip for Now". | Must | Shown once per install; not shown again on later logins. |
| CUS-PERM-002 | If location is granted the app shall detect the position and set it as the delivery location shown on Home. | Must | Home header shows area name (e.g. locality) within 5 s; failure to resolve shows "Set delivery location". |
| CUS-PERM-003 | If location is denied or skipped the app shall continue normally and prompt for a delivery location where needed. | Must | Home header shows "Set delivery location"; tapping opens address selection (CUS-ADDR). |
| CUS-PERM-004 | The app shall show a Notification permission screen with "Allow Notifications" and "Not Now". | Must | Allow triggers the OS prompt; Not Now continues to Home. |
| CUS-PERM-005 | After "Not Now" the app shall not re-ask more than once every 30 days. | Should | A reminder card in Settings can be used; no repeated modal within 30 days. |
| CUS-PERM-006 | Settings shall show current permission status and open the OS settings when the user taps Manage or Location. | Must | Denied permission → tap opens OS app settings. |
| CUS-PERM-007 | A permission denied at OS level shall never block ordering. | Must | With both permissions denied, a user can complete an order by entering an address manually. |

## 4. Home (HOME)

**Preconditions:** logged in. Home data is loaded from the backend **\[IA\]**.

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-HOME-001 | The Home header shall show the delivery location (tappable), a notification bell with unread count, and the profile avatar. | Must | Location tap opens address selection; bell opens Notifications; avatar opens Profile. Count shows 9+ above 9. |
| CUS-HOME-002 | Home shall show a search bar that opens the Search tab. | Must | Tap navigates to Search with keyboard open. |
| CUS-HOME-003 | Home shall show a banner carousel (up to 5 banners). | Should | Auto-scrolls every 4 s, swipeable, tap opens the linked item/category/offers; hidden if there are no banners. |
| CUS-HOME-004 | Home shall show Top Categories (horizontal list) with "View All". | Must | Tap on a category opens its listing; View All opens Categories. |
| CUS-HOME-005 | Home shall show "Popular Near You" food cards with name, meta, rating, price and add button, plus "View All". | Must | Add button follows CUS-FOOD-002; card tap opens Food details. |
| CUS-HOME-006 | Home shall show a Today's Special section. | Should | Section hidden if no special is set in POS. |
| CUS-HOME-007 | Home shall show a Reorder section with the items of the customer's most recent delivered orders (max 3). | Should | Hidden if no delivered orders; tap opens Repeat Order (CUS-HIST). |
| CUS-HOME-008 | Home shall provide an entry to Offers (strip or "View All"). | Must | Entry opens the Offers screen. |
| CUS-HOME-009 | Home shall support pull-to-refresh and show skeletons while loading. | Must | Refresh reloads all sections; skeletons match final layout. |
| CUS-HOME-010 | A failure in one Home section shall not break the others. | Must | The failed section shows a small Retry; other sections stay visible. |
| CUS-HOME-011 | Home shall show last loaded data immediately on reopen and refresh in the background. | Should | Cached content appears within 1 s; stale content is replaced silently. |
| CUS-HOME-012 | When the restaurant is closed Home shall show a "We're Closed" banner with reopening time (BR-9). | Must | Banner visible; browsing still works; checkout is blocked by CUS-CHK-004. |

## 5. Search (SRCH)

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-SRCH-001 | The Search tab shall show a search field and the last 10 recent searches (device-local, newest first, no duplicates) with Clear All. | Must | Searching the same term twice stores it once; Clear All empties the list. |
| CUS-SRCH-002 | Search shall show Trending Searches from the backend. | Should | Tap runs that search; section hidden if the list is empty **\[IA\]**. |
| CUS-SRCH-003 | Search shall run after at least 2 characters (debounced 300 ms) or on keyboard submit. | Must | Typing "p" does not search; "pa" triggers one request after 300 ms of no typing. |
| CUS-SRCH-004 | Search shall match item name, category and description keywords **\[IA\]**. | Must | "momos" returns all momos items; matching is case-insensitive. |
| CUS-SRCH-005 | Results shall list image, name, meta, rating with count, price and add button. | Must | Layout matches the design; add button follows CUS-FOOD-002. |
| CUS-SRCH-006 | Results shall offer filter chips (All + categories) and a filter sheet: Veg only, Rating 4.0+, Sort (Relevance default, Price low to high, Price high to low, Rating). | Should | Applying filters updates results; a clear/reset action restores defaults. |
| CUS-SRCH-007 | When nothing matches the app shall show an empty state with "Clear search" and "Browse Categories". | Must | Empty state shown for zero results; actions work. |
| CUS-SRCH-008 | On network or server failure Search shall show an error with Retry while recent searches remain visible. | Must | Offline → error state; Retry repeats the request. |
| CUS-SRCH-009 | Search input shall be trimmed, limited to 50 characters and sent safely encoded. | Must | Leading/trailing spaces ignored; characters like < > & do not break the screen. |
| CUS-SRCH-010 | Results shall load in pages of 20 with infinite scroll. | Should | Scrolling to the end loads the next page; end of list shows no spinner. |

## 6. Categories & Listing (CAT)

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-CAT-001 | The Categories screen shall show all active categories as a grid with image, name and item count. | Must | Columns follow `design.md` (2/3/4+ by screen size); tap opens the listing. |
| CUS-CAT-002 | The category listing shall show the category title, filter chips (All, Veg and sub-filters from the backend) and food cards. | Must | Chip selection filters the list without leaving the screen. |
| CUS-CAT-003 | The listing shall paginate (20 per page) with infinite scroll. | Must | Next page loads at the end of the list; failure shows an inline Retry. |
| CUS-CAT-004 | The listing shall support the same sort options as Search. | Should | Sort applies to the current filter. |
| CUS-CAT-005 | Categories with no available items shall be hidden from Categories and Home. | Should | A category whose items are all unavailable does not appear. |
| CUS-CAT-006 | An empty listing after filtering shall show an empty state with "Clear filters". | Must | Action resets chips to All. |

## 7. Offers (OFR)

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-OFR-001 | The Offers screen shall list active offers for the customer: title, condition, code and a "Use Code" button. | Must | Only currently valid offers appear. |
| CUS-OFR-002 | Offers the customer cannot use (expired, already used, first-order-only for an existing customer) shall not be shown **\[IA\]**. | Must | A customer with past orders does not see a first-order offer. |
| CUS-OFR-003 | "Use Code" shall apply the coupon if the cart has items; otherwise copy the code and show "Add items to use this offer". | Should | With items → opens Cart with the coupon applied or the reason it failed. Empty cart → code copied, toast shown. |
| CUS-OFR-004 | Each offer shall provide a T&C view. | Should | T&C opens in a bottom sheet with the full terms text. |
| CUS-OFR-005 | A birthday offer shall be shown during the customer's birthday week if a DOB is saved. | Could | Appears only with DOB present; hidden otherwise. |
| CUS-OFR-006 | With no offers the screen shall show an empty state. | Must | "No offers right now" with a Back to Home action. |

## 8. Favorites (FAV)

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-FAV-001 | The customer shall be able to favorite or unfavorite an item with a heart on Food details. | Must | Heart updates instantly; if the request fails it reverts and shows a toast. |
| CUS-FAV-002 | The Favorites screen (Profile > My Favorites) shall list favorites with image, name, meta, price, heart and add button. | Must | Order is newest first; add button follows CUS-FOOD-002. |
| CUS-FAV-003 | Favorites shall have an Edit mode to remove several items. | Should | Selecting items and confirming removes them. |
| CUS-FAV-004 | Favorited items that are unavailable shall show "Unavailable" and a disabled add button. | Should | Item stays listed; add disabled. |
| CUS-FAV-005 | With no favorites the screen shall show an empty state with "Browse Foods". | Must | Action opens Home. |
| CUS-FAV-006 | Favorites shall be stored on the account and appear on any device the customer logs into **\[IA\]**. | Must | Favorite on device A is visible after login on device B. |

## 9. Food Details & Customization (FOOD)

**Preconditions:** logged in; menu data and item options are configured in POS **\[IA\]**.

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-FOOD-001 | Food details shall show an image carousel with position indicator (e.g. 1/4), veg/non-veg badge, name, rating with review count, preparation time, price, description, and "About" chips (pieces, calories, tags) when provided. | Must | All fields render; missing optional fields (calories, tags) leave no empty gaps. |
| CUS-FOOD-002 | **Quick add:** tapping the add button on any food card shall add the default variant (quantity 1) directly if the item has no required options; if it has required options it shall open the Customization sheet. | Must | Simple item → added + snackbar. Item with a required portion → sheet opens instead. |
| CUS-FOOD-003 | The Food details footer shall show the price and a primary action: "Customize" for items with options, otherwise "Add to Cart". | Must | Action label matches the item type. |
| CUS-FOOD-004 | Food details shall provide a favorite heart (CUS-FAV-001) and a share action. | Must | Heart works per FAV. Share opens the OS share sheet with item name and link. |
| CUS-FOOD-005 | An item marked unavailable in POS shall appear greyed with an "Unavailable" label and all add/customize actions disabled. | Must | Cannot be added from any screen (Home, Search, Category, Favorites, Reorder). |
| CUS-FOOD-006 | The Customization bottom sheet shall show the option groups configured for the item: portion/quantity size (required, one default preselected, each with its price), spice level (Mild / Medium / Spicy), serving style (Steamed / Fried / Tandoori), and extras (multi-select, each with price). | Must | Only groups configured for the item appear; default selections are applied on open. |
| CUS-FOOD-007 | The sheet shall enforce each group's rules (required, minimum, maximum selections) and disable Add to Cart until all required groups are valid. | Must | Missing required group → button disabled and the group is highlighted. |
| CUS-FOOD-008 | The sheet total shall update instantly as options change: line price = (portion price + selected extras) × quantity. | Must | 8 pcs ₹80 + Extra Schezwan Chutney ₹15 + Extra Green Chutney ₹15 = ₹110 for quantity 1. |
| CUS-FOOD-009 | The sheet shall include a quantity stepper (default 1, min 1, max 10, max configurable **\[IA\]**). | Should | Stepper cannot go below 1 or above the max; total updates. |
| CUS-FOOD-010 | After Add to Cart the app shall confirm with "Added to Cart", the item summary and price, and the actions "Go to Cart" and "Continue Shopping". | Must | Cart badge count increases; both actions work. |
| CUS-FOOD-011 | The confirmation shall show "You might also like" (up to 3 items from the backend) with quick-add. | Should | Section hidden if none returned. |
| CUS-FOOD-012 | Adding an item with identical options to one already in the cart shall increase that line's quantity instead of creating a second line. | Must | Same item + same options → one line, quantity +1 (up to the max). |
| CUS-FOOD-013 | If the item became unavailable or its price changed at the moment of adding, the app shall show a message and leave the cart unchanged until the customer confirms. | Must | Message names the item and the new price; no silent price change. |

## 10. Cart (CART)

**Preconditions:** at least one item added. **Postcondition:** a valid cart ready for checkout.

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-CART-001 | The Cart tab shall show a badge with the total item quantity (9+ above 9). | Must | Badge updates immediately on add/remove; hidden at 0. |
| CUS-CART-002 | The Cart header shall show the delivery address with a Change action. | Must | Change opens address selection; selected address updates the header. |
| CUS-CART-003 | Each cart line shall show image, name, option summary (e.g. "8 pcs · Steamed"), line price, quantity stepper and a delete icon. | Must | Stepper min 1, max 10; delete removes the line. |
| CUS-CART-004 | Deleting a line shall show an Undo snackbar for 5 seconds. | Should | Undo restores the line with its options. |
| CUS-CART-005 | The cart shall persist across app restarts and logout/login (stored locally and synced to the account **\[IA\]**). | Must | Close and reopen → same cart. |
| CUS-CART-006 | The Bill shall show Item Total, Packaging Fee, Delivery Fee (struck-through with FREE when waived), Discount, Coin Discount, GST, and To Pay. | Must | To Pay = Item Total + Packaging + Delivery + GST − Discount − Coin Discount, to the paisa, matching backend totals. |
| CUS-CART-007 | Fees shall follow BR-5: packaging ₹10; delivery ₹40 and free when Item Total ≥ ₹299. Values shall come from backend config, never hardcoded **\[IA\]**. | Must | Item Total ₹298 → delivery ₹40; ₹299 → FREE. Changing config changes the app without a release. |
| CUS-CART-008 | GST shall be calculated by the backend and shown as its own line **\[IA\]**. | Must | The app performs no tax calculation; shows the returned value. |
| CUS-CART-009 | A savings banner "You saved ₹X on this order" shall show when discounts, coins or free delivery reduce the bill. | Should | Amount = sum of savings; hidden when 0. |
| CUS-CART-010 | The cart shall provide a Special Instructions field (max 200 characters, with counter). | Should | Text is sent with the order and shown to POS. |
| CUS-CART-011 | On opening the cart (and before checkout) the app shall validate items against the backend; for price changes or unavailable items it shall show a dialog listing the changes and update the cart on confirmation. | Must | Unavailable item is removed with a notice; changed price shows old and new values. |
| CUS-CART-012 | If a minimum order value is configured, the cart shall show the shortfall and disable checkout until met **\[IA\]**. | Should | Message "Add ₹X more to checkout"; button disabled. |
| CUS-CART-013 | The cart shall hold at most 20 lines. | Should | Adding the 21st shows "Cart is full"; cart unchanged. |
| CUS-CART-014 | An empty cart shall show an illustration, "Your cart is empty", and the actions "Explore Menu" and "Go to Home". | Must | Both actions navigate correctly. |
| CUS-CART-015 | "Proceed to Checkout" shall be sticky at the bottom with the payable total and be disabled while the cart is empty, loading or invalid. | Must | Disabled states verified; enabled only with a valid non-empty cart. |

## 11. Coupons (CPN)

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-CPN-001 | The Cart shall provide an entry to the Apply Coupon screen with a code field, an Apply button and "Best Offers For You" as selectable cards (title, condition, code). | Must | Selecting a card or typing a code then Apply both work. |
| CUS-CPN-002 | Applying a coupon shall be validated by the backend **\[IA\]** and, on success, update the Bill (Discount line) and show the savings banner. | Must | Valid coupon → discount shown and "Coupon applied" toast. |
| CUS-CPN-003 | Failed coupons shall show a specific message: invalid code, expired, minimum order not met (with the amount short), already used, not applicable to this customer, not applicable to these items. | Must | Each reason is distinguishable; cart unchanged. |
| CUS-CPN-004 | Only one coupon may be active; applying another replaces it, and the customer can remove the active coupon. | Must | Remove returns the Bill to its pre-coupon values. |
| CUS-CPN-005 | Eligible offers shall show the amount they would save; ineligible offers shall be listed disabled with the reason. | Should | Savings amount matches the Bill after applying. |
| CUS-CPN-006 | The coupon shall be re-validated at checkout and payment; if it is no longer valid the app shall update the Bill and inform the customer before payment. | Must | No order is placed with an invalid coupon. |
| CUS-CPN-007 | The code field shall auto-uppercase, trim spaces and allow max 20 characters. | Must | "  save30 " is submitted as "SAVE30". |
| CUS-CPN-008 | A coupon may be combined with coin redemption unless the coupon is marked exclusive **\[IA\]**. | Must | Exclusive coupon disables the coins entry with a message. |

## 12. Reward Coins (COIN)

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-COIN-001 | The Use Reward Coins screen shall show the balance (1 coin = ₹1), quick amounts (20, 50, 100 — only those usable), a custom amount field and an Apply Coins button. | Must | Unusable quick amounts are disabled. |
| CUS-COIN-002 | Redemption shall require at least 20 coins and shall not exceed the balance. | Must | 19 coins → error "Minimum 20 coins"; more than balance → error. |
| CUS-COIN-003 | Redemption shall not exceed the payable amount before coins, so the total never goes below ₹0; any additional percentage cap is configured in the backend **\[IA\]**. | Must | On a ₹100 order a 150-coin request is rejected or capped with a message. |
| CUS-COIN-004 | Before applying, the screen shall show "You will save ₹X on this order"; applied coins shall appear in the Bill and be removable. | Must | Remove restores the Bill. |
| CUS-COIN-005 | Coins shall be earned at 1 coin per full ₹10 paid, credited after the order is Delivered, calculated by the backend **\[IA\]**. | Must | Delivered order credits the correct coins and the balance updates (see open question OQ-12). |
| CUS-COIN-006 | Submitting a review shall earn 10 coins, once per order. | Should | Second review attempt on the same order earns nothing. |
| CUS-COIN-007 | The Reward Coins screen (from Profile) shall show balance, "How it works" (Earn, Redeem, Save more), recent transactions with View All, and a Redeem Coins button. | Must | Button opens Cart (items present) or Home (cart empty). |
| CUS-COIN-008 | The transaction history shall list type, description, date and +/− amount, newest first, paginated 20 per page. | Must | Entries match backend ledger **\[IA\]**. |
| CUS-COIN-009 | When an order is cancelled, redeemed coins shall be returned and coins not yet credited shall not be credited **\[IA\]**. | Must | Balance after cancellation equals balance before the order. |

## 13. Address Management (ADDR)

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-ADDR-001 | The address list shall show saved addresses as cards (label Home/Office/Other, name, address, pincode, phone) with the selected one highlighted and an "+ Add New" action. | Must | Selection is single-choice. |
| CUS-ADDR-002 | The Add Address form shall collect Label (Home/Office/Other), Name, Mobile, Address, Landmark (optional), Pincode and "Set as default". | Must | Name 2–50 chars; Mobile 10 digits (first digit 6–9); Address 5–150 chars; Landmark ≤ 60; Pincode exactly 6 digits. Save disabled until valid. |
| CUS-ADDR-003 | The form shall offer "Use current location" to prefill address and pincode when location permission is granted. | Could | Prefill is editable. |
| CUS-ADDR-004 | The customer shall be able to edit a saved address with the same validations. | Must | Changes persist; ongoing orders keep their original address. |
| CUS-ADDR-005 | Deleting an address shall require confirmation. | Must | Confirm dialog; deleting the default makes the most recent remaining address default. |
| CUS-ADDR-006 | Exactly one address shall be default; the first saved address becomes default automatically. | Must | Setting a new default clears the old one. |
| CUS-ADDR-007 | The customer may save up to 10 addresses. | Should | 11th attempt shows a limit message. |
| CUS-ADDR-008 | On saving or selecting an address the app shall check it is inside the delivery area **\[IA\]**; outside addresses cannot be used for checkout. | Must | Message "We don't deliver here yet"; Deliver button disabled (area rules: OQ-1). |
| CUS-ADDR-009 | Save shall be disabled while a request is in progress to prevent duplicate addresses. | Must | Double-tap creates one address. |
| CUS-ADDR-010 | Addresses shall be reachable from Profile, Home header, Cart header and Checkout. | Must | Each entry opens the same list. |

## 14. Checkout (CHK)

**Flow:** Cart → Checkout (review) → Select Address → Payment.

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-CHK-001 | Checkout shall show the delivery address (Change), order summary (items, quantities, prices), bill details, savings and the payable total. | Must | Values equal the Cart Bill. |
| CUS-CHK-002 | The address step shall let the customer pick a saved address and confirm with "Deliver to this address". | Must | Confirm continues to Payment with that address. |
| CUS-CHK-003 | If no address exists the app shall require adding one before continuing. | Must | Add Address opens; after saving it is selected. |
| CUS-CHK-004 | When the restaurant is closed, checkout shall be blocked with "We're Closed" and the reopening time (BR-9). | Must | Proceed disabled; message shown. |
| CUS-CHK-005 | Checkout shall re-validate cart items, prices, coupon and delivery area before continuing. | Must | Any change is shown for confirmation before Payment. |
| CUS-CHK-006 | Going back from Checkout/Address/Payment shall keep cart, coupon and coins unchanged. | Must | No data loss when navigating back and forth. |
| CUS-CHK-007 | Checkout shall show an estimated delivery time range **\[IA\]**. | Should | Example "30–35 mins"; hidden if unavailable. |

## 15. Payment (PAY)

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-PAY-001 | The Payment screen shall show the amount to pay and the methods UPI, Cards and Cash on Delivery (BR-3). | Must | Only enabled methods appear. |
| CUS-PAY-002 | UPI: the customer shall pay by choosing an installed UPI app (intent) or entering a UPI ID. | Must | Invalid UPI ID format shows an inline error; returning from the UPI app shows the result. |
| CUS-PAY-003 | Cards: the customer shall pay with a saved card or add a new card; card data shall be tokenised by the payment gateway SDK and never stored by the app. | Must | Saved cards show brand and last 4 digits only; no card number in logs or storage. |
| CUS-PAY-004 | Cash on Delivery shall be offered only when allowed by backend rules (e.g. order value limit) **\[IA\]**. | Must | When not allowed the option is disabled with the reason (limit: OQ-14). |
| CUS-PAY-005 | The pay button shall show the amount ("Pay ₹210" / "Place Order" for COD), be disabled until a method is chosen, show a loading state, and ignore repeated taps. | Must | Double-tap creates one payment attempt. |
| CUS-PAY-006 | Order placement shall use an idempotency key so retries never create duplicate orders **\[IA\]**. | Must | Repeating the request returns the same order. |
| CUS-PAY-007 | On payment success (or COD placement) the app shall open Order Confirmation and clear cart, coupon and coins. | Must | Cart is empty afterwards. |
| CUS-PAY-008 | On payment failure, cancellation or timeout the app shall show "Payment failed" with Try Again and Change Method, keep the cart, and not show the order as placed. | Must | Cart intact; no order in Ongoing unless payment is pending. |
| CUS-PAY-009 | If the payment result is unknown (app closed, network lost) the app shall check the pending payment on next open and show "Verifying payment" for up to 2 minutes, then a clear message pointing to Orders and Support. | Must | No double charge or lost order; result is shown within 2 minutes of reconnecting. |
| CUS-PAY-010 | If the payable amount changed on the server since the Bill was shown, the app shall show the new Bill and ask for confirmation before charging. | Must | Payment never proceeds with a different amount silently. |

## 16. Order Confirmation & Tracking (ORD)

**Order status stages (BR-4):** Placed → Accepted → Preparing → Ready → Rider Assigned → Out for Delivery → Delivered, or Cancelled.

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-ORD-001 | Order Confirmation shall show success animation, "Order Confirmed!", Order ID, date/time, payment status and amount, delivery address, and the actions "Track Order" and "Back to Home". | Must | All fields present; actions work. |
| CUS-ORD-002 | Order Confirmation shall appear only after a successful payment or COD placement; system back shall go to Home, not back into Payment. | Must | Back never returns to Payment with a placed order. |
| CUS-ORD-003 | Order Tracking shall show the Order ID, estimated delivery window and status cards for all stages with timestamps, highlighting the current stage. | Must | Completed = done style, current = highlighted, pending = muted. |
| CUS-ORD-004 | Tracking shall update live without manual refresh using real-time updates, falling back to polling every 15 s **\[IA\]**. | Must | A status change in POS appears within 5 s (real-time) or 15 s (fallback). |
| CUS-ORD-005 | When a rider is assigned, the app shall show the rider's name, rating, a Call button and "Track Live". | Must | Card appears at the Rider Assigned stage and persists afterwards. |
| CUS-ORD-006 | Call shall open the phone dialer with the number provided by the backend (masked/proxy where available **\[IA\]**). | Must | The rider's real number is never stored on the device by the app. |
| CUS-ORD-007 | The Live Delivery Map shall show the delivery location, the rider marker, route and "X mins away", refreshing rider position at least every 10 s while Out for Delivery **\[IA\]**. | Must | Marker moves without user action. |
| CUS-ORD-008 | If the rider location is older than 60 s the map shall show "Updating rider location…" with the last known position. | Should | Message disappears when a fresh location arrives. |
| CUS-ORD-009 | The customer shall be able to cancel an order until it reaches Preparing (BR-8) through a confirmation dialog with a reason (Ordered by mistake, Taking too long, Changed my mind, Other). | Must | After confirm, status = Cancelled. From Preparing onward the button is replaced by "Contact Support". |
| CUS-ORD-010 | After cancellation the app shall show refund information for prepaid orders and return redeemed coins **\[IA\]**. | Must | Refund method and expected timeline are displayed. |
| CUS-ORD-011 | If the restaurant cancels the order the app shall show a Cancelled status with the reason, refund information, and send a notification. | Must | Customer is told why; no further actions except Reorder/Support. |
| CUS-ORD-012 | On Delivered the app shall show a "Delivered" state, a prompt to rate, and a link to Order Details. | Must | Rating prompt opens CUS-RATE. |
| CUS-ORD-013 | Tracking shall offer "Need help with your order?" → Contact Support, opening Support chat with the Order ID attached. | Must | Chat opens with the order referenced. |
| CUS-ORD-014 | Tracking shall be reachable from Orders > Ongoing, from a notification tap and after an app restart. | Must | Each path opens the live status of the same order. |
| CUS-ORD-015 | On network loss Tracking shall keep the last known status, show "Reconnecting…" and refresh automatically when back online. | Must | No blank screen or crash offline. |
| CUS-ORD-016 | If the estimated time is exceeded by 10 minutes Tracking shall show a delay message. | Could | Message appears and clears when delivered. |

## 17. Order History, Details & Reorder (HIST)

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-HIST-001 | The Orders tab shall show a segmented control (All, Ongoing, Completed, Cancelled) and orders grouped by date, each row showing image, first item with "+N more", Order ID, time, amount and a status chip. | Must | Filters show only matching statuses; ordering is newest first. |
| CUS-HIST-002 | The list shall paginate (20 per page) and support pull-to-refresh. | Must | End of list loads the next page; refresh reloads page 1. |
| CUS-HIST-003 | Tapping an Ongoing order shall open Tracking; tapping any other order shall open Order Details. | Must | Correct destination per status. |
| CUS-HIST-004 | Order Details shall show a status banner, Order ID with Copy, items with quantity and price, bill (item total, packaging, delivery, discount, coins, GST, total paid), payment method, delivery address and a Help action. | Must | Bill lines equal what was charged; Copy places the ID on the clipboard with a toast. |
| CUS-HIST-005 | Delivered and Cancelled orders shall offer a Reorder button. | Must | Button opens Repeat Order. |
| CUS-HIST-006 | Repeat Order shall list the previous order's items with checkboxes, quantity steppers, current prices, an "Add more items" link, the running total and an "Add to Cart" button. | Must | Unchecked items are not added; total updates live. |
| CUS-HIST-007 | Items that are unavailable shall be shown disabled with a note, and items whose price changed shall show the current price. | Must | Unavailable items cannot be added; the user sees why. |
| CUS-HIST-008 | If the cart already has items, Add to Cart in Repeat Order shall ask "Replace cart" or "Add to existing cart". | Must | Each choice produces the expected cart. |
| CUS-HIST-009 | With no orders the Orders tab shall show "No Orders Yet" with an "Explore Menu" action. | Must | Action opens Home. |
| CUS-HIST-010 | The order list shall be viewable offline from cache with an offline banner. | Should | Cached list shows; tapping an order not cached shows an offline message. |
| CUS-HIST-011 | The customer may share or download an order invoice. | Could | Invoice opens as a PDF or share sheet. |

## 18. Rating & Review (RATE)

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-RATE-001 | The Rating screen shall be reachable from the Delivered prompt, Order Details of an unrated delivered order, and a rating reminder notification. | Must | Each entry opens the same screen for that order. |
| CUS-RATE-002 | The screen shall require an overall rating of 1–5 stars with a label (e.g. Excellent). | Must | Submit disabled until a star is selected. |
| CUS-RATE-003 | The customer may add an optional text review of up to 200 characters with a counter. | Must | 201st character cannot be typed. |
| CUS-RATE-004 | The customer may rate each item of the order (1–5 stars, optional). | Should | Item ratings are sent with the review. |
| CUS-RATE-005 | On submit the app shall show a thank-you state (and coins earned per CUS-COIN-006); on failure it shall keep the entered data and offer Retry. | Must | No data loss on failure. |
| CUS-RATE-006 | Each order may be reviewed once; a submitted review is read-only. | Must | A second attempt shows the existing review without edit. |
| CUS-RATE-007 | Reviews shall be accepted for 7 days after delivery **\[IA\]**; the customer may choose "Rate later". | Should | After 7 days the entry point is hidden. |

## 19. Notifications (NTF)

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-NTF-001 | The Notifications screen shall list notifications grouped Today / Yesterday / This week / Older, each with type icon, title, text, time and unread dot, plus "Mark all read". | Must | Mark all read clears all dots and the bell count. |
| CUS-NTF-002 | Notification types shall include order status changes, offers, coins credited/redeemed, restaurant updates and unlocked offers. | Must | Each type has its own icon and deep link. |
| CUS-NTF-003 | Order status changes shall send push notifications; tapping a notification shall open the relevant screen (Tracking, Order Details, Offers). | Must | Works from background and killed state; logged-out users log in first, then land on the target. |
| CUS-NTF-004 | The in-app list shall work even when push is disabled. | Must | Notifications appear in the list regardless of OS permission. |
| CUS-NTF-005 | The Home bell shall show the unread count and update in real time. | Must | Count equals unread items; 9+ above 9. |
| CUS-NTF-006 | The customer shall be able to turn push notifications on or off (via OS settings) and promotional messages on or off in-app **\[IA\]**. | Should | Promotions off → only order and account notifications arrive. |
| CUS-NTF-007 | Push received while the app is open shall appear as an in-app banner. | Should | Banner is tappable and dismissible. |
| CUS-NTF-008 | With no notifications the screen shall show "You're all caught up". | Must | Empty state shown. |
| CUS-NTF-009 | The list shall paginate 20 per page and show notifications from the last 90 days **\[IA\]**. | Should | Older items are not shown. |

## 20. Profile, Settings & Support

### 20.1 Profile (PROF)

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-PROF-001 | Profile shall show photo, name, phone, email, a coin balance card (opens Reward Coins) and lists: Personal Information, Addresses, Payment Methods, Saved Cards, My Favorites, Support, FAQ, About Us. | Must | Every list item opens its screen. |
| CUS-PROF-002 | Edit Profile shall allow changing Full Name, Email, Date of Birth and Gender (Male / Female / Other, optional) with the same validations as CUS-AUTH-015. | Must | Invalid values show inline errors. |
| CUS-PROF-003 | The mobile number shall be read-only; changing it is not available in the app. | Must | Field is disabled with a hint to contact Support. |
| CUS-PROF-004 | The customer may set a profile photo from camera or gallery (JPG/PNG, max 5 MB, square crop). | Could | Oversize or wrong type shows an error; permission denial is handled gracefully. |
| CUS-PROF-005 | Save Changes shall be enabled only when something changed and is valid; success shows a toast, failure keeps the edits. | Must | No save without a change; no lost edits on failure. |
| CUS-PROF-006 | Leaving Edit Profile with unsaved changes shall ask to discard. | Should | Confirm dialog with Discard / Keep editing. |
| CUS-PROF-007 | Payment Methods and Saved Cards shall list saved cards and UPI IDs in masked form and allow removal with confirmation. | Should | Only brand and last 4 digits are shown; removal updates the list. |
| CUS-PROF-008 | Profile shall show cached data instantly and refresh in the background. | Should | No blank profile while loading. |

### 20.2 Settings & Account (SET)

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-SET-001 | Settings shall show Preferences (Language: English, Theme: Light, Notifications: Manage, Location: status) and More (Privacy Policy, Terms & Conditions, Help & Support, Clear Cache with size, Rate Our App, Logout). | Must | Language and Theme are display-only in MVP. |
| CUS-SET-002 | Clear Cache shall clear image and data caches but not session, cart or favorites, after confirmation. | Should | Size shown afterwards is near 0. |
| CUS-SET-003 | Rate Our App shall open the store listing. | Should | Correct store page opens on each platform. |
| CUS-SET-004 | Logout shall ask "Are you sure you want to logout?" (Yes, Logout / Cancel) and on confirm clear tokens and local user data, unregister the push token **\[IA\]** and return to Login. | Must | After logout, relaunch shows Login; the cart remains on the account. |
| CUS-SET-005 | Delete Account shall be available in Settings with an explanation, OTP re-verification and a final confirmation, then request deletion and log the customer out **\[IA\]**. Required by Apple App Store and Google Play policy for apps that create accounts. | Must | Account is flagged for deletion; the customer is logged out; login with the same number afterwards follows the backend's deletion rules. |
| CUS-SET-006 | Privacy Policy and Terms pages shall open in-app; if offline they shall show an offline message with Retry. | Must | Content loads online; no crash offline. |

### 20.3 Support, FAQ & About (SUP)

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-SUP-001 | Support chat shall show a greeting, the conversation with timestamps and read ticks, a text input and a send button, plus the line "Our team typically replies in a few minutes". | Must | Messages appear in order; sent messages show status. |
| CUS-SUP-002 | Chat history shall be stored on the account and new replies shall arrive in real time; a failed send shall show Retry **\[IA\]**. | Must | Reopening shows the same history; a failed message can be resent. |
| CUS-SUP-003 | A chat may be opened with an order reference (from Order Details or Tracking). | Must | The Order ID is attached to the first message. |
| CUS-SUP-004 | A new support reply shall trigger a notification when the app is closed. | Should | Tap opens the chat. |
| CUS-SUP-005 | Outside support hours the chat shall show the hours and the expected reply time. | Should | Message shown only outside hours (hours: OQ-16). |
| CUS-SUP-006 | The customer may attach an image (max 5 MB, up to 3 per message) to a chat message. | Could | Oversize shows an error. |
| CUS-SUP-007 | FAQ shall list categories (Orders, Payments, Delivery, Account & Profile, Offers & Rewards, General), a search field, expandable answers and a "Chat with us" action. | Must | Search filters questions as the user types; Chat opens Support. |
| CUS-SUP-008 | FAQ content shall be loaded from the backend with a bundled fallback **\[IA\]**. | Should | FAQ works offline from the bundled copy. |
| CUS-SUP-009 | About Us shall show logo, tagline, short description, app version, build number, website, email and phone. | Must | Website/email/phone open the browser, mail app and dialer. Version equals the installed build. |
| CUS-SUP-010 | Offline, Support chat shall disable sending with a banner while FAQ stays usable. | Should | No lost typed text. |

## 21. Global Behaviour (GEN)

| ID | Requirement | Pri | Acceptance criteria |
| --- | --- | --- | --- |
| CUS-GEN-001 | Data screens shall show skeleton loading; submit actions shall show an inline spinner. | Must | No blank screens during load. |
| CUS-GEN-002 | Empty states shall exist for Cart, Orders, Favorites, Notifications, Search, Offers and empty categories, each with one clear action. | Must | Verified screen by screen. |
| CUS-GEN-003 | Every data screen shall show an error state with Retry on failure while keeping any cached content. | Must | Simulated 500 and timeout both show Retry. |
| CUS-GEN-004 | When offline the app shall show a "No internet connection" banner, disable network-dependent actions and recover automatically when back online. | Must | Toggling airplane mode updates the UI within 3 s. |
| CUS-GEN-005 | Requests shall time out after 15 s (30 s for order placement and payment initiation) and show a timeout error with Retry. | Must | Timeouts verified with a throttled network. |
| CUS-GEN-006 | Safe read requests shall retry automatically up to 2 times with backoff; actions that change data shall be retried only by the user. | Must | No automatic duplicate order, address or review. |
| CUS-GEN-007 | If the installed version is below the minimum supported **\[IA\]** the app shall show a blocking "Update required" screen with a store link; for newer versions it shall show a dismissible prompt. | Should | Blocking screen cannot be bypassed. |
| CUS-GEN-008 | If the backend reports maintenance the app shall show a maintenance screen with the message. | Should | Screen disappears when maintenance ends. |
| CUS-GEN-009 | Deep links (notifications, shared items) shall open the correct screen; logged-out users shall log in first and then reach the target. | Should | Unknown or invalid links open Home. |
| CUS-GEN-010 | Destructive actions (logout, delete address, cancel order, delete account, remove card) shall always require confirmation. | Must | No single-tap destructive action. |
| CUS-GEN-011 | All submit buttons shall be protected against duplicate taps. | Must | Rapid double-tap sends one request. |
| CUS-GEN-012 | Android system back shall follow the navigation stack; on Home a second back press within 2 s exits the app with a toast on the first press. | Must | Behaviour verified on Android. |
| CUS-GEN-013 | The app shall send analytics events (no personal data): app\_open, login\_success, registration\_complete, search, add\_to\_cart, remove\_from\_cart, coupon\_applied, checkout\_started, payment\_started, payment\_failed, order\_placed, order\_cancelled, review\_submitted, support\_opened. Properties are limited to IDs, counts and amounts. | Should | Events fire once per action; no phone, name, address or email in any payload. |
| CUS-GEN-014 | Currency shall display as ₹ with Indian digit grouping, dates as DD/MM/YYYY, times in 12-hour format, and all text in English. | Must | ₹1,25,000 style grouping verified; no hardcoded formats in screens. |
| CUS-GEN-015 | Images shall load lazily, be cached, and show a placeholder if they fail. | Must | A broken image URL never leaves an empty hole or crashes. |

## 22. Out of Scope for This Release (Won't)

The following are **explicitly not part of this release**. They may be proposed later through a change request.

| ID | Excluded item | Note |
| --- | --- | --- |
| CUS-OOS-001 | Google and Apple login | Shown in a design Part 1 but deferred to Phase 2 (SRS-00). |
| CUS-OOS-002 | Wallets and Pay Later | Phase 2. |
| CUS-OOS-003 | Scheduled or pre-orders | Phase 2. |
| CUS-OOS-004 | Dark theme | Settings shows Light only. |
| CUS-OOS-005 | Hindi or other languages | Pending OQ-7; strings are externalised so it can be added. |
| CUS-OOS-006 | In-app chat with the rider | Call only (CUS-ORD-006). |
| CUS-OOS-007 | Voice search | Mic icon in the design is not built. |
| CUS-OOS-008 | Rider tipping | Not in the material. |
| CUS-OOS-009 | Group ordering and split payment | Not in the material. |
| CUS-OOS-010 | Table reservations, subscriptions, franchise features | Listed as future enhancements. |
| CUS-OOS-011 | Multiple restaurants or restaurant selection | Single restaurant (BR-1). |
| CUS-OOS-012 | Menu browsing without login | Pending OQ-3. |
| CUS-OOS-013 | Changing the registered mobile number in the app | Handled through Support. |
| CUS-OOS-014 | Referral program and loyalty tiers | Not in the material. |

## 23. Non-Functional Requirements (NFR)

Targets are **proposed** and must be confirmed (SRS-00 §9 lists the shared ones). Reference device for performance: mid-range Android (4 GB RAM) on 4G, plus one low-end (3 GB RAM) and one iPhone.

### 23.1 Performance (PERF)

| ID | Requirement | Pri | Verification |
| --- | --- | --- | --- |
| CUS-NFR-PERF-001 | Cold start to an interactive Home shall take ≤ 3 s (p90). | Must | 10 timed runs on each reference device. |
| CUS-NFR-PERF-002 | Warm start shall take ≤ 1.5 s. | Should | Timed runs. |
| CUS-NFR-PERF-003 | Screen transitions shall complete in ≤ 300 ms and scrolling shall average ≥ 55 fps on the reference device. | Must | Profiler on Home, Search, Cart. |
| CUS-NFR-PERF-004 | A screen that needs data shall show content or a skeleton within 300 ms of navigation, and show real content within 2 s (p90) on 4G (frontend budget; server latency belongs to the backend SRS). | Must | Network-throttled test. |
| CUS-NFR-PERF-005 | Search results shall appear ≤ 1 s after the debounce (p90, 4G). | Should | Timed test with mock and staging. |
| CUS-NFR-PERF-006 | Download size shall be ≤ 40 MB on Android and ≤ 60 MB on iOS. | Should | Release build report. |
| CUS-NFR-PERF-007 | Thumbnails shall be ≤ 100 KB and hero images ≤ 300 KB, served resized and in an efficient format **\[IA\]**. | Should | Network inspector. |
| CUS-NFR-PERF-008 | Peak memory shall stay ≤ 300 MB on the reference device. | Should | Profiler during the full order flow. |
| CUS-NFR-PERF-009 | Location shall be used only while the Tracking map or location picker is open; no background location. | Must | Code review and OS permission check. |

### 23.2 Reliability & Availability (REL)

| ID | Requirement | Pri | Verification |
| --- | --- | --- | --- |
| CUS-NFR-REL-001 | Crash-free sessions shall be ≥ 99.5% and ANR/crash rates below store quality thresholds. | Must | Crash reporting dashboard in beta and after release. |
| CUS-NFR-REL-002 | The cart shall survive app kill and background; in-progress forms (address, profile) should survive background. | Must | Kill-and-reopen tests. |
| CUS-NFR-REL-003 | If real-time updates fail the app shall fall back to polling; if maps fail it shall show text ETA and status. | Must | Fault-injection tests. |
| CUS-NFR-REL-004 | Previously loaded Home, Orders and Profile shall be viewable offline (read-only, data up to 24 h old). | Should | Airplane-mode test. |
| CUS-NFR-REL-005 | The app shall ignore unknown fields and handle unknown enum values without crashing (API changes must not break old app versions) **\[IA\]**. | Must | Contract tests with extended mock responses. |

### 23.3 Security (SEC)

| ID | Requirement | Pri | Verification |
| --- | --- | --- | --- |
| CUS-NFR-SEC-001 | All traffic shall use HTTPS (TLS 1.2+); certificate pinning should be added for the API host. | Must (TLS) / Should (pinning) | Network test, proxy attempt. |
| CUS-NFR-SEC-002 | Tokens shall be stored only in Keychain/Keystore, never in plain storage or logs. | Must | Storage inspection. |
| CUS-NFR-SEC-003 | Card number, CVV and UPI PIN shall never be stored or logged by the app; payment uses the gateway SDK. | Must | Code review, log inspection. |
| CUS-NFR-SEC-004 | No personal data (phone, name, email, address) shall appear in logs, crash reports or analytics. | Must | Log and payload review. |
| CUS-NFR-SEC-005 | Client validation shall not be trusted as security; text shown from the server shall be escaped and never rendered as HTML/script. | Must | Injection test strings in names and addresses. |
| CUS-NFR-SEC-006 | Deep links shall open only allowed screens with validated parameters. | Must | Malformed link tests. |
| CUS-NFR-SEC-007 | Release builds shall disable debug tooling, enable code shrinking/obfuscation, and contain no secrets other than public client keys. | Must | Build review. |
| CUS-NFR-SEC-008 | Dependencies shall be scanned and have no known critical vulnerabilities at release. | Must | Scan report attached to release. |
| CUS-NFR-SEC-009 | The app shall read the clipboard only on an explicit paste action. | Must | Behaviour test. |
| CUS-NFR-SEC-010 | The app may warn on rooted/jailbroken devices and may block screenshots on payment screens. | Could | — |

### 23.4 Usability & Accessibility (USE)

| ID | Requirement | Pri | Verification |
| --- | --- | --- | --- |
| CUS-NFR-USE-001 | Text and controls shall meet WCAG 2.1 AA contrast (white text on the primary orange only at 16 px semibold or larger). | Must | Contrast checker. |
| CUS-NFR-USE-002 | Touch targets shall be at least 44×44 px. | Must | Design and device review. |
| CUS-NFR-USE-003 | All interactive elements shall have accessibility labels and roles; the main flow (login to order) shall work with TalkBack and VoiceOver. | Must | Manual screen reader run-through. |
| CUS-NFR-USE-004 | Layouts shall work with system font size up to 130% without clipping. | Must | Test at 100% and 130%. |
| CUS-NFR-USE-005 | Error messages shall say what happened and how to fix it, without technical codes. | Must | Message review against the error list. |
| CUS-NFR-USE-006 | A new customer shall place a first order within 5 minutes without help (at least 4 of 5 test users). | Should | Usability test. |
| CUS-NFR-USE-007 | A simple order (one item, no customization) shall take at most 8 taps from Home to payment. | Should | Tap count in test. |
| CUS-NFR-USE-008 | The app shall honour the OS "reduce motion" setting. | Should | Setting toggled in test. |
| CUS-NFR-USE-009 | Layouts shall be verified at widths 320, 360, 390, 412, 768 and 1024 as defined in `design.md`. | Must | Per-screen Definition of Done checklist. |

### 23.5 Compatibility & Localization (COMP)

| ID | Requirement | Pri | Verification |
| --- | --- | --- | --- |
| CUS-NFR-COMP-001 | The app shall support Android 8.0 (API 26)+ and iOS 15+. | Must | Test on oldest and newest supported versions. |
| CUS-NFR-COMP-002 | Test devices shall include a low-end Android, a mid-range Android, a small iPhone, a current iPhone and a tablet. | Must | Test report. |
| CUS-NFR-COMP-003 | Phones shall be locked to portrait; tablets may rotate. | Must | Rotation test. |
| CUS-NFR-COMP-004 | All user-visible strings shall be kept in resource files (no hardcoded text) so another language can be added later. | Must | Code review. |

### 23.6 Observability & Maintainability (OBS)

| ID | Requirement | Pri | Verification |
| --- | --- | --- | --- |
| CUS-NFR-OBS-001 | Crash and error reporting shall be integrated, tagged with app version and build, without personal data. | Must | Forced test crash is received. |
| CUS-NFR-OBS-002 | Client logs shall use levels (debug, info, warn, error) and debug logs shall be off in release. | Must | Release build check. |
| CUS-NFR-OBS-003 | Startup time and key API calls shall be monitored. | Should | Dashboard available. |
| CUS-NFR-OBS-004 | Code shall pass dart analyze with the project lint rules (flutter\_lints) and dart format in CI, and screens shall use only tokens and shared components from `design.md`. | Must | CI passes; lint rule for hardcoded colours. |
| CUS-NFR-OBS-005 | Business logic (cart totals display, validation, state handling) shall have at least 70% test coverage. | Should | Coverage report. |
| CUS-NFR-OBS-006 | Fees, thresholds, minimum versions and feature flags shall come from remote config **\[IA\]**. | Must | Changing config changes behaviour without a release. |
| CUS-NFR-OBS-007 | The repository shall include a README with setup, environments, architecture notes and a release checklist. | Should | New developer runs the app from the README alone. |

### 23.7 Legal & Store Compliance (LEG)

| ID | Requirement | Pri | Verification |
| --- | --- | --- | --- |
| CUS-NFR-LEG-001 | Privacy Policy and Terms shall be reachable before login and from Settings. | Must | Link check. |
| CUS-NFR-LEG-002 | The app shall show a privacy notice and record consent for personal data processing at first login, in line with Indian data-protection law; wording to be confirmed by legal. | Should | Legal review sign-off. |
| CUS-NFR-LEG-003 | In-app account deletion shall exist (CUS-SET-005). | Must | Store review checklist. |
| CUS-NFR-LEG-004 | Store forms (Play Data Safety, App Store privacy labels) shall be completed accurately for release. | Must | Release checklist. |
| CUS-NFR-LEG-005 | The restaurant's food licence (FSSAI) number shall be shown in About Us and on invoices where required; value to be supplied by the owner. | Should | Owner confirms (OQ-17). |

### 23.8 Quality & Release (QA)

| ID | Requirement | Pri | Verification |
| --- | --- | --- | --- |
| CUS-NFR-QA-001 | Release gate: all Must acceptance criteria pass, zero open Critical/High defects, crash-free ≥ 99.5% in beta. Critical = blocks ordering, payment, data loss or security; High = major feature broken with no workaround. | Must | QA sign-off report. |
| CUS-NFR-QA-002 | End-to-end tests shall cover: login, add to cart, apply coupon, COD checkout, payment failure, order tracking. | Should | Automated suite (Flutter integration\_test or Maestro). |
| CUS-NFR-QA-003 | Builds shall run in dev, staging and production configurations; staging uses the payment gateway sandbox. | Must | Config review. |
| CUS-NFR-QA-004 | The product owner shall perform UAT on a staging build and sign off before release. | Must | Signed UAT form. |
| CUS-NFR-QA-005 | Releases shall use semantic versioning with build numbers, beta distribution (TestFlight / Play testing) and staged rollout (10%, 50%, 100%). | Should | Release log. |

## 24. Traceability

| Business goal | Modules | SRS-00 rules |
| --- | --- | --- |
| BG-1: customers order directly from the restaurant | AUTH, PERM, HOME, SRCH, CAT, FOOD, CART, ADDR, CHK, PAY, ORD | BR-1 to BR-6, BR-9 |
| BG-2: repeat orders and loyalty | FAV, OFR, CPN, COIN, HIST, RATE | BR-7, BR-10 |
| BG-3: transparent delivery and support | ORD, NTF, SUP | BR-4, BR-8 |
| BG-4: trust, quality and compliance | SET, PROF, GEN, all NFR | AUTH-S1 to S7, NFR-S1, NFR-S2 |

**Test linkage:** each acceptance criterion gets at least one test case named `TC-<requirement ID>-<n>` (e.g. `TC-CUS-CART-007-1`). A traceability matrix (requirement → design screen → test case → status) will be kept as SRS-04. A requirement is *done* only when its test cases pass.

## 25. Risks and Open Questions (Customer App)

| ID | Risk | Mitigation |
| --- | --- | --- |
| R-C1 | Design files disagree with each other (SRS-00 §7 and §8 are the authority) | Designer updates the screens before build; this SRS wins in a conflict. |
| R-C2 | Payment gateway and SMS provider not chosen | Decide before the integration sprint; build against mocks first. |
| R-C3 | Maps and live tracking have usage cost and device-battery impact | Update rider location only while Out for Delivery; set cost cap with provider. |
| R-C4 | Store review can reject the app (account deletion, privacy labels) | CUS-SET-005 and CUS-NFR-LEG-003/004 are Must. |
| R-C5 | Backend contracts not yet agreed | Maintain API summary (§26) and mock server; confirm early in backend phase. |

**New open questions (continuing SRS-00 OQ-1 to OQ-8)**

| ID | Question | Affects |
| --- | --- | --- |
| OQ-9 | Is the free-delivery threshold checked on the item total before or after discounts? (Proposed: before discounts.) | CUS-CART-007 |
| OQ-10 | Is there a percentage cap on coin redemption per order? | CUS-COIN-003 |
| OQ-11 | Is there a minimum order value? | CUS-CART-012 |
| OQ-12 | Design shows +20 coins for a ₹210 order, while the rule is 1 coin per ₹10; which amount is the base? | CUS-COIN-005 |
| OQ-13 | Do coins expire? | CUS-COIN |
| OQ-14 | What is the COD limit, if any? | CUS-PAY-004 |
| OQ-15 | Are reviews moderated before they are public or used internally only? | CUS-RATE |
| OQ-16 | Is support human, automated or both, and what are the support hours? | CUS-SUP-005 |
| OQ-17 | FSSAI number and invoice details to display. | CUS-NFR-LEG-005 |

## 26. Backend Interface Summary \[IA\]

Illustrative list of what the frontend needs; paths and shapes will be fixed in the API contract and are **not** final.

| Area | Needed capabilities |
| --- | --- |
| Config | App config (fees, thresholds, hours, min app version, feature flags, maintenance) |
| Auth | Request OTP, verify OTP, refresh session, logout, delete account |
| Profile | Get/update profile, upload photo |
| Address | List, create, update, delete, set default, check delivery area |
| Menu | Home feed, categories, category items (paged), item details, search (paged), trending searches, availability |
| Favorites | List, add, remove |
| Cart | Get, replace/sync, validate (prices, availability, coupon, fees, GST totals) |
| Offers / coupons | List eligible offers, apply and remove coupon |
| Coins | Balance, transactions (paged), calculate redemption |
| Orders | Create (idempotent), list (paged), details, cancel, real-time status stream, rider location, payment initiate and status |
| Reviews | Submit review, get existing review |
| Notifications | List (paged), mark read, register/unregister push token, preferences |
| Support | Message history, send message, real-time replies, FAQ content |

## 27. Master Checklist Coverage

| Checklist area | Status | Where |
| --- | --- | --- |
| Discovery and business context | Covered (owner-specific details TBD) | SRS-00 §1–3 |
| Governance, versioning, approvals | Covered | Front matter, §0, SRS-00 |
| Product overview and architecture context | Covered | §1, SRS-00 §4 |
| Functional requirements | Covered | §2–§22 |
| Workflows and state diagrams | **Partial** — order status stages and flows are described; diagrams to be added as Appendix A | §16, SRS-00 |
| UI/UX | Covered by design.md and design references | §1, design.md |
| Roles and authentication | Covered (single customer role) | §2, §20.2 |
| Data model | Deferred to backend phase (entities listed) | SRS-00 §11 |
| API and integrations | Partial (summary) | §26, SRS-00 §12 |
| Non-functional requirements | Covered (backend NFRs deferred) | §23 |
| Notifications | Covered | §19 |
| Search, analytics | Covered | §5, CUS-GEN-013 |
| Files and media | Covered (photo and image attachment only) | CUS-PROF-004, CUS-SUP-006 |
| AI/ML | Not applicable | — |
| Testing and acceptance | Covered | §23.8, §24 |
| Deployment and operations | Deferred to backend phase (release rules covered) | §23.8 |
| Legal and compliance | Covered (legal confirmation needed) | §23.7 |
| Risks and assumptions | Covered | §25 |
| Delivery planning | Covered at project level | SRS-00 §16 |
| Traceability | Covered (matrix to be created as SRS-04) | §24 |
| Final review | Pending reviewers | Front matter |
