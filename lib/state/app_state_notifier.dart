import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:customer_app/core/config/app_config.dart';
import 'package:customer_app/core/network/customer_api_exception.dart';
import 'package:customer_app/core/storage/storage_service.dart';
import 'package:customer_app/data/models/cart_item.dart';
import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/data/models/delivery_address.dart';
import 'package:customer_app/data/models/menu_item.dart';
import 'package:customer_app/data/models/order.dart';
import 'package:customer_app/data/models/order_item.dart';
import 'package:customer_app/data/models/registration_draft.dart';
import 'package:customer_app/data/models/session.dart';
import 'package:customer_app/data/repositories/address_repository.dart';
import 'package:customer_app/data/repositories/auth_repository.dart';
import 'package:customer_app/data/repositories/order_repository.dart';
import 'package:customer_app/state/app_state.dart';
import 'package:customer_app/state/providers.dart';

class AppStateNotifier extends StateNotifier<AppState> {
  AppStateNotifier(
    this._storage, {
    bool hydrateOnInit = true,
    AppState? initialState,
    AuthRepository? authRepository,
    AddressRepository? addressRepository,
    OrderRepository? orderRepository,
    AppConfig? config,
  })  : _authRepository = authRepository,
        _addressRepository = addressRepository,
        _orderRepository = orderRepository,
        _config = config ?? const AppConfig(),
        super(initialState ?? AppState.initial()) {
    if (hydrateOnInit) {
      unawaited(_hydrate());
    }
  }

  final StorageService _storage;
  final AuthRepository? _authRepository;
  final AddressRepository? _addressRepository;
  final OrderRepository? _orderRepository;
  final AppConfig _config;

  static const _seedOrders = <Order>[
    Order(
      id: 'VC24751236',
      date: 'Today · 07:45 PM',
      items: [
        OrderItem(
          food: MenuItem(
            id: 'paneer-momos',
            name: 'Paneer Momos',
            category: 'Momos',
            description: '8 pcs | Steamed',
            rating: 4.7,
            reviews: 522,
            price: 80,
            image:
                'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?auto=format&fit=crop&w=300&q=80',
          ),
          quantity: 1,
          size: '8 Pcs',
          spice: 'Medium',
          extras: [],
        ),
        OrderItem(
          food: MenuItem(
            id: 'veg-momos',
            name: 'Veg Momos',
            category: 'Momos',
            description: '8 pcs | Steamed',
            rating: 4.6,
            reviews: 342,
            price: 60,
            image:
                'https://images.unsplash.com/photo-1626776876729-bab4369a5a33?auto=format&fit=crop&w=300&q=80',
          ),
          quantity: 1,
          size: '8 Pcs',
          spice: 'Mild',
          extras: [],
        ),
        OrderItem(
          food: MenuItem(
            id: 'cold-coffee',
            name: 'Cold Coffee',
            category: 'Drinks',
            description: '1 Glass | Chilled',
            rating: 4.6,
            reviews: 168,
            price: 40,
            image:
                'https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=300&q=80',
          ),
          quantity: 1,
          size: '1 Glass',
          spice: 'Mild',
          extras: [],
        ),
      ],
      total: 210,
      status: OrderStatus.delivered,
      address: DeliveryAddress(
        id: 'home',
        label: 'Home',
        address: 'Vaishali Nagar, Near Amrapali Circle, Jaipur - 302021',
        name: 'Rahul Sharma',
        phone: '9876543210',
        pincode: '302021',
      ),
    ),
    Order(
      id: 'VC24731122',
      date: '23 May 2024 · 01:15 PM',
      items: [
        OrderItem(
          food: MenuItem(
            id: 'veg-noodles',
            name: 'Veg Schezwan Noodles',
            category: 'Manchurian',
            description: '1 Plate | Spicy',
            rating: 4.6,
            reviews: 214,
            price: 120,
            image:
                'https://images.unsplash.com/photo-1585032226651-759b368d7246?auto=format&fit=crop&w=300&q=80',
          ),
          quantity: 1,
          size: '1 Plate',
          spice: 'Medium',
          extras: [],
        ),
      ],
      total: 140,
      status: OrderStatus.delivered,
    ),
    Order(
      id: 'VC24720115',
      date: '21 May 2024 · 08:10 PM',
      items: [
        OrderItem(
          food: MenuItem(
            id: 'pav-bhaji',
            name: 'Pav Bhaji',
            category: 'Pav Bhaji',
            description: '1 Plate | Special',
            rating: 4.7,
            reviews: 269,
            price: 80,
            image:
                'https://images.unsplash.com/photo-1606491956689-2ea866880c84?auto=format&fit=crop&w=300&q=80',
          ),
          quantity: 1,
          size: '1 Plate',
          spice: 'Medium',
          extras: [],
        ),
      ],
      total: 120,
      status: OrderStatus.cancelled,
    ),
    Order(
      id: 'VC24698102',
      date: '18 May 2024 · 06:30 PM',
      items: [
        OrderItem(
          food: MenuItem(
            id: 'cold-coffee',
            name: 'Cold Coffee',
            category: 'Drinks',
            description: '1 Glass | Chilled',
            rating: 4.6,
            reviews: 168,
            price: 40,
            image:
                'https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=300&q=80',
          ),
          quantity: 1,
          size: '1 Glass',
          spice: 'Mild',
          extras: [],
        ),
      ],
      total: 40,
      status: OrderStatus.delivered,
    ),
  ];

  Future<void> _hydrate() async {
    await _storage.init();
    final sessionJson = await _storage.getSession();
    final cartJson = await _storage.getCart();
    final favJson = await _storage.getFavorites();
    final orderJson = await _storage.getLastOrder();
    final readNotifIds = (await _storage.getReadNotificationIds()).toSet();
    final notificationsEnabled = await _storage.getNotificationsEnabled();

    Session? session;
    if (sessionJson != null && sessionJson.trim() != '{}') {
      try {
        final decoded = jsonDecode(sessionJson) as Map<String, dynamic>;
        if (decoded.containsKey('phone')) {
          session = Session.fromJson(decoded);
        }
      } catch (_) {
        session = null;
      }
    }

    List<CartItem> cart = [];
    if (cartJson != null) {
      try {
        final list = jsonDecode(cartJson) as List;
        cart = list
            .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        await _storage.clearCart();
      }
    }

    List<String> favorites = const [
      'paneer-momos',
      'cheela',
      'pav-bhaji',
      'cold-coffee',
    ];
    if (favJson != null) {
      try {
        favorites = List<String>.from(jsonDecode(favJson) as List);
      } catch (_) {
        favorites = const [
          'paneer-momos',
          'cheela',
          'pav-bhaji',
          'cold-coffee',
        ];
      }
    }

    Order? latestOrder;
    if (orderJson != null && orderJson.trim() != '{}') {
      try {
        final decoded = jsonDecode(orderJson) as Map<String, dynamic>;
        if (decoded.containsKey('id')) {
          latestOrder = Order.fromJson(decoded);
        }
      } catch (_) {
        latestOrder = null;
      }
    }

    final initialOrders = _config.isLiveApiEnabled
        ? <Order>[if (latestOrder != null) latestOrder]
        : <Order>[
            if (latestOrder != null) latestOrder,
            ..._seedOrders.where((o) => o.id != latestOrder?.id),
          ];

    state = state.copyWith(
      hydrated: true,
      session: session,
      cart: cart,
      favoriteIds: favorites,
      latestOrder: latestOrder ??
          (_config.isLiveApiEnabled ? null : _seedOrders.first),
      orders: initialOrders,
      readNotificationIds: readNotifIds,
      notificationsEnabled: notificationsEnabled,
    );
    _persist();

    if (_config.isLiveApiEnabled && session != null) {
      unawaited(_syncAuthenticatedData());
    }
  }

  Future<void> _syncAuthenticatedData() async {
    await refreshProfile();
    if (state.session == null) return;
    await Future.wait([
      refreshAddresses(),
      refreshOrders(),
    ]);
    if (state.notificationsEnabled) {
      await _authRepository?.registerPushTokenIfAvailable();
    }
  }

  void _persist() {
    if (!state.hydrated) return;
    if (state.session != null) {
      unawaited(_storage.saveSession(jsonEncode(state.session!.toJson())));
    }
    unawaited(
      _storage.saveCart(jsonEncode(state.cart.map((e) => e.toJson()).toList())),
    );
    unawaited(_storage.saveFavorites(jsonEncode(state.favoriteIds)));
    if (state.latestOrder != null) {
      unawaited(
        _storage.saveLastOrder(jsonEncode(state.latestOrder!.toJson())),
      );
    }
  }

  void setSession(Session? value, {bool syncRemote = true}) {
    state = state.copyWith(session: value, clearSession: value == null);
    if (value == null) {
      unawaited(_storage.clearSession());
    } else {
      unawaited(_storage.saveSession(jsonEncode(value.toJson())));
      if (syncRemote && _config.isLiveApiEnabled) {
        unawaited(_syncAuthenticatedData());
      }
    }
    _persist();
  }

  Future<void> logout() async {
    try {
      await _authRepository?.logout();
    } catch (_) {
      // Stateless logout always clears local state even on network failure.
    }
    state = state.copyWith(
      clearSession: true,
      cart: [],
      favoriteIds: const [],
      orders: const [],
      addresses: const [],
      selectedAddressId: '',
      rewardCoins: 0,
      appliedCoins: 0,
      recentSearches: const [],
      notificationsRead: false,
      readNotificationIds: const {},
      clearLatestOrder: true,
      clearQuote: true,
      clearQuoteError: true,
      clearLastApiError: true,
      orderNote: '',
    );
    await _storage.clearSession();
    await _storage.clearCart();
    await _storage.clearFavorites();
    await _storage.clearLastOrder();
    await _storage.clearReadNotificationIds();
  }

  void setRestaurant(RestaurantProfileDto? restaurant) {
    if (restaurant == null) return;
    final nextType = !restaurant.serviceDelivery && restaurant.serviceTakeaway
        ? ApiOrderType.takeaway
        : state.orderType;
    state = state.copyWith(restaurant: restaurant, orderType: nextType);
  }

  void setAddresses(List<DeliveryAddress> addresses) {
    var nextSelected = state.selectedAddressId;
    if (addresses.isNotEmpty &&
        !addresses.any((a) => a.id == nextSelected)) {
      final def = addresses.where((a) => a.isDefault).firstOrNull;
      nextSelected = (def ?? addresses.first).id;
    }
    state = state.copyWith(
      addresses: addresses,
      selectedAddressId: nextSelected,
    );
  }

  void setSelectedAddressId(String id) {
    state = state.copyWith(selectedAddressId: id);
  }

  void setOrderType(ApiOrderType type) {
    state = state.copyWith(
      orderType: type,
      clearQuote: true,
      clearQuoteError: true,
    );
  }

  void setOrderNote(String note) {
    state = state.copyWith(orderNote: note);
  }

  void setAppliedCoins(int coins) {
    state = state.copyWith(appliedCoins: coins.clamp(0, state.rewardCoins));
  }

  void addSearchQuery(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final next = [
      trimmed,
      ...state.recentSearches
          .where((e) => e.toLowerCase() != trimmed.toLowerCase()),
    ].take(8).toList();
    state = state.copyWith(recentSearches: next);
  }

  void clearRecentSearches() {
    state = state.copyWith(recentSearches: const []);
  }

  void markNotificationRead(String id) {
    if (state.readNotificationIds.contains(id)) return;
    final next = {...state.readNotificationIds, id};
    final allRead =
        state.notifications.every((n) => next.contains(n.id));
    state = state.copyWith(
      readNotificationIds: next,
      notificationsRead: allRead,
    );
    unawaited(_storage.saveReadNotificationIds(next.toList()));
  }

  void markAllNotificationsRead() {
    final next = {
      ...state.readNotificationIds,
      ...state.notifications.map((n) => n.id),
    };
    state = state.copyWith(
      readNotificationIds: next,
      notificationsRead: true,
    );
    unawaited(_storage.saveReadNotificationIds(next.toList()));
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    await _storage.saveNotificationsEnabled(enabled);
    if (enabled && _config.isLiveApiEnabled && state.session != null) {
      try {
        await _authRepository?.registerPushTokenIfAvailable();
      } catch (_) {
        // Non-fatal if push token registration is unavailable.
      }
    }
  }

  void setCart(List<CartItem> value) {
    state = state.copyWith(
      cart: value,
      clearQuote: true,
      clearQuoteError: true,
    );
    _persist();
  }

  void addCartItems(List<CartItem> items) {
    final current = <CartItem>[...state.cart];
    for (final item in items) {
      final idx = current.indexWhere((c) =>
          c.food.id == item.food.id &&
          c.variantId == item.variantId &&
          c.size == item.size &&
          c.spice == item.spice &&
          c.servingStyle == item.servingStyle &&
          _listEquals(c.extras, item.extras) &&
          _listEquals(c.modifierIds, item.modifierIds));
      if (idx != -1) {
        current[idx] = CartItem(
          food: current[idx].food,
          quantity: (current[idx].quantity + item.quantity)
              .clamp(1, AppConfig.maxQtyPerLine),
          size: current[idx].size,
          spice: current[idx].spice,
          extras: current[idx].extras,
          servingStyle: current[idx].servingStyle,
          unitPrice: item.unitPrice ?? current[idx].unitPrice,
          variantId: current[idx].variantId,
          modifierIds: current[idx].modifierIds,
          lineNote: item.lineNote ?? current[idx].lineNote,
        );
      } else {
        current.add(CartItem(
          food: item.food,
          quantity: item.quantity.clamp(1, AppConfig.maxQtyPerLine),
          size: item.size,
          spice: item.spice,
          extras: item.extras,
          servingStyle: item.servingStyle,
          unitPrice: item.unitPrice,
          variantId: item.variantId,
          modifierIds: item.modifierIds,
          lineNote: item.lineNote,
        ));
      }
    }
    state = state.copyWith(
      cart: current,
      clearQuote: true,
      clearQuoteError: true,
    );
    _persist();
  }

  void updateQuantity(String foodId, int quantity) {
    final clamped = quantity.clamp(1, AppConfig.maxQtyPerLine);
    state = state.copyWith(
      cart: state.cart.map((item) {
        if (item.food.id == foodId) {
          return CartItem(
            food: item.food,
            quantity: clamped,
            size: item.size,
            spice: item.spice,
            extras: item.extras,
            servingStyle: item.servingStyle,
            unitPrice: item.unitPrice,
            variantId: item.variantId,
            modifierIds: item.modifierIds,
            lineNote: item.lineNote,
          );
        }
        return item;
      }).toList(),
      clearQuote: true,
      clearQuoteError: true,
    );
    _persist();
  }

  void removeFromCart(String foodId) {
    state = state.copyWith(
      cart: state.cart.where((item) => item.food.id != foodId).toList(),
      clearQuote: true,
      clearQuoteError: true,
    );
    _persist();
  }

  void clearCart() {
    state = state.copyWith(
      cart: [],
      appliedCoins: 0,
      clearQuote: true,
      clearQuoteError: true,
    );
    _persist();
  }

  void toggleFavorite(String id) {
    state = state.copyWith(
      favoriteIds: state.favoriteIds.contains(id)
          ? state.favoriteIds.where((e) => e != id).toList()
          : [...state.favoriteIds, id],
    );
    _persist();
  }

  void setRegistrationDraft(RegistrationDraft? value) {
    state = state.copyWith(
      registrationDraft: value,
      clearRegistrationDraft: value == null,
    );
  }

  // -------------------------------------------------------------------------
  // Live API Actions
  // -------------------------------------------------------------------------

  Future<Session> verifyOtpAndLogin(String code) async {
    final repo = _authRepository;
    final phone = state.registrationDraft?.phone;
    if (repo == null) {
      throw Exception('Auth repository unavailable');
    }
    final session = await repo.verifyOtpAndAuthenticate(code, phone: phone);
    if (session.name.trim().isNotEmpty) {
      state = state.copyWith(
        registrationDraft: RegistrationDraft(
          phone: session.phone.isNotEmpty ? session.phone : (phone ?? ''),
          name: session.name,
          email: session.email,
        ),
      );
    }
    return session;
  }

  Future<String?> refreshProfile() async {
    final repo = _authRepository;
    if (repo == null || !_config.isLiveApiEnabled) return null;
    try {
      final fresh = await repo.fetchProfile();
      if (fresh != null) {
        state = state.copyWith(session: fresh, clearLastApiError: true);
        _persist();
      }
      return null;
    } on CustomerApiException catch (e) {
      if (e.isUnauthorized || e.isForbidden) {
        await logout();
        return e.displayMessage;
      }
      state = state.copyWith(lastApiError: e.displayMessage);
      return e.displayMessage;
    } catch (_) {
      const message = 'Unable to refresh profile. Showing saved details.';
      state = state.copyWith(lastApiError: message);
      return message;
    }
  }

  Future<Session?> updateCustomerProfile({
    required String name,
    String? email,
    String? dob,
    bool clearDob = false,
    String? gender,
    bool clearGender = false,
  }) async {
    final existing = state.session;
    final cleanedEmail = (email == null || email.trim().isEmpty)
        ? null
        : email.trim();
    final cleanedDob = (dob == null || dob.trim().isEmpty) ? null : dob.trim();
    final cleanedGender =
        (gender == null || gender.trim().isEmpty) ? null : gender.trim();
    if (_config.isLiveApiEnabled && _authRepository != null) {
      final updated = await _authRepository.updateProfile(
        name: name.trim(),
        email: cleanedEmail,
        clearEmail: cleanedEmail == null,
        dob: cleanedDob,
        clearDob: clearDob,
        gender: cleanedGender,
        clearGender: clearGender,
      );
      if (updated != null) {
        final merged = updated.copyWith(
          dob: clearDob ? null : (cleanedDob ?? existing?.dob),
          clearDob: clearDob,
          gender: clearGender ? null : (cleanedGender ?? existing?.gender),
          clearGender: clearGender,
        );
        await _storage.saveSession(jsonEncode(merged.toJson()));
        setSession(merged, syncRemote: false);
        return merged;
      }
    }
    final local = Session(
      id: existing?.id,
      phone: existing?.phone ?? state.registrationDraft?.phone ?? '',
      name: name.trim(),
      email: cleanedEmail,
      dob: clearDob ? null : (cleanedDob ?? existing?.dob),
      gender: clearGender ? null : (cleanedGender ?? existing?.gender),
    );
    await _storage.saveSession(jsonEncode(local.toJson()));
    setSession(local, syncRemote: false);
    return local;
  }

  Future<void> refreshAddresses() async {
    final repo = _addressRepository;
    if (repo == null) return;
    try {
      final list = await repo.getAddresses();
      setAddresses(list);
    } on CustomerApiException catch (e) {
      if (e.isUnauthorized) {
        await logout();
      } else {
        state = state.copyWith(lastApiError: e.displayMessage);
      }
    } catch (_) {
      // Keep existing addresses on transient errors.
    }
  }

  Future<void> refreshOrders() async {
    final repo = _orderRepository;
    if (repo == null) return;
    try {
      final list = await repo.getOrders();
      state = state.copyWith(
        orders: list,
        latestOrder: list.isNotEmpty ? list.first : state.latestOrder,
        clearLastApiError: true,
      );
      _persist();
    } on CustomerApiException catch (e) {
      if (e.isUnauthorized) {
        await logout();
      } else {
        state = state.copyWith(lastApiError: e.displayMessage);
      }
    } catch (_) {
      // Keep cached orders if offline.
    }
  }

  Future<Order?> fetchOrderDetail(String orderId) async {
    final repo = _orderRepository;
    if (repo == null) {
      return state.orders.where((o) => o.id == orderId).firstOrNull;
    }
    try {
      final detail = await repo.getOrder(orderId);
      if (detail != null) {
        final exists = state.orders.any((o) => o.id == detail.id);
        final updated = exists
            ? state.orders
                .map((o) => o.id == detail.id ? detail : o)
                .toList(growable: false)
            : [detail, ...state.orders];
        state = state.copyWith(
          orders: updated,
          latestOrder: state.latestOrder?.id == detail.id
              ? detail
              : state.latestOrder,
        );
        _persist();
      }
      return detail;
    } on CustomerApiException catch (e) {
      if (e.isUnauthorized) {
        await logout();
      }
      rethrow;
    }
  }

  Future<OrderQuoteDto?> quoteCart({
    String? restaurantId,
    ApiOrderType? orderType,
  }) async {
    final repo = _orderRepository;
    final targetRestaurantId = restaurantId ?? state.restaurant?.id;
    if (repo == null ||
        !_config.isLiveApiEnabled ||
        state.cart.isEmpty ||
        targetRestaurantId == null ||
        targetRestaurantId.isEmpty) {
      return null;
    }
    state = state.copyWith(isQuoting: true, clearQuoteError: true);
    try {
      final quote = await repo.quoteOrder(
        QuoteOrderRequest(
          restaurantId: targetRestaurantId,
          orderType: orderType ?? state.orderType,
          items: state.cart
              .map((e) => e.toOrderItemInput())
              .toList(growable: false),
        ),
      );
      state = state.copyWith(
        quote: quote,
        isQuoting: false,
        clearQuoteError: true,
      );
      return quote;
    } on CustomerApiException catch (e) {
      state = state.copyWith(
        isQuoting: false,
        quoteError: e.displayMessage,
      );
      if (e.isUnauthorized) {
        await logout();
      }
      return null;
    } catch (e) {
      state = state.copyWith(
        isQuoting: false,
        quoteError: e.toString().replaceAll('Exception: ', ''),
      );
      return null;
    }
  }

  Future<Order?> placeCustomerOrder({
    required ApiPaymentMethod paymentMethod,
    String? addressId,
    String? restaurantId,
    ApiOrderType? orderType,
    String? note,
    String? idempotencyKey,
    int? fallbackFinalTotalRupees,
  }) async {
    if (state.cart.isEmpty) return null;

    if (!_config.isLiveApiEnabled) {
      final selected = state.addresses
          .where((a) => a.id == (addressId ?? state.selectedAddressId))
          .firstOrNull;
      return createOrder(
        address: selected,
        finalTotal: fallbackFinalTotalRupees,
      );
    }

    final resolvedRestaurantId = restaurantId ?? state.restaurant?.id ?? '';
    if (_orderRepository == null || resolvedRestaurantId.isEmpty) {
      const err = CustomerApiException(
        statusCode: 503,
        code: 'RESTAURANT_NOT_LOADED',
        message: 'Restaurant details are unavailable. Please retry when online.',
      );
      state = state.copyWith(lastApiError: err.displayMessage);
      throw err;
    }

    final targetRestaurantId = restaurantId ?? state.restaurant!.id;
    final resolvedType = orderType ?? state.orderType;
    final resolvedAddressId = resolvedType == ApiOrderType.delivery
        ? (addressId ?? state.selectedAddress?.id ?? state.selectedAddressId)
        : null;

    state = state.copyWith(isBusy: true, clearLastApiError: true);
    try {
      final created = await _orderRepository.createCustomerOrder(
        CreateOrderRequest(
          restaurantId: targetRestaurantId,
          orderType: resolvedType,
          idempotencyKey: idempotencyKey ?? const Uuid().v4(),
          addressId: resolvedAddressId,
          paymentMethod: paymentMethod,
          note: note ?? state.orderNote,
          items: state.cart
              .map((e) => e.toOrderItemInput())
              .toList(growable: false),
        ),
      );

      final earned = created.total ~/ AppConfig.coinsPerRupee;
      final nextCoins =
          (state.rewardCoins - state.appliedCoins + earned).clamp(0, 99999);

      state = state.copyWith(
        isBusy: false,
        latestOrder: created,
        orders: [created, ...state.orders.where((o) => o.id != created.id)],
        cart: [],
        appliedCoins: 0,
        orderNote: '',
        clearQuote: true,
        clearQuoteError: true,
        rewardCoins: nextCoins,
      );
      _persist();
      return created;
    } on CustomerApiException catch (e) {
      state = state.copyWith(isBusy: false, lastApiError: e.displayMessage);
      if (e.isUnauthorized) {
        await logout();
      }
      rethrow;
    } catch (e) {
      state = state.copyWith(
        isBusy: false,
        lastApiError: e.toString().replaceAll('Exception: ', ''),
      );
      rethrow;
    }
  }

  Order? createOrder({DeliveryAddress? address, int? finalTotal}) {
    if (state.cart.isEmpty) return null;
    final millis = DateTime.now().millisecondsSinceEpoch.toString();
    final suffix =
        millis.length > 8 ? millis.substring(millis.length - 8) : millis;
    final now = DateTime.now();
    final hour12 = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final ampm = now.hour >= 12 ? 'PM' : 'AM';
    final int total =
        finalTotal ?? state.cart.fold<int>(0, (sum, e) => sum + e.lineTotal);
    final order = Order(
      id: 'VC$suffix',
      date:
          'Today · ${hour12.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} $ampm',
      items: state.cart
          .map((e) => OrderItem(
                food: e.food,
                quantity: e.quantity,
                size: e.size,
                spice: e.spice,
                extras: e.extras,
              ))
          .toList(),
      total: total,
      status: OrderStatus.outForDelivery,
      address: address,
    );
    final earned = total ~/ AppConfig.coinsPerRupee;
    final nextCoins =
        (state.rewardCoins - state.appliedCoins + earned).clamp(0, 99999);
    state = state.copyWith(
      latestOrder: order,
      orders: [order, ...state.orders],
      cart: [],
      appliedCoins: 0,
      rewardCoins: nextCoins,
    );
    _persist();
    return order;
  }

  void cancelOrder(String orderId) {
    final updated = state.orders.map((o) {
      if (o.id == orderId) {
        return Order(
          id: o.id,
          date: o.date,
          items: o.items,
          total: o.total,
          status: OrderStatus.cancelled,
          address: o.address,
          orderNumber: o.orderNumber,
          orderType: o.orderType,
          apiStatus: ApiOrderStatus.voided,
          subtotal: o.subtotal,
          taxTotal: o.taxTotal,
          deliveryFee: o.deliveryFee,
          roundOff: o.roundOff,
          grandTotal: o.grandTotal,
          note: o.note,
          createdAt: o.createdAt,
          restaurant: o.restaurant,
          payments: o.payments,
          delivery: o.delivery,
        );
      }
      return o;
    }).toList();
    final updatedLatest = state.latestOrder?.id == orderId
        ? updated.firstWhere((o) => o.id == orderId)
        : state.latestOrder;
    state = state.copyWith(orders: updated, latestOrder: updatedLatest);
    _persist();
  }
}

bool _listEquals(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  final sortedA = [...a]..sort();
  final sortedB = [...b]..sort();
  for (int i = 0; i < sortedA.length; i++) {
    if (sortedA[i] != sortedB[i]) return false;
  }
  return true;
}

final appStateProvider =
    StateNotifierProvider<AppStateNotifier, AppState>((ref) {
  return AppStateNotifier(
    StorageService.instance,
    authRepository: ref.watch(authRepositoryProvider),
    addressRepository: ref.watch(addressRepositoryProvider),
    orderRepository: ref.watch(orderRepositoryProvider),
    config: ref.watch(appConfigProvider),
  );
});
