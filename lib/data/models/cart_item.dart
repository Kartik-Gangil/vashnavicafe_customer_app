import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/data/models/menu_item.dart';

class CartItem {
  const CartItem({
    required this.food,
    required this.quantity,
    required this.size,
    required this.spice,
    required this.extras,
    this.servingStyle = 'Steamed',
    this.unitPrice,
    this.variantId,
    this.modifierIds = const [],
    this.lineNote,
  });

  final MenuItem food;
  final int quantity;
  final String size; // variant name or "4 Pcs" | "8 Pcs" | "12 Pcs"
  final String spice; // "Mild" | "Medium" | "Spicy"
  final List<String> extras;
  final String servingStyle; // "Steamed" | "Fried" | "Tandoori"
  final int? unitPrice;
  final String? variantId;
  final List<String> modifierIds;
  final String? lineNote;

  OrderItemInputDto toOrderItemInput() {
    final notes = <String>[
      if (lineNote != null && lineNote!.trim().isNotEmpty) lineNote!.trim(),
      if (variantId == null && size.isNotEmpty) 'Portion: $size',
      if (spice.isNotEmpty) 'Spice: $spice',
      if (servingStyle.isNotEmpty) 'Style: $servingStyle',
    ];
    final combinedNote = notes.join(' | ');
    return OrderItemInputDto(
      menuItemId: food.id,
      variantId: variantId,
      modifierIds: modifierIds.take(20).toList(growable: false),
      quantity: quantity.clamp(1, 50),
      lineNote: combinedNote.isEmpty
          ? null
          : (combinedNote.length > 240
              ? combinedNote.substring(0, 240)
              : combinedNote),
    );
  }

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        food: MenuItem.fromJson(json['food'] as Map<String, dynamic>),
        quantity: (json['quantity'] as num).toInt(),
        size: json['size'] as String,
        spice: json['spice'] as String,
        extras: List<String>.from(json['extras'] as List),
        servingStyle: (json['servingStyle'] as String?) ?? 'Steamed',
        unitPrice: (json['unitPrice'] as num?)?.toInt(),
        variantId: json['variantId'] as String?,
        modifierIds: json['modifierIds'] is List
            ? List<String>.from(json['modifierIds'] as List)
            : const [],
        lineNote: json['lineNote'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'food': food.toJson(),
        'quantity': quantity,
        'size': size,
        'spice': spice,
        'extras': extras,
        'servingStyle': servingStyle,
        if (unitPrice != null) 'unitPrice': unitPrice,
        if (variantId != null) 'variantId': variantId,
        if (modifierIds.isNotEmpty) 'modifierIds': modifierIds,
        if (lineNote != null) 'lineNote': lineNote,
      };

  int get effectiveUnitPrice => unitPrice ?? food.price;
  int get lineTotal => effectiveUnitPrice * quantity;
}
