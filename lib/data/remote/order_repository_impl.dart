import 'package:customer_app/core/config/app_config.dart';
import 'package:customer_app/core/network/customer_api_client.dart';
import 'package:customer_app/core/network/customer_api_exception.dart';
import 'package:customer_app/core/storage/secure_token_storage.dart';
import 'package:customer_app/data/models/cart_item.dart';
import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/data/models/order.dart';
import 'package:customer_app/data/repositories/order_repository.dart';

class OrderRepositoryImpl implements OrderRepository {
  OrderRepositoryImpl({
    required this.apiClient,
    required this.tokenStorage,
    required this.config,
  });

  final CustomerApiClient apiClient;
  final TokenStorage tokenStorage;
  final AppConfig config;

  @override
  Future<List<Order>> getOrders() async {
    try {
      final list = await apiClient.listOrders();
      return list.map(Order.fromApi).toList(growable: false);
    } on CustomerApiException catch (e) {
      if (e.isUnauthorized) {
        await tokenStorage.deleteAccessToken();
      }
      rethrow;
    }
  }

  @override
  Future<Order?> getOrder(String orderId) async {
    try {
      final dto = await apiClient.getOrderDetail(orderId);
      return Order.fromApi(dto);
    } on CustomerApiException catch (e) {
      if (e.isUnauthorized) {
        await tokenStorage.deleteAccessToken();
      }
      if (e.isNotFound) return null;
      rethrow;
    }
  }

  @override
  Future<OrderQuoteDto> quoteOrder(QuoteOrderRequest request) async {
    try {
      return await apiClient.quoteOrder(request);
    } on CustomerApiException catch (e) {
      if (e.isUnauthorized) {
        await tokenStorage.deleteAccessToken();
      }
      rethrow;
    }
  }

  @override
  Future<Order> createCustomerOrder(CreateOrderRequest request) async {
    try {
      final dto = await apiClient.createOrder(request);
      return Order.fromApi(dto);
    } on CustomerApiException catch (e) {
      if (e.isUnauthorized) {
        await tokenStorage.deleteAccessToken();
      }
      rethrow;
    }
  }

  @override
  Future<Order> createOrder({
    required List<CartItem> items,
    required String idempotencyKey,
  }) async {
    final restaurant = await apiClient.getRestaurant(config.restaurantUsername);
    return createCustomerOrder(
      CreateOrderRequest(
        restaurantId: restaurant.id,
        orderType: ApiOrderType.takeaway,
        idempotencyKey: idempotencyKey,
        paymentMethod: ApiPaymentMethod.cod,
        items: items.map((e) => e.toOrderItemInput()).toList(growable: false),
      ),
    );
  }
}
