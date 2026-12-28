# Assumptions — Vaishnavi Café Flutter Migration

| # | What | Why | File |
|---|------|-----|------|
| A-01 | App ID `com.vaishnavi.cafe`, app name "Vaishnavi Café" | `app.json` name not confirmed; using migration default | `pubspec.yaml`, `AndroidManifest.xml`, `Info.plist` |
| A-02 | State management: Riverpod | Migration instructions §1.2 lists `flutter_riverpod` as core dependency | `lib/state/providers.dart` |
| A-03 | Navigation: go_router | Migration instructions §4 requires go_router with `StatefulShellRoute.indexedStack` | `lib/core/routing/app_router.dart` |
| A-04 | Models hand-written (no freezed/codegen) | Migration instructions §1.2: "If codegen causes trouble, hand-write the models" | `lib/data/models/` |
| A-05 | No maps SDK, no push (FCM) | §3.3 out of scope; live tracking uses mock `LiveMapView` | `lib/features/orders/widgets/live_map_view.dart` |
| A-06 | `registrationDraft` in memory only, not persisted | D-15: "The draft is intentionally not written to AsyncStorage" | `lib/state/app_state_notifier.dart` |
| A-07 | OTP fixed to `243891`; phone ending `0000` fails | Ported from RN `authService` mock behavior | `lib/data/mock/auth_repository_mock.dart` |
| A-08 | GST default 5% (TODO(OQ-2)) | D-07: "reuse the RN value if the RN mock has one, otherwise default 5" | `lib/core/config/app_config.dart` |
| A-09 | Packaging fee ₹10, delivery ₹40, free delivery ≥ ₹299 | D-06 | `lib/core/config/app_config.dart` |
| A-10 | Coins: 1 per full ₹10, 1 coin = ₹1, min 20 redemption | D-11 | `lib/features/cart/providers/cart_provider.dart` |
| A-11 | Restaurant open by default (`isOpen = true`) | D-13 default | `lib/core/config/app_config.dart` |
| A-12 | Cart quantity limits 1–10 per line | Phase 3 gate | `lib/state/app_state_notifier.dart` |
| A-13 | Permission screens skippable, shown once per install | D-15 | `lib/state/app_state_notifier.dart` |
| A-14 | No dark theme, no multi-language | §3.3 out of scope | — |
| A-15 | Images from Unsplash (remote) with `cached_network_image` | RN mock data uses Unsplash URLs | `lib/core/config/app_config.dart` |
| A-16 | No local image assets shipped; design reference PNGs not bundled | RN source has no local image assets | — |
| A-17 | `flutter_secure_storage` for session; `shared_preferences` for cart/favorites/lastOrder | Migration instructions §3.5 | `lib/core/storage/storage_service.dart` |
| A-18 | `schemaVersion` int for storage corruption recovery | Migration instructions §3.5 | `lib/core/storage/storage_service.dart` |
| A-19 | Tablet content capped at 640dp via `ContentFrame` | design.md §7.3 | `lib/core/responsive/responsive.dart` |
| A-20 | Phones locked to portrait; tablets rotate | design.md §1, migration §7.9 | `lib/app.dart` |
