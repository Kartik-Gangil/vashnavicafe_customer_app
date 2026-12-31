import 'package:customer_app/data/models/order.dart';

enum AppNotificationCategory {
  order,
  delivery,
  otp,
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.orderId,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.category,
  });

  final String id;
  final String orderId;
  final String title;
  final String body;
  final DateTime createdAt;
  final AppNotificationCategory category;
}

/// Derives live, order-backed notifications from real customer orders so the
/// notification feed never shows hardcoded/fake order IDs or stale promo copy.
List<AppNotification> buildOrderNotifications(List<Order> orders) {
  final items = <AppNotification>[];

  for (final order in orders) {
    final code = order.displayCode;
    final del = order.delivery;
    final baseTime = order.createdAt ?? DateTime.now();

    if (del != null && del.hasVisibleOtp) {
      final otp = del.deliveryOtp!.trim();
      final otpTime = del.outForDeliveryAt ??
          del.pickedUpAt ??
          del.assignedAt ??
          baseTime;
      items.add(
        AppNotification(
          id: 'order:${order.id}:otp:$otp',
          orderId: order.id,
          title: 'Delivery OTP Ready',
          body:
              'Your handover OTP for order $code is $otp. Share it with your delivery partner when the order arrives.',
          createdAt: otpTime,
          category: AppNotificationCategory.otp,
        ),
      );
    }

    final (title, body, eventTime, category) = switch (order.status) {
      OrderStatus.placed => (
          'Order Placed',
          'Your order $code has been placed and is awaiting kitchen confirmation.',
          baseTime,
          AppNotificationCategory.order,
        ),
      OrderStatus.accepted => (
          'Order Confirmed',
          'Your order $code has been accepted by the kitchen.',
          baseTime,
          AppNotificationCategory.order,
        ),
      OrderStatus.preparing => (
          'Preparing Your Order',
          'Our kitchen is preparing your order $code.',
          baseTime,
          AppNotificationCategory.order,
        ),
      OrderStatus.ready => (
          'Order Ready',
          'Your order $code is freshly packed and ready.',
          del?.pickedUpAt ?? baseTime,
          AppNotificationCategory.order,
        ),
      OrderStatus.riderAssigned => (
          'Delivery Partner Assigned',
          del?.rider != null
              ? '${del!.rider!.name} has been assigned to deliver order $code.'
              : 'A delivery partner has been assigned to order $code.',
          del?.assignedAt ?? baseTime,
          AppNotificationCategory.delivery,
        ),
      OrderStatus.outForDelivery => (
          'Out for Delivery',
          del?.estimatedMinutes != null
              ? 'Order $code is on the way (ETA ${del!.estimatedMinutes} mins).'
              : 'Order $code is on the way to your doorstep.',
          del?.outForDeliveryAt ?? baseTime,
          AppNotificationCategory.delivery,
        ),
      OrderStatus.delivered => (
          'Order Delivered',
          'Your order $code has been delivered successfully.',
          del?.deliveredAt ?? baseTime,
          AppNotificationCategory.order,
        ),
      OrderStatus.cancelled => (
          'Order Cancelled',
          'Your order $code has been cancelled.',
          baseTime,
          AppNotificationCategory.order,
        ),
    };

    items.add(
      AppNotification(
        id: 'order:${order.id}:status:${order.status.name}',
        orderId: order.id,
        title: title,
        body: body,
        createdAt: eventTime,
        category: category,
      ),
    );
  }

  items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return items;
}
