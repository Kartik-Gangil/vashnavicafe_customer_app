import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/data/models/menu_item.dart';

class OrderItem {
  const OrderItem({
    required this.food,
    required this.quantity,
    required this.size,
    required this.spice,
    required this.extras,
    this.unitPrice,
    this.lineTotal,
    this.lineNote,
  });

  final MenuItem food;
  final int quantity;
  final String size;
  final String spice;
  final List<String> extras;
  final int? unitPrice;
  final int? lineTotal;
  final String? lineNote;

  factory OrderItem.fromApi(OrderLineItemDto dto) {
    final unit = dto.unitPrice.round();
    return OrderItem(
      food: MenuItem(
        id: dto.menuItemId ?? dto.id ?? dto.name,
        name: dto.name,
        category: '',
        description: dto.variantName ?? '',
        rating: 4.6,
        reviews: 0,
        price: unit,
        image: dto.imageUrl ?? '',
      ),
      quantity: dto.quantity,
      size: dto.variantName ?? 'Regular',
      spice: 'Medium',
      extras: dto.modifiers,
      unitPrice: unit,
      lineTotal: dto.lineTotal.round(),
      lineNote: dto.lineNote,
    );
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        food: MenuItem.fromJson(json['food'] as Map<String, dynamic>),
        quantity: (json['quantity'] as num).toInt(),
        size: json['size'] as String,
        spice: json['spice'] as String,
        extras: List<String>.from(json['extras'] as List),
        unitPrice: (json['unitPrice'] as num?)?.toInt(),
        lineTotal: (json['lineTotal'] as num?)?.toInt(),
        lineNote: json['lineNote'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'food': food.toJson(),
        'quantity': quantity,
        'size': size,
        'spice': spice,
        'extras': extras,
        if (unitPrice != null) 'unitPrice': unitPrice,
        if (lineTotal != null) 'lineTotal': lineTotal,
        if (lineNote != null) 'lineNote': lineNote,
      };
}
