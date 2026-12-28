import 'package:customer_app/core/config/app_config.dart';
import 'package:customer_app/core/money/money.dart';
import 'package:customer_app/data/models/cart_item.dart';
import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/data/models/delivery_address.dart';
import 'package:customer_app/data/models/menu_item.dart';
import 'package:customer_app/data/models/order.dart';
import 'package:customer_app/data/models/order_item.dart';
import 'package:customer_app/data/repositories/order_repository.dart';
import 'package:customer_app/features/cart/pricing.dart';

class OrderRepositoryMock implements OrderRepository {
  final List<Order> _orders = [
    const Order(
      id: 'VC24751236',
      date: '25 May 2024 · 07:45 PM',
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
                'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?auto=format&fit=crop&w=400&q=80',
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
                'https://images.unsplash.com/photo-1626776876729-bab4369a5a33?auto=format&fit=crop&w=400&q=80',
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
                'https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=400&q=80',
          ),
          quantity: 1,
          size: '1 Glass',
          spice: 'Mild',
          extras: [],
        ),
      ],
      total: 210,
      status: OrderStatus.outForDelivery,
      address: DeliveryAddress(
        id: 'home',
        label: 'Home',
        address: 'Vaishali Nagar, Near Amrapali Circle, Jaipur - 302021',
        name: 'Rahul Sharma',
        phone: '9876543210',
        pincode: '302021',
      ),
    ),
  ];

  @override
  Future<List<Order>> getOrders() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return List.unmodifiable(_orders);
  }

  @override
  Future<OrderQuoteDto> quoteOrder(QuoteOrderRequest request) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final subtotal = request.items.fold<double>(
      0,
      (sum, item) => sum + (item.quantity * 80),
    );
    final bill = computeBill(
      itemTotal: Money.rupees(subtotal.round()),
      cfg: defaultPricingConfig(),
    );
    return OrderQuoteDto(
      restaurantId: request.restaurantId,
      orderType: request.orderType,
      subtotal: subtotal,
      taxTotal: bill.gst.paise / 100.0,
      deliveryFee: request.orderType == ApiOrderType.delivery
          ? (bill.delivery.paise / 100.0)
          : 0,
      roundOff: 0,
      grandTotal: bill.toPay.paise / 100.0,
      minDeliveryOrder: 0,
    );
  }

  @override
  Future<Order> createCustomerOrder(CreateOrderRequest request) async {
    return createOrder(
      items: const [],
      idempotencyKey: request.idempotencyKey,
    );
  }

  @override
  Future<Order> createOrder({
    required List<CartItem> items,
    required String idempotencyKey,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final millis = DateTime.now().millisecondsSinceEpoch.toString();
    final suffix =
        millis.length > 8 ? millis.substring(millis.length - 8) : millis;
    final id = 'VC$suffix';
    final order = Order(
      id: id,
      date:
          'Today · ${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')} PM',
      items: items
          .map((e) => OrderItem(
                food: e.food,
                quantity: e.quantity,
                size: e.size,
                spice: e.spice,
                extras: e.extras,
              ))
          .toList(),
      total: items.fold(0, (sum, e) => sum + e.lineTotal),
      status: OrderStatus.outForDelivery,
    );
    _orders.insert(0, order);
    return order;
  }

  @override
  Future<Order?> getOrder(String orderId) async {
    await Future.delayed(const Duration(milliseconds: 120));
    return _orders.firstWhereOrNull((o) => o.id == orderId);
  }
}

extension FirstWhereOrNull<T> on List<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final e in this) {
      if (test(e)) return e;
    }
    return null;
  }
}
