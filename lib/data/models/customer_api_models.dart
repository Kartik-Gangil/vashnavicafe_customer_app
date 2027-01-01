// Enums and DTOs matching customer-app-api.json v1.0.0.

enum ApiOrderType {
  takeaway('TAKEAWAY'),
  delivery('DELIVERY');

  const ApiOrderType(this.apiValue);
  final String apiValue;

  static ApiOrderType fromApi(String? value) {
    switch (value?.toUpperCase()) {
      case 'TAKEAWAY':
        return ApiOrderType.takeaway;
      case 'DELIVERY':
      default:
        return ApiOrderType.delivery;
    }
  }
}

enum ApiOrderStatus {
  open('OPEN'),
  completed('COMPLETED'),
  voided('VOID');

  const ApiOrderStatus(this.apiValue);
  final String apiValue;

  static ApiOrderStatus fromApi(String? value) {
    switch (value?.toUpperCase()) {
      case 'COMPLETED':
        return ApiOrderStatus.completed;
      case 'VOID':
        return ApiOrderStatus.voided;
      case 'OPEN':
      default:
        return ApiOrderStatus.open;
    }
  }
}

enum ApiOrderSource {
  staff('STAFF'),
  selfOrder('SELF_ORDER'),
  customerApp('CUSTOMER_APP');

  const ApiOrderSource(this.apiValue);
  final String apiValue;

  static ApiOrderSource fromApi(String? value) {
    switch (value?.toUpperCase()) {
      case 'STAFF':
        return ApiOrderSource.staff;
      case 'SELF_ORDER':
        return ApiOrderSource.selfOrder;
      case 'CUSTOMER_APP':
      default:
        return ApiOrderSource.customerApp;
    }
  }
}

enum ApiDeliveryStatus {
  unassigned('UNASSIGNED'),
  assigned('ASSIGNED'),
  accepted('ACCEPTED'),
  pickedUp('PICKED_UP'),
  outForDelivery('OUT_FOR_DELIVERY'),
  delivered('DELIVERED'),
  failed('FAILED'),
  cancelled('CANCELLED');

  const ApiDeliveryStatus(this.apiValue);
  final String apiValue;

  static ApiDeliveryStatus fromApi(String? value) {
    switch (value?.toUpperCase()) {
      case 'ASSIGNED':
        return ApiDeliveryStatus.assigned;
      case 'ACCEPTED':
        return ApiDeliveryStatus.accepted;
      case 'PICKED_UP':
        return ApiDeliveryStatus.pickedUp;
      case 'OUT_FOR_DELIVERY':
        return ApiDeliveryStatus.outForDelivery;
      case 'DELIVERED':
        return ApiDeliveryStatus.delivered;
      case 'FAILED':
        return ApiDeliveryStatus.failed;
      case 'CANCELLED':
        return ApiDeliveryStatus.cancelled;
      case 'UNASSIGNED':
      default:
        return ApiDeliveryStatus.unassigned;
    }
  }
}

enum ApiPaymentMethod {
  online('ONLINE'),
  cod('COD');

  const ApiPaymentMethod(this.apiValue);
  final String apiValue;

  static ApiPaymentMethod fromApi(String? value) {
    switch (value?.toUpperCase()) {
      case 'ONLINE':
        return ApiPaymentMethod.online;
      case 'COD':
      default:
        return ApiPaymentMethod.cod;
    }
  }
}

enum ApiPaymentStatus {
  pending('PENDING'),
  authorized('AUTHORIZED'),
  captured('CAPTURED'),
  failed('FAILED'),
  refunded('REFUNDED');

  const ApiPaymentStatus(this.apiValue);
  final String apiValue;

  static ApiPaymentStatus fromApi(String? value) {
    switch (value?.toUpperCase()) {
      case 'AUTHORIZED':
        return ApiPaymentStatus.authorized;
      case 'CAPTURED':
        return ApiPaymentStatus.captured;
      case 'FAILED':
        return ApiPaymentStatus.failed;
      case 'REFUNDED':
        return ApiPaymentStatus.refunded;
      case 'PENDING':
      default:
        return ApiPaymentStatus.pending;
    }
  }
}

enum ApiPaymentProvider {
  manual('MANUAL'),
  razorpay('RAZORPAY'),
  paytm('PAYTM'),
  phonepe('PHONEPE'),
  stripe('STRIPE');

  const ApiPaymentProvider(this.apiValue);
  final String apiValue;

  static ApiPaymentProvider fromApi(String? value) {
    switch (value?.toUpperCase()) {
      case 'RAZORPAY':
        return ApiPaymentProvider.razorpay;
      case 'PAYTM':
        return ApiPaymentProvider.paytm;
      case 'PHONEPE':
        return ApiPaymentProvider.phonepe;
      case 'STRIPE':
        return ApiPaymentProvider.stripe;
      case 'MANUAL':
      default:
        return ApiPaymentProvider.manual;
    }
  }
}

// ---------------------------------------------------------------------------
// Auth & Profile DTOs
// ---------------------------------------------------------------------------

class CustomerSummaryDto {
  const CustomerSummaryDto({
    required this.id,
    required this.phone,
    this.name,
    this.email,
  });

  final String id;
  final String phone;
  final String? name;
  final String? email;

  factory CustomerSummaryDto.fromJson(Map<String, dynamic> json) {
    return CustomerSummaryDto(
      id: (json['id'] as String?) ?? '',
      phone: (json['phone'] as String?) ?? '',
      name: json['name'] as String?,
      email: json['email'] as String?,
    );
  }
}

class VerifyOtpResponse {
  const VerifyOtpResponse({
    required this.accessToken,
    required this.expiresIn,
    required this.customer,
  });

  final String accessToken;
  final int expiresIn;
  final CustomerSummaryDto customer;

  factory VerifyOtpResponse.fromJson(Map<String, dynamic> json) {
    return VerifyOtpResponse(
      accessToken: json['accessToken'] as String,
      expiresIn: (json['expiresIn'] as num?)?.toInt() ?? 2592000,
      customer: CustomerSummaryDto.fromJson(
        (json['customer'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }
}

class CustomerProfileDto {
  const CustomerProfileDto({
    required this.id,
    required this.phone,
    this.name,
    this.email,
    this.isActive = true,
  });

  final String id;
  final String phone;
  final String? name;
  final String? email;
  final bool isActive;

  factory CustomerProfileDto.fromJson(Map<String, dynamic> json) {
    return CustomerProfileDto(
      id: (json['id'] as String?) ?? '',
      phone: (json['phone'] as String?) ?? '',
      name: json['name'] as String?,
      email: json['email'] as String?,
      isActive: (json['isActive'] as bool?) ?? true,
    );
  }
}

class UpdateProfileRequest {
  const UpdateProfileRequest({
    this.name,
    this.email,
    this.includeNullEmail = false,
  });

  final String? name;
  final String? email;
  final bool includeNullEmail;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (name != null) map['name'] = name;
    if (email != null) {
      map['email'] = email;
    } else if (includeNullEmail) {
      map['email'] = null;
    }
    return map;
  }
}

// ---------------------------------------------------------------------------
// Address DTOs
// ---------------------------------------------------------------------------

class CustomerAddressDto {
  const CustomerAddressDto({
    required this.id,
    required this.label,
    this.recipientName,
    this.recipientPhone,
    required this.addressLine1,
    this.addressLine2,
    this.landmark,
    required this.city,
    this.state,
    this.postalCode,
    this.latitude,
    this.longitude,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String? recipientName;
  final String? recipientPhone;
  final String addressLine1;
  final String? addressLine2;
  final String? landmark;
  final String city;
  final String? state;
  final String? postalCode;
  final double? latitude;
  final double? longitude;
  final bool isDefault;

  factory CustomerAddressDto.fromJson(Map<String, dynamic> json) {
    return CustomerAddressDto(
      id: (json['id'] as String?) ?? '',
      label: (json['label'] as String?) ?? 'Home',
      recipientName: json['recipientName'] as String?,
      recipientPhone: json['recipientPhone'] as String?,
      addressLine1: (json['addressLine1'] as String?) ?? '',
      addressLine2: json['addressLine2'] as String?,
      landmark: json['landmark'] as String?,
      city: (json['city'] as String?) ?? '',
      state: json['state'] as String?,
      postalCode: json['postalCode'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      isDefault: (json['isDefault'] as bool?) ?? false,
    );
  }
}

class CreateAddressRequest {
  const CreateAddressRequest({
    required this.label,
    this.recipientName,
    this.recipientPhone,
    required this.addressLine1,
    this.addressLine2,
    this.landmark,
    required this.city,
    this.state,
    this.postalCode,
    this.latitude,
    this.longitude,
    this.isDefault,
  });

  final String label;
  final String? recipientName;
  final String? recipientPhone;
  final String addressLine1;
  final String? addressLine2;
  final String? landmark;
  final String city;
  final String? state;
  final String? postalCode;
  final double? latitude;
  final double? longitude;
  final bool? isDefault;

  Map<String, dynamic> toJson() => {
        'label': label,
        if (recipientName != null && recipientName!.isNotEmpty)
          'recipientName': recipientName,
        if (recipientPhone != null && recipientPhone!.isNotEmpty)
          'recipientPhone': recipientPhone,
        'addressLine1': addressLine1,
        if (addressLine2 != null && addressLine2!.isNotEmpty)
          'addressLine2': addressLine2,
        if (landmark != null && landmark!.isNotEmpty) 'landmark': landmark,
        'city': city,
        if (state != null && state!.isNotEmpty) 'state': state,
        if (postalCode != null && postalCode!.isNotEmpty)
          'postalCode': postalCode,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        if (isDefault != null) 'isDefault': isDefault,
      };
}

class UpdateAddressRequest {
  const UpdateAddressRequest({
    this.label,
    this.recipientName,
    this.recipientPhone,
    this.addressLine1,
    this.addressLine2,
    this.landmark,
    this.city,
    this.state,
    this.postalCode,
    this.latitude,
    this.longitude,
    this.isDefault,
  });

  final String? label;
  final String? recipientName;
  final String? recipientPhone;
  final String? addressLine1;
  final String? addressLine2;
  final String? landmark;
  final String? city;
  final String? state;
  final String? postalCode;
  final double? latitude;
  final double? longitude;
  final bool? isDefault;

  Map<String, dynamic> toJson() => {
        if (label != null) 'label': label,
        if (recipientName != null) 'recipientName': recipientName,
        if (recipientPhone != null) 'recipientPhone': recipientPhone,
        if (addressLine1 != null) 'addressLine1': addressLine1,
        if (addressLine2 != null) 'addressLine2': addressLine2,
        if (landmark != null) 'landmark': landmark,
        if (city != null) 'city': city,
        if (state != null) 'state': state,
        if (postalCode != null) 'postalCode': postalCode,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        if (isDefault != null) 'isDefault': isDefault,
      };
}

// ---------------------------------------------------------------------------
// Restaurant & Menu DTOs
// ---------------------------------------------------------------------------

class RestaurantProfileDto {
  const RestaurantProfileDto({
    required this.id,
    required this.name,
    required this.slug,
    required this.username,
    this.tagline,
    this.brandColor,
    this.logoUrl,
    this.coverUrl,
    this.phone,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.state,
    this.postalCode,
    this.latitude,
    this.longitude,
    this.cuisines = const [],
    this.businessHours = const {},
    this.serviceDineIn = false,
    this.serviceTakeaway = true,
    this.serviceDelivery = true,
    this.deliveryFeeFlat = 0,
    this.minDeliveryOrder = 0,
    this.deliveryRadiusKm,
    this.pricesTaxInclusive = false,
  });

  final String id;
  final String name;
  final String slug;
  final String username;
  final String? tagline;
  final String? brandColor;
  final String? logoUrl;
  final String? coverUrl;
  final String? phone;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? state;
  final String? postalCode;
  final double? latitude;
  final double? longitude;
  final List<String> cuisines;
  final Map<String, dynamic> businessHours;
  final bool serviceDineIn;
  final bool serviceTakeaway;
  final bool serviceDelivery;
  final double deliveryFeeFlat;
  final double minDeliveryOrder;
  final double? deliveryRadiusKm;
  final bool pricesTaxInclusive;

  factory RestaurantProfileDto.fromJson(Map<String, dynamic> json) {
    final rawCuisines = json['cuisines'];
    final rawHours = json['businessHours'];
    return RestaurantProfileDto(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      slug: (json['slug'] as String?) ?? '',
      username: (json['username'] as String?) ?? '',
      tagline: json['tagline'] as String?,
      brandColor: json['brandColor'] as String?,
      logoUrl: json['logoUrl'] as String?,
      coverUrl: json['coverUrl'] as String?,
      phone: json['phone'] as String?,
      addressLine1: json['addressLine1'] as String?,
      addressLine2: json['addressLine2'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      postalCode: json['postalCode'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      cuisines: rawCuisines is List
          ? rawCuisines.map((e) => e.toString()).toList(growable: false)
          : const [],
      businessHours: rawHours is Map<String, dynamic> ? rawHours : const {},
      serviceDineIn: (json['serviceDineIn'] as bool?) ?? false,
      serviceTakeaway: (json['serviceTakeaway'] as bool?) ?? true,
      serviceDelivery: (json['serviceDelivery'] as bool?) ?? true,
      deliveryFeeFlat: (json['deliveryFeeFlat'] as num?)?.toDouble() ?? 0,
      minDeliveryOrder: (json['minDeliveryOrder'] as num?)?.toDouble() ?? 0,
      deliveryRadiusKm: (json['deliveryRadiusKm'] as num?)?.toDouble(),
      pricesTaxInclusive: (json['pricesTaxInclusive'] as bool?) ?? false,
    );
  }
}

class ApiMenuCategoryDto {
  const ApiMenuCategoryDto({
    required this.id,
    required this.name,
    this.description,
    this.sortOrder = 0,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String? description;
  final int sortOrder;
  final bool isActive;

  factory ApiMenuCategoryDto.fromJson(Map<String, dynamic> json) {
    return ApiMenuCategoryDto(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      description: json['description'] as String?,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      isActive: (json['isActive'] as bool?) ?? true,
    );
  }
}

class ApiMenuVariantDto {
  const ApiMenuVariantDto({
    required this.id,
    required this.name,
    required this.price,
  });

  final String id;
  final String name;
  final double price;

  factory ApiMenuVariantDto.fromJson(Map<String, dynamic> json) {
    return ApiMenuVariantDto(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      price: ((json['price'] ?? json['priceRupees']) as num?)?.toDouble() ?? 0,
    );
  }
}

class ApiMenuModifierDto {
  const ApiMenuModifierDto({
    required this.id,
    required this.name,
    required this.priceDelta,
  });

  final String id;
  final String name;
  final double priceDelta;

  factory ApiMenuModifierDto.fromJson(Map<String, dynamic> json) {
    return ApiMenuModifierDto(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      priceDelta:
          ((json['priceDelta'] ?? json['priceDeltaRupees']) as num?)
                  ?.toDouble() ??
              0,
    );
  }
}

class ApiMenuModifierGroupDto {
  const ApiMenuModifierGroupDto({
    required this.id,
    required this.name,
    this.minSelect = 0,
    this.maxSelect = 1,
    this.isRequired = false,
    this.modifiers = const [],
  });

  final String id;
  final String name;
  final int minSelect;
  final int maxSelect;
  final bool isRequired;
  final List<ApiMenuModifierDto> modifiers;

  factory ApiMenuModifierGroupDto.fromJson(Map<String, dynamic> json) {
    final rawMods = json['modifiers'];
    return ApiMenuModifierGroupDto(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      minSelect: (json['minSelect'] as num?)?.toInt() ?? 0,
      maxSelect: (json['maxSelect'] as num?)?.toInt() ?? 1,
      isRequired: (json['isRequired'] as bool?) ?? false,
      modifiers: rawMods is List
          ? rawMods
              .whereType<Map<String, dynamic>>()
              .map(ApiMenuModifierDto.fromJson)
              .toList(growable: false)
          : const [],
    );
  }
}

class ApiMenuItemImageDto {
  const ApiMenuItemImageDto({
    required this.id,
    required this.url,
    this.isPrimary = false,
  });

  final String id;
  final String url;
  final bool isPrimary;

  factory ApiMenuItemImageDto.fromJson(Map<String, dynamic> json) {
    return ApiMenuItemImageDto(
      id: (json['id'] as String?) ?? '',
      url: (json['url'] as String?) ?? '',
      isPrimary: (json['isPrimary'] as bool?) ?? false,
    );
  }
}

class ApiMenuTaxDto {
  const ApiMenuTaxDto({
    this.kind = 'NONE',
    this.rate = 0,
    this.code,
    this.separatelyCharged = false,
    this.inclusive = false,
  });

  final String kind;
  final double rate;
  final String? code;
  final bool separatelyCharged;
  final bool inclusive;

  factory ApiMenuTaxDto.fromJson(Map<String, dynamic> json) {
    return ApiMenuTaxDto(
      kind: (json['kind'] as String?) ?? 'NONE',
      rate: (json['rate'] as num?)?.toDouble() ?? 0,
      code: json['code'] as String?,
      separatelyCharged: (json['separatelyCharged'] as bool?) ?? false,
      inclusive: (json['inclusive'] as bool?) ?? false,
    );
  }
}

class ApiMenuItemDto {
  const ApiMenuItemDto({
    required this.id,
    required this.categoryId,
    required this.name,
    this.shortDescription,
    this.longDescription,
    this.itemType = 'SERVED',
    this.dietaryType,
    required this.price,
    this.isActive = true,
    this.available = true,
    this.disabledReason,
    this.resumeAt,
    this.tax = const ApiMenuTaxDto(),
    this.images = const [],
    this.primaryImageUrl,
    this.variants = const [],
    this.modifierGroups = const [],
  });

  final String id;
  final String categoryId;
  final String name;
  final String? shortDescription;
  final String? longDescription;
  final String itemType;
  final String? dietaryType;
  final double price;
  final bool isActive;
  final bool available;
  final String? disabledReason;
  final String? resumeAt;
  final ApiMenuTaxDto tax;
  final List<ApiMenuItemImageDto> images;
  final String? primaryImageUrl;
  final List<ApiMenuVariantDto> variants;
  final List<ApiMenuModifierGroupDto> modifierGroups;

  String get resolvedImageUrl {
    if (primaryImageUrl != null && primaryImageUrl!.isNotEmpty) {
      return primaryImageUrl!;
    }
    for (final img in images) {
      if (img.isPrimary && img.url.isNotEmpty) return img.url;
    }
    if (images.isNotEmpty) return images.first.url;
    return '';
  }

  factory ApiMenuItemDto.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'];
    final rawVariants = json['variants'];
    final rawGroups = json['modifierGroups'];
    final rawTax = json['tax'];
    return ApiMenuItemDto(
      id: (json['id'] as String?) ?? '',
      categoryId: (json['categoryId'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      shortDescription:
          (json['shortDescription'] ?? json['description']) as String?,
      longDescription: json['longDescription'] as String?,
      itemType: (json['itemType'] as String?) ?? 'SERVED',
      dietaryType: json['dietaryType'] as String?,
      price: ((json['price'] ?? json['priceRupees']) as num?)?.toDouble() ?? 0,
      isActive: (json['isActive'] as bool?) ?? true,
      available:
          ((json['available'] ?? json['isAvailable']) as bool?) ?? true,
      disabledReason: json['disabledReason'] as String?,
      resumeAt: json['resumeAt'] as String?,
      tax: rawTax is Map<String, dynamic>
          ? ApiMenuTaxDto.fromJson(rawTax)
          : const ApiMenuTaxDto(),
      images: rawImages is List
          ? rawImages
              .whereType<Map<String, dynamic>>()
              .map(ApiMenuItemImageDto.fromJson)
              .toList(growable: false)
          : const [],
      primaryImageUrl: (json['primaryImageUrl'] ?? json['imageUrl']) as String?,
      variants: rawVariants is List
          ? rawVariants
              .whereType<Map<String, dynamic>>()
              .map(ApiMenuVariantDto.fromJson)
              .toList(growable: false)
          : const [],
      modifierGroups: rawGroups is List
          ? rawGroups
              .whereType<Map<String, dynamic>>()
              .map(ApiMenuModifierGroupDto.fromJson)
              .toList(growable: false)
          : const [],
    );
  }
}

class ApiMenuDto {
  const ApiMenuDto({
    this.categories = const [],
    this.items = const [],
  });

  final List<ApiMenuCategoryDto> categories;
  final List<ApiMenuItemDto> items;

  factory ApiMenuDto.fromJson(Map<String, dynamic> json) {
    final rawCats = json['categories'];
    final rawItems = json['items'];
    return ApiMenuDto(
      categories: rawCats is List
          ? rawCats
              .whereType<Map<String, dynamic>>()
              .map(ApiMenuCategoryDto.fromJson)
              .toList(growable: false)
          : const [],
      items: rawItems is List
          ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(ApiMenuItemDto.fromJson)
              .toList(growable: false)
          : const [],
    );
  }
}

class RestaurantMenuResponseDto {
  const RestaurantMenuResponseDto({
    required this.restaurantId,
    required this.username,
    required this.name,
    required this.menu,
  });

  final String restaurantId;
  final String username;
  final String name;
  final ApiMenuDto menu;

  factory RestaurantMenuResponseDto.fromJson(Map<String, dynamic> json) {
    final rawMenu = json['menu'];
    return RestaurantMenuResponseDto(
      restaurantId: (json['restaurantId'] as String?) ?? '',
      username: (json['username'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      menu: rawMenu is Map<String, dynamic>
          ? ApiMenuDto.fromJson(rawMenu)
          : const ApiMenuDto(),
    );
  }
}

// ---------------------------------------------------------------------------
// Orders & Quote DTOs
// ---------------------------------------------------------------------------

class OrderItemInputDto {
  const OrderItemInputDto({
    required this.menuItemId,
    this.variantId,
    this.modifierIds = const [],
    required this.quantity,
    this.lineNote,
  });

  final String menuItemId;
  final String? variantId;
  final List<String> modifierIds;
  final int quantity;
  final String? lineNote;

  Map<String, dynamic> toJson() => {
        'menuItemId': menuItemId,
        if (variantId != null && variantId!.isNotEmpty) 'variantId': variantId,
        if (modifierIds.isNotEmpty) 'modifierIds': modifierIds,
        'quantity': quantity,
        if (lineNote != null && lineNote!.isNotEmpty) 'lineNote': lineNote,
      };
}

class QuoteOrderRequest {
  const QuoteOrderRequest({
    required this.restaurantId,
    this.orderType = ApiOrderType.delivery,
    required this.items,
  });

  final String restaurantId;
  final ApiOrderType orderType;
  final List<OrderItemInputDto> items;

  Map<String, dynamic> toJson() => {
        'restaurantId': restaurantId,
        'orderType': orderType.apiValue,
        'items': items.map((e) => e.toJson()).toList(growable: false),
      };
}

class OrderQuoteLineDto {
  const OrderQuoteLineDto({
    required this.menuItemId,
    required this.name,
    this.variantName,
    required this.quantity,
    required this.unitPrice,
    this.modifiers = const [],
    this.taxRate = 0,
    this.taxInclusive = false,
    required this.lineTotal,
  });

  final String menuItemId;
  final String name;
  final String? variantName;
  final int quantity;
  final double unitPrice;
  final List<dynamic> modifiers;
  final double taxRate;
  final bool taxInclusive;
  final double lineTotal;

  factory OrderQuoteLineDto.fromJson(Map<String, dynamic> json) {
    return OrderQuoteLineDto(
      menuItemId: (json['menuItemId'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      variantName: json['variantName'] as String?,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
      modifiers: (json['modifiers'] as List?) ?? const [],
      taxRate: (json['taxRate'] as num?)?.toDouble() ?? 0,
      taxInclusive: (json['taxInclusive'] as bool?) ?? false,
      lineTotal: (json['lineTotal'] as num?)?.toDouble() ?? 0,
    );
  }
}

class OrderQuoteDto {
  const OrderQuoteDto({
    required this.restaurantId,
    required this.orderType,
    required this.subtotal,
    required this.taxTotal,
    required this.deliveryFee,
    required this.roundOff,
    required this.grandTotal,
    this.minDeliveryOrder = 0,
    this.lines = const [],
  });

  final String restaurantId;
  final ApiOrderType orderType;
  final double subtotal;
  final double taxTotal;
  final double deliveryFee;
  final double roundOff;
  final double grandTotal;
  final double minDeliveryOrder;
  final List<OrderQuoteLineDto> lines;

  factory OrderQuoteDto.fromJson(Map<String, dynamic> json) {
    final rawLines = json['lines'];
    return OrderQuoteDto(
      restaurantId: (json['restaurantId'] as String?) ?? '',
      orderType: ApiOrderType.fromApi(json['orderType'] as String?),
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      taxTotal: (json['taxTotal'] as num?)?.toDouble() ?? 0,
      deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ?? 0,
      roundOff: (json['roundOff'] as num?)?.toDouble() ?? 0,
      grandTotal: (json['grandTotal'] as num?)?.toDouble() ?? 0,
      minDeliveryOrder: (json['minDeliveryOrder'] as num?)?.toDouble() ?? 0,
      lines: rawLines is List
          ? rawLines
              .whereType<Map<String, dynamic>>()
              .map(OrderQuoteLineDto.fromJson)
              .toList(growable: false)
          : const [],
    );
  }
}

class CreateOrderRequest {
  const CreateOrderRequest({
    required this.restaurantId,
    this.orderType = ApiOrderType.delivery,
    required this.idempotencyKey,
    this.addressId,
    this.paymentMethod = ApiPaymentMethod.cod,
    this.note,
    required this.items,
  });

  final String restaurantId;
  final ApiOrderType orderType;
  final String idempotencyKey;
  final String? addressId;
  final ApiPaymentMethod paymentMethod;
  final String? note;
  final List<OrderItemInputDto> items;

  Map<String, dynamic> toJson() => {
        'restaurantId': restaurantId,
        'orderType': orderType.apiValue,
        'idempotencyKey': idempotencyKey,
        if (addressId != null && addressId!.isNotEmpty) 'addressId': addressId,
        'paymentMethod': paymentMethod.apiValue,
        if (note != null && note!.trim().isNotEmpty) 'note': note!.trim(),
        'items': items.map((e) => e.toJson()).toList(growable: false),
      };
}

class OrderRestaurantDto {
  const OrderRestaurantDto({
    required this.id,
    required this.name,
    required this.username,
    this.logoUrl,
  });

  final String id;
  final String name;
  final String username;
  final String? logoUrl;

  factory OrderRestaurantDto.fromJson(Map<String, dynamic> json) {
    return OrderRestaurantDto(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      username: (json['username'] as String?) ?? '',
      logoUrl: json['logoUrl'] as String?,
    );
  }
}

class OrderLineItemDto {
  const OrderLineItemDto({
    this.id,
    this.menuItemId,
    required this.name,
    this.variantName,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
    this.state,
    this.imageUrl,
    this.modifiers = const [],
    this.lineNote,
  });

  final String? id;
  final String? menuItemId;
  final String name;
  final String? variantName;
  final int quantity;
  final double unitPrice;
  final double lineTotal;
  final String? state;
  final String? imageUrl;
  final List<String> modifiers;
  final String? lineNote;

  factory OrderLineItemDto.fromJson(Map<String, dynamic> json) {
    final rawMods = json['modifiers'];
    final modNames = <String>[];
    if (rawMods is List) {
      for (final m in rawMods) {
        if (m is String) {
          modNames.add(m);
        } else if (m is Map<String, dynamic>) {
          final n = (m['name'] ?? m['modifierName']) as String?;
          if (n != null && n.isNotEmpty) modNames.add(n);
        }
      }
    }
    final menuItemObj = json['menuItem'];
    final fallbackName = menuItemObj is Map<String, dynamic>
        ? (menuItemObj['name'] as String?)
        : null;
    final unit =
        ((json['unitPrice'] ?? json['price']) as num?)?.toDouble() ?? 0;
    final qty = (json['quantity'] as num?)?.toInt() ?? 1;
    final total =
        ((json['lineTotal'] ?? json['total']) as num?)?.toDouble() ??
            (unit * qty);
    return OrderLineItemDto(
      id: json['id'] as String?,
      menuItemId: json['menuItemId'] as String?,
      name: (json['name'] ?? json['itemName'] ?? fallbackName) as String? ??
          'Menu Item',
      variantName: json['variantName'] as String?,
      quantity: qty,
      unitPrice: unit,
      lineTotal: total,
      state: json['state'] as String?,
      imageUrl: json['imageUrl'] as String?,
      modifiers: modNames,
      lineNote: json['lineNote'] as String?,
    );
  }
}

class OrderPaymentDto {
  const OrderPaymentDto({
    required this.id,
    required this.mode,
    required this.provider,
    required this.status,
    required this.amount,
    this.providerOrderId,
    this.paidAt,
  });

  final String id;
  final String mode;
  final ApiPaymentProvider provider;
  final ApiPaymentStatus status;
  final double amount;
  final String? providerOrderId;
  final DateTime? paidAt;

  factory OrderPaymentDto.fromJson(Map<String, dynamic> json) {
    final rawProviderOrderId = json['providerOrderId'] ??
        json['razorpayOrderId'] ??
        json['gatewayOrderId'] ??
        json['externalOrderId'];
    final providerOrderId =
        rawProviderOrderId is String && rawProviderOrderId.trim().isNotEmpty
            ? rawProviderOrderId.trim()
            : null;
    return OrderPaymentDto(
      id: (json['id'] as String?) ?? '',
      mode: (json['mode'] as String?) ?? 'CASH',
      provider: ApiPaymentProvider.fromApi(json['provider'] as String?),
      status: ApiPaymentStatus.fromApi(json['status'] as String?),
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      providerOrderId: providerOrderId,
      paidAt: json['paidAt'] != null
          ? DateTime.tryParse(json['paidAt'].toString())
          : null,
    );
  }
}

class OrderRiderDto {
  const OrderRiderDto({
    required this.id,
    required this.name,
    required this.phone,
    this.photoUrl,
    this.vehicleType,
    this.vehicleNumber,
    this.lastLatitude,
    this.lastLongitude,
    this.lastLocationAt,
  });

  final String id;
  final String name;
  final String phone;
  final String? photoUrl;
  final String? vehicleType;
  final String? vehicleNumber;
  final double? lastLatitude;
  final double? lastLongitude;
  final DateTime? lastLocationAt;

  factory OrderRiderDto.fromJson(Map<String, dynamic> json) {
    return OrderRiderDto(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      phone: (json['phone'] as String?) ?? '',
      photoUrl: json['photoUrl'] as String?,
      vehicleType: json['vehicleType'] as String?,
      vehicleNumber: json['vehicleNumber'] as String?,
      lastLatitude: (json['lastLatitude'] as num?)?.toDouble(),
      lastLongitude: (json['lastLongitude'] as num?)?.toDouble(),
      lastLocationAt: json['lastLocationAt'] != null
          ? DateTime.tryParse(json['lastLocationAt'].toString())
          : null,
    );
  }
}

class OrderDeliveryDto {
  const OrderDeliveryDto({
    required this.id,
    required this.status,
    this.deliveryOtp,
    this.estimatedMinutes,
    this.assignedAt,
    this.pickedUpAt,
    this.outForDeliveryAt,
    this.deliveredAt,
    this.rider,
  });

  final String id;
  final ApiDeliveryStatus status;
  final String? deliveryOtp;
  final int? estimatedMinutes;
  final DateTime? assignedAt;
  final DateTime? pickedUpAt;
  final DateTime? outForDeliveryAt;
  final DateTime? deliveredAt;
  final OrderRiderDto? rider;

  bool get hasVisibleOtp {
    final otp = deliveryOtp?.trim();
    if (otp == null || otp.isEmpty) return false;
    switch (status) {
      case ApiDeliveryStatus.assigned:
      case ApiDeliveryStatus.accepted:
      case ApiDeliveryStatus.pickedUp:
      case ApiDeliveryStatus.outForDelivery:
        return true;
      case ApiDeliveryStatus.unassigned:
      case ApiDeliveryStatus.delivered:
      case ApiDeliveryStatus.failed:
      case ApiDeliveryStatus.cancelled:
        return false;
    }
  }

  factory OrderDeliveryDto.fromJson(Map<String, dynamic> json) {
    final rawRider = json['rider'];
    return OrderDeliveryDto(
      id: (json['id'] as String?) ?? '',
      status: ApiDeliveryStatus.fromApi(json['status'] as String?),
      deliveryOtp: json['deliveryOtp'] as String?,
      estimatedMinutes: (json['estimatedMinutes'] as num?)?.toInt(),
      assignedAt: json['assignedAt'] != null
          ? DateTime.tryParse(json['assignedAt'].toString())
          : null,
      pickedUpAt: json['pickedUpAt'] != null
          ? DateTime.tryParse(json['pickedUpAt'].toString())
          : null,
      outForDeliveryAt: json['outForDeliveryAt'] != null
          ? DateTime.tryParse(json['outForDeliveryAt'].toString())
          : null,
      deliveredAt: json['deliveredAt'] != null
          ? DateTime.tryParse(json['deliveredAt'].toString())
          : null,
      rider: rawRider is Map<String, dynamic>
          ? OrderRiderDto.fromJson(rawRider)
          : null,
    );
  }
}

class CustomerOrderDto {
  const CustomerOrderDto({
    required this.id,
    required this.orderNumber,
    required this.orderType,
    required this.status,
    this.source = ApiOrderSource.customerApp,
    required this.subtotal,
    required this.taxTotal,
    required this.deliveryFee,
    required this.roundOff,
    required this.grandTotal,
    this.note,
    this.createdAt,
    this.restaurant,
    this.items = const [],
    this.payments = const [],
    this.delivery,
    this.address,
  });

  final String id;
  final int orderNumber;
  final ApiOrderType orderType;
  final ApiOrderStatus status;
  final ApiOrderSource source;
  final double subtotal;
  final double taxTotal;
  final double deliveryFee;
  final double roundOff;
  final double grandTotal;
  final String? note;
  final DateTime? createdAt;
  final OrderRestaurantDto? restaurant;
  final List<OrderLineItemDto> items;
  final List<OrderPaymentDto> payments;
  final OrderDeliveryDto? delivery;
  final CustomerAddressDto? address;

  factory CustomerOrderDto.fromJson(Map<String, dynamic> json) {
    final rawRestaurant = json['restaurant'];
    final rawItems = json['items'];
    final rawPayments = json['payments'];
    final rawDelivery = json['delivery'];
    final rawAddress = json['address'];
    return CustomerOrderDto(
      id: (json['id'] as String?) ?? '',
      orderNumber: (json['orderNumber'] as num?)?.toInt() ?? 0,
      orderType: ApiOrderType.fromApi(json['orderType'] as String?),
      status: ApiOrderStatus.fromApi(json['status'] as String?),
      source: ApiOrderSource.fromApi(json['source'] as String?),
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      taxTotal: (json['taxTotal'] as num?)?.toDouble() ?? 0,
      deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ?? 0,
      roundOff: (json['roundOff'] as num?)?.toDouble() ?? 0,
      grandTotal: (json['grandTotal'] as num?)?.toDouble() ?? 0,
      note: json['note'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      restaurant: rawRestaurant is Map<String, dynamic>
          ? OrderRestaurantDto.fromJson(rawRestaurant)
          : null,
      items: rawItems is List
          ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(OrderLineItemDto.fromJson)
              .toList(growable: false)
          : const [],
      payments: rawPayments is List
          ? rawPayments
              .whereType<Map<String, dynamic>>()
              .map(OrderPaymentDto.fromJson)
              .toList(growable: false)
          : const [],
      delivery: rawDelivery is Map<String, dynamic>
          ? OrderDeliveryDto.fromJson(rawDelivery)
          : null,
      address: rawAddress is Map<String, dynamic>
          ? CustomerAddressDto.fromJson(rawAddress)
          : null,
    );
  }
}

// ---------------------------------------------------------------------------
// Push Notification DTO
// ---------------------------------------------------------------------------

class PushTokenRequest {
  const PushTokenRequest({
    required this.deviceId,
    required this.expoPushToken,
    required this.platform,
    required this.appVersion,
    this.locale = 'en-IN',
  });

  final String deviceId;
  final String expoPushToken;
  final String platform; // 'ios' | 'android'
  final String appVersion;
  final String locale;

  Map<String, dynamic> toJson() => {
        'deviceId': deviceId,
        'expoPushToken': expoPushToken,
        'platform': platform,
        'appVersion': appVersion,
        'locale': locale,
      };
}
