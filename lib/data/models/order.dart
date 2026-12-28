import 'package:intl/intl.dart';
import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/data/models/delivery_address.dart';
import 'package:customer_app/data/models/order_item.dart';

enum OrderStatus {
  placed,
  accepted,
  preparing,
  ready,
  riderAssigned,
  outForDelivery,
  delivered,
  cancelled,
}

class Order {
  const Order({
    required this.id,
    required this.date,
    required this.items,
    required this.total,
    required this.status,
    this.address,
    this.orderNumber,
    this.orderType = ApiOrderType.delivery,
    this.apiStatus,
    this.subtotal,
    this.taxTotal,
    this.deliveryFee,
    this.roundOff,
    this.grandTotal,
    this.note,
    this.createdAt,
    this.restaurant,
    this.payments = const [],
    this.delivery,
  });

  final String id;
  final String date;
  final List<OrderItem> items;
  final int total;
  final OrderStatus status;
  final DeliveryAddress? address;

  // Extended API metadata (customer-app-api.json)
  final int? orderNumber;
  final ApiOrderType orderType;
  final ApiOrderStatus? apiStatus;
  final double? subtotal;
  final double? taxTotal;
  final double? deliveryFee;
  final double? roundOff;
  final double? grandTotal;
  final String? note;
  final DateTime? createdAt;
  final OrderRestaurantDto? restaurant;
  final List<OrderPaymentDto> payments;
  final OrderDeliveryDto? delivery;

  String get displayCode =>
      orderNumber != null && orderNumber! > 0 ? '#$orderNumber' : id;

  bool get canCancel {
    switch (status) {
      case OrderStatus.placed:
      case OrderStatus.accepted:
        return true;
      case OrderStatus.preparing:
      case OrderStatus.ready:
      case OrderStatus.riderAssigned:
      case OrderStatus.outForDelivery:
      case OrderStatus.delivered:
      case OrderStatus.cancelled:
        return false;
    }
  }

  static OrderStatus mapStatusFromApi(CustomerOrderDto dto) {
    if (dto.status == ApiOrderStatus.voided) {
      return OrderStatus.cancelled;
    }
    final del = dto.delivery;
    if (del != null) {
      switch (del.status) {
        case ApiDeliveryStatus.cancelled:
        case ApiDeliveryStatus.failed:
          return OrderStatus.cancelled;
        case ApiDeliveryStatus.delivered:
          return OrderStatus.delivered;
        case ApiDeliveryStatus.outForDelivery:
        case ApiDeliveryStatus.pickedUp:
          return OrderStatus.outForDelivery;
        case ApiDeliveryStatus.assigned:
        case ApiDeliveryStatus.accepted:
          return OrderStatus.riderAssigned;
        case ApiDeliveryStatus.unassigned:
          break;
      }
    }
    if (dto.status == ApiOrderStatus.completed) {
      return OrderStatus.delivered;
    }
    final states = dto.items
        .map((i) => (i.state ?? '').toUpperCase())
        .where((s) => s.isNotEmpty && s != 'VOID')
        .toList();
    if (states.any((s) => s == 'SERVED' || s == 'PREPARED')) {
      return OrderStatus.ready;
    }
    if (states.any((s) => s == 'PREPARING')) {
      return OrderStatus.preparing;
    }
    if (states.any((s) => s == 'FIRED')) {
      return OrderStatus.accepted;
    }
    return OrderStatus.placed;
  }

  static String _formatOrderDate(DateTime? dt) {
    if (dt == null) return 'Today';
    final local = dt.toLocal();
    final now = DateTime.now();
    final timeStr = DateFormat('hh:mm a').format(local);
    final isToday = local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
    if (isToday) return 'Today · $timeStr';
    final dateStr = DateFormat('dd/MM/yyyy').format(local);
    return '$dateStr · $timeStr';
  }

  factory Order.fromApi(CustomerOrderDto dto) {
    return Order(
      id: dto.id,
      date: _formatOrderDate(dto.createdAt),
      items: dto.items.map(OrderItem.fromApi).toList(growable: false),
      total: dto.grandTotal.round(),
      status: mapStatusFromApi(dto),
      address:
          dto.address != null ? DeliveryAddress.fromApi(dto.address!) : null,
      orderNumber: dto.orderNumber,
      orderType: dto.orderType,
      apiStatus: dto.status,
      subtotal: dto.subtotal,
      taxTotal: dto.taxTotal,
      deliveryFee: dto.deliveryFee,
      roundOff: dto.roundOff,
      grandTotal: dto.grandTotal,
      note: dto.note,
      createdAt: dto.createdAt,
      restaurant: dto.restaurant,
      payments: dto.payments,
      delivery: dto.delivery,
    );
  }

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String,
        date: json['date'] as String,
        items: (json['items'] as List)
            .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        total: (json['total'] as num).toInt(),
        status: OrderStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => OrderStatus.placed,
        ),
        address: json['address'] != null
            ? DeliveryAddress.fromJson(json['address'] as Map<String, dynamic>)
            : null,
        orderNumber: (json['orderNumber'] as num?)?.toInt(),
        orderType: ApiOrderType.fromApi(json['orderType'] as String?),
        subtotal: (json['subtotal'] as num?)?.toDouble(),
        taxTotal: (json['taxTotal'] as num?)?.toDouble(),
        deliveryFee: (json['deliveryFee'] as num?)?.toDouble(),
        roundOff: (json['roundOff'] as num?)?.toDouble(),
        grandTotal: (json['grandTotal'] as num?)?.toDouble(),
        note: json['note'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'items': items.map((e) => e.toJson()).toList(),
        'total': total,
        'status': status.name,
        'address': address?.toJson(),
        if (orderNumber != null) 'orderNumber': orderNumber,
        'orderType': orderType.apiValue,
        if (subtotal != null) 'subtotal': subtotal,
        if (taxTotal != null) 'taxTotal': taxTotal,
        if (deliveryFee != null) 'deliveryFee': deliveryFee,
        if (roundOff != null) 'roundOff': roundOff,
        if (grandTotal != null) 'grandTotal': grandTotal,
        if (note != null) 'note': note,
      };
}
