import 'package:customer_app/data/models/app_notification.dart';
import 'package:customer_app/data/models/cart_item.dart';
import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/data/models/delivery_address.dart';
import 'package:customer_app/data/models/order.dart';
import 'package:customer_app/data/models/registration_draft.dart';
import 'package:customer_app/data/models/session.dart';

class AppState {
  const AppState({
    required this.hydrated,
    required this.session,
    required this.cart,
    required this.favoriteIds,
    required this.registrationDraft,
    required this.latestOrder,
    this.orders = const [],
    this.addresses = const [],
    this.selectedAddressId = 'home',
    this.restaurant,
    this.orderType = ApiOrderType.delivery,
    this.orderNote = '',
    this.quote,
    this.quoteError,
    this.isQuoting = false,
    this.isBusy = false,
    this.lastApiError,
    this.rewardCoins = 120,
    this.appliedCoins = 0,
    this.recentSearches = const [
      'Paneer Momos',
      'Cheese Burst Pizza',
      'Pav Bhaji',
      'Cold Coffee',
    ],
    this.notificationsRead = false,
    this.readNotificationIds = const {},
    this.notificationsEnabled = true,
  });

  final bool hydrated;
  final Session? session;
  final List<CartItem> cart;
  final List<String> favoriteIds;
  final RegistrationDraft? registrationDraft;
  final Order? latestOrder;
  final List<Order> orders;
  final List<DeliveryAddress> addresses;
  final String selectedAddressId;
  final RestaurantProfileDto? restaurant;
  final ApiOrderType orderType;
  final String orderNote;
  final OrderQuoteDto? quote;
  final String? quoteError;
  final bool isQuoting;
  final bool isBusy;
  final String? lastApiError;
  final int rewardCoins;
  final int appliedCoins;
  final List<String> recentSearches;
  final bool notificationsRead;
  final Set<String> readNotificationIds;
  final bool notificationsEnabled;

  List<AppNotification> get notifications => buildOrderNotifications(orders);

  int get unreadNotificationCount => notifications
      .where((n) => !readNotificationIds.contains(n.id))
      .length;

  int get cartCount => cart.fold(0, (sum, item) => sum + item.quantity);
  int get cartBadge => cartCount > 9 ? 9 : cartCount;

  DeliveryAddress? get selectedAddress {
    if (addresses.isEmpty) return null;
    for (final a in addresses) {
      if (a.id == selectedAddressId) return a;
    }
    for (final a in addresses) {
      if (a.isDefault) return a;
    }
    return addresses.first;
  }

  AppState copyWith({
    bool? hydrated,
    Session? session,
    bool clearSession = false,
    List<CartItem>? cart,
    List<String>? favoriteIds,
    RegistrationDraft? registrationDraft,
    bool clearRegistrationDraft = false,
    Order? latestOrder,
    bool clearLatestOrder = false,
    List<Order>? orders,
    List<DeliveryAddress>? addresses,
    String? selectedAddressId,
    RestaurantProfileDto? restaurant,
    ApiOrderType? orderType,
    String? orderNote,
    OrderQuoteDto? quote,
    bool clearQuote = false,
    String? quoteError,
    bool clearQuoteError = false,
    bool? isQuoting,
    bool? isBusy,
    String? lastApiError,
    bool clearLastApiError = false,
    int? rewardCoins,
    int? appliedCoins,
    List<String>? recentSearches,
    bool? notificationsRead,
    Set<String>? readNotificationIds,
    bool? notificationsEnabled,
  }) {
    return AppState(
      hydrated: hydrated ?? this.hydrated,
      session: clearSession ? null : (session ?? this.session),
      cart: cart ?? this.cart,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      registrationDraft: clearRegistrationDraft
          ? null
          : (registrationDraft ?? this.registrationDraft),
      latestOrder: clearLatestOrder ? null : (latestOrder ?? this.latestOrder),
      orders: orders ?? this.orders,
      addresses: addresses ?? this.addresses,
      selectedAddressId: selectedAddressId ?? this.selectedAddressId,
      restaurant: restaurant ?? this.restaurant,
      orderType: orderType ?? this.orderType,
      orderNote: orderNote ?? this.orderNote,
      quote: clearQuote ? null : (quote ?? this.quote),
      quoteError: clearQuoteError ? null : (quoteError ?? this.quoteError),
      isQuoting: isQuoting ?? this.isQuoting,
      isBusy: isBusy ?? this.isBusy,
      lastApiError:
          clearLastApiError ? null : (lastApiError ?? this.lastApiError),
      rewardCoins: rewardCoins ?? this.rewardCoins,
      appliedCoins: appliedCoins ?? this.appliedCoins,
      recentSearches: recentSearches ?? this.recentSearches,
      notificationsRead: notificationsRead ?? this.notificationsRead,
      readNotificationIds: readNotificationIds ?? this.readNotificationIds,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }

  factory AppState.initial() => const AppState(
        hydrated: false,
        session: null,
        cart: [],
        favoriteIds: ['paneer-momos', 'cheela', 'pav-bhaji', 'cold-coffee'],
        registrationDraft: null,
        latestOrder: null,
      );
}
