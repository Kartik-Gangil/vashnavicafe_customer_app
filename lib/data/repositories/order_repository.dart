import 'package:customer_app/data/models/cart_item.dart';
import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/data/models/order.dart';

abstract class OrderRepository {
  Future<List<Order>> getOrders();
  Future<Order?> getOrder(String orderId);
  Future<OrderQuoteDto> quoteOrder(QuoteOrderRequest request);
  Future<Order> createCustomerOrder(CreateOrderRequest request);
  Future<Order> createOrder({
    required List<CartItem> items,
    required String idempotencyKey,
  });
}
