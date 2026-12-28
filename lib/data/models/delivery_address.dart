import 'package:customer_app/data/models/customer_api_models.dart';

class DeliveryAddress {
  const DeliveryAddress({
    required this.id,
    required this.label,
    required this.address,
    required this.name,
    required this.phone,
    required this.pincode,
    this.addressLine1,
    this.addressLine2,
    this.landmark,
    this.city,
    this.state,
    this.latitude,
    this.longitude,
    this.isDefault = false,
  });

  final String id;
  final String label; // "Home" | "Work" | "Office" | "Other"
  final String address;
  final String name;
  final String phone;
  final String pincode;
  final String? addressLine1;
  final String? addressLine2;
  final String? landmark;
  final String? city;
  final String? state;
  final double? latitude;
  final double? longitude;
  final bool isDefault;

  factory DeliveryAddress.fromApi(CustomerAddressDto dto) {
    final parts = <String>[
      dto.addressLine1,
      if (dto.addressLine2 != null && dto.addressLine2!.trim().isNotEmpty)
        dto.addressLine2!.trim(),
      if (dto.landmark != null && dto.landmark!.trim().isNotEmpty)
        dto.landmark!.trim(),
      dto.city,
      if (dto.state != null && dto.state!.trim().isNotEmpty) dto.state!.trim(),
      if (dto.postalCode != null && dto.postalCode!.trim().isNotEmpty)
        dto.postalCode!.trim(),
    ].where((e) => e.isNotEmpty).toList();

    return DeliveryAddress(
      id: dto.id,
      label: dto.label,
      address: parts.join(', '),
      name: dto.recipientName ?? '',
      phone: dto.recipientPhone ?? '',
      pincode: dto.postalCode ?? '',
      addressLine1: dto.addressLine1,
      addressLine2: dto.addressLine2,
      landmark: dto.landmark,
      city: dto.city,
      state: dto.state,
      latitude: dto.latitude,
      longitude: dto.longitude,
      isDefault: dto.isDefault,
    );
  }

  CreateAddressRequest toCreateRequest() {
    final line1 = (addressLine1 != null && addressLine1!.trim().length >= 3)
        ? addressLine1!.trim()
        : address.trim();
    return CreateAddressRequest(
      label: label,
      recipientName: name.trim().isEmpty ? null : name.trim(),
      recipientPhone: phone.trim().isEmpty ? null : phone.trim(),
      addressLine1: line1,
      addressLine2: addressLine2,
      landmark: landmark,
      city: (city != null && city!.trim().isNotEmpty) ? city!.trim() : 'Jaipur',
      state: state,
      postalCode: pincode.trim().isEmpty ? null : pincode.trim(),
      latitude: latitude,
      longitude: longitude,
      isDefault: isDefault,
    );
  }

  factory DeliveryAddress.fromJson(Map<String, dynamic> json) => DeliveryAddress(
        id: json['id'] as String,
        label: json['label'] as String,
        address: json['address'] as String,
        name: json['name'] as String,
        phone: json['phone'] as String,
        pincode: json['pincode'] as String,
        addressLine1: json['addressLine1'] as String?,
        addressLine2: json['addressLine2'] as String?,
        landmark: json['landmark'] as String?,
        city: json['city'] as String?,
        state: json['state'] as String?,
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        isDefault: (json['isDefault'] as bool?) ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'address': address,
        'name': name,
        'phone': phone,
        'pincode': pincode,
        if (addressLine1 != null) 'addressLine1': addressLine1,
        if (addressLine2 != null) 'addressLine2': addressLine2,
        if (landmark != null) 'landmark': landmark,
        if (city != null) 'city': city,
        if (state != null) 'state': state,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        'isDefault': isDefault,
      };
}
