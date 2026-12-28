import 'package:customer_app/core/money/money.dart';
import 'package:customer_app/data/models/customer_api_models.dart';

class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.rating,
    required this.reviews,
    required this.price,
    required this.image,
    this.categoryId,
    this.dietaryType,
    this.available = true,
    this.disabledReason,
    this.taxRate = 0,
    this.taxInclusive = false,
    this.variants = const [],
    this.modifierGroups = const [],
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final double rating;
  final int reviews;
  final int price; // rupees
  final String image;
  final String? categoryId;
  final String? dietaryType;
  final bool available;
  final String? disabledReason;
  final double taxRate;
  final bool taxInclusive;
  final List<ApiMenuVariantDto> variants;
  final List<ApiMenuModifierGroupDto> modifierGroups;

  factory MenuItem.fromApi(
    ApiMenuItemDto dto, {
    required String categoryName,
  }) {
    return MenuItem(
      id: dto.id,
      name: dto.name,
      category: categoryName,
      description: dto.shortDescription ?? dto.longDescription ?? '',
      rating: 4.6,
      reviews: 120,
      price: dto.price.round(),
      image: dto.resolvedImageUrl,
      categoryId: dto.categoryId,
      dietaryType: dto.dietaryType,
      available: dto.available && dto.isActive,
      disabledReason: dto.disabledReason,
      taxRate: dto.tax.rate,
      taxInclusive: dto.tax.inclusive,
      variants: dto.variants,
      modifierGroups: dto.modifierGroups,
    );
  }

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json['id'] as String,
        name: json['name'] as String,
        category: json['category'] as String,
        description: json['description'] as String,
        rating: (json['rating'] as num).toDouble(),
        reviews: (json['reviews'] as num).toInt(),
        price: (json['price'] as num).toInt(),
        image: json['image'] as String,
        categoryId: json['categoryId'] as String?,
        dietaryType: json['dietaryType'] as String?,
        available: (json['available'] as bool?) ?? true,
        disabledReason: json['disabledReason'] as String?,
        taxRate: (json['taxRate'] as num?)?.toDouble() ?? 0,
        taxInclusive: (json['taxInclusive'] as bool?) ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'description': description,
        'rating': rating,
        'reviews': reviews,
        'price': price,
        'image': image,
        if (categoryId != null) 'categoryId': categoryId,
        if (dietaryType != null) 'dietaryType': dietaryType,
        'available': available,
        if (disabledReason != null) 'disabledReason': disabledReason,
        'taxRate': taxRate,
        'taxInclusive': taxInclusive,
      };

  Money get priceMoney => Money.rupees(price);
}
