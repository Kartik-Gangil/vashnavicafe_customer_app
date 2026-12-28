# Implementation Spec: Batch E — Profile, Favorites & Categories Screens

**Status:** Ready for Codex implementation  
**Folder:** `lib/features/profile/`, `lib/features/favorites/`  
**Target screens:** ProfileRoute (`/profile`), FavoritesRoute (`/favorites`), CategoriesRoute (`/categories`), CategoryListingRoute (`/categories/:categoryId`)  
**Dependencies:** `coin_badge.dart`, `status_chip.dart`, `empty_state.dart`, `food_card.dart`, `app_chip.dart`

---

## 1. Profile Screen — `lib/features/profile/screens/profile_screen.dart`

### Route registration
Replace `ProfileRoute` placeholder (parentNavigatorKey: rootNavigatorKey — it's a non-tab route).

### Layout structure
```
AppScaffold(title: profile)
  child: ContentFrame(child: SingleChildScrollView(child: Column([
    // Profile header
    Row: [avatar circle, Text name (h2), Text phone (caption)]
    SizedBox(20)
    // Coins card
    Container padding, borderRadius lg, surface bg:
      Row: [CoinBadge(coin count), Text myCoins, Spacer, TextButton redeemCoins]
    SizedBox(20)
    // Menu items list
    ListTile(leading: edit icon, title: editProfile, trailing: arrow) -> edit form
    ListTile(leading: support icon, title: supportChat)
    ListTile(leading: faq icon, title: faq)
    ListTile(leading: about icon, title: aboutUs)
    Divider
    ListTile(leading: logout icon (danger), title: logout, onTap: confirm dialog)
  ])))
```

### Behavior
- Load session from `appStateProvider.session` (phone, name, email).
- Coins: show available coins; redeem button shows `ConfirmDialog` (min 20 coins, 1 coin = ₹1).
- Logout: `ConfirmDialog(title: areYouSureLogout, onConfirm: () { ref.read(appStateProvider.notifier).logout(); context.go('/login'); })`.
- Edit profile: opens bottom sheet or route to edit name/email; updates session via `setSession`.

### Responsive
- Profile card full width phone; max 500 centered tablet.

---

## 2. Favorites Screen — `lib/features/favorites/screens/favorites_screen.dart`

### Route registration
Replace `FavoritesRoute` placeholder (parentNavigatorKey).

### Layout
```
AppScaffold(title: favorites)
  child: if favorites.isEmpty EmptyState(icon: favorite_border, title: yourFavoriteItems, subtitle: ...)
  else GridView.builder(gridDelegate: crossAxisCount categoryColumns(context), itemBuilder: FoodCard(onFavorite: toggle, onTap: goto menuItem))
```

### Behavior
- Favorites from `appStateProvider.favoriteIds`.
- `FoodCard(favorite: favoriteIds.contains(id), onFavorite: () => ref.read(appStateProvider.notifier).toggleFavorite(id))`.
- On tap food: `context.go(Paths.menuItemPath(item.id))`.
- Need to filter catalog menuItems by favoriteIds.

### Responsive
- Grid columns: 2 phone compact, 3 regular, 4–5 tablet.

---

## 3. Categories Screen — `lib/features/categories/screens/categories_screen.dart`

### Route registration
Replace `CategoriesRoute` placeholder.

### Layout
```
AppScaffold(title: categories)
  child: GridView.builder(gridDelegate: crossAxisCount categoryColumns(context),
    itemBuilder: CategoryCard(emoji, name, itemCount, onTap: goto categoryListingPath(id)))
```

### CategoryCard
```
Container borderRadius lg, surface bg, border:
  Column: [emoji (large), Text name (h3), Text '$itemCount items' (caption)]
```

---

## 4. Category Listing Screen — `lib/features/categories/screens/category_listing_screen.dart`

### Route registration
Replace `CategoryListingRoute` placeholder. Accepts `categoryId`.

### Layout
```
AppScaffold(title: categoryName, showBack: true)
  child: GridView.builder(itemBuilder: FoodCard)
```
Filter catalog menuItems where `item.category == categoryName`.

---

## 5. Acceptance criteria

- [] Profile shows session data (name, phone), coins, menu items, logout confirm.
- [] Logout clears session and navigates to /login.
- [] Favorites shows favorited items; toggle add/remove persists.
- [] Categories grid shows all categories with emoji + item count.
- [] Category listing filters items by category.
- [] Responsive: grids adapt columns by size class; content ≤640dp tablet.
- [] All routes use parentNavigatorKey where appropriate (profile, favorites, categories, category listing, menu item, checkout, confirmation, tracking).
