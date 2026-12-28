import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/data/models/delivery_address.dart';
import 'package:customer_app/data/repositories/address_repository.dart';

class AddressRepositoryMock implements AddressRepository {
  final List<DeliveryAddress> _addresses = [
    const DeliveryAddress(
      id: 'home',
      label: 'Home',
      address: 'Vaishali Nagar, Near Amrapali Circle, Jaipur - 302021',
      name: 'Rahul Sharma',
      phone: '9876543210',
      pincode: '302021',
      addressLine1: 'Vaishali Nagar',
      landmark: 'Near Amrapali Circle',
      city: 'Jaipur',
      isDefault: true,
    ),
    const DeliveryAddress(
      id: 'office',
      label: 'Office',
      address: 'EPIP, Sitapura Industrial Area, Jaipur - 302022',
      name: 'Rahul Sharma',
      phone: '9876543210',
      pincode: '302022',
      addressLine1: 'EPIP, Sitapura Industrial Area',
      city: 'Jaipur',
    ),
    const DeliveryAddress(
      id: 'pg',
      label: 'Other',
      address: "Girl's PG, Lane 3, Vaishali Nagar, Jaipur - 302021",
      name: 'Rahul Sharma',
      phone: '9876543210',
      pincode: '302021',
      addressLine1: "Girl's PG, Lane 3, Vaishali Nagar",
      city: 'Jaipur',
    ),
  ];

  @override
  Future<List<DeliveryAddress>> getAddresses() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return List.unmodifiable(_addresses);
  }

  @override
  Future<DeliveryAddress> saveAddress(DeliveryAddress address) async {
    await Future.delayed(const Duration(milliseconds: 250));
    _addresses.add(address);
    return address;
  }

  @override
  Future<DeliveryAddress> createAddress(CreateAddressRequest request) async {
    final created = DeliveryAddress(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      label: request.label,
      address: [
        request.addressLine1,
        if (request.addressLine2 != null) request.addressLine2!,
        request.city,
        if (request.postalCode != null) request.postalCode!,
      ].join(', '),
      name: request.recipientName ?? '',
      phone: request.recipientPhone ?? '',
      pincode: request.postalCode ?? '',
      addressLine1: request.addressLine1,
      addressLine2: request.addressLine2,
      landmark: request.landmark,
      city: request.city,
      state: request.state,
      latitude: request.latitude,
      longitude: request.longitude,
      isDefault: request.isDefault ?? false,
    );
    return saveAddress(created);
  }

  @override
  Future<DeliveryAddress> updateAddress(
    String id,
    UpdateAddressRequest request,
  ) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final idx = _addresses.indexWhere((a) => a.id == id);
    if (idx == -1) {
      throw Exception('Address not found');
    }
    final existing = _addresses[idx];
    final updated = DeliveryAddress(
      id: existing.id,
      label: request.label ?? existing.label,
      address: existing.address,
      name: request.recipientName ?? existing.name,
      phone: request.recipientPhone ?? existing.phone,
      pincode: request.postalCode ?? existing.pincode,
      addressLine1: request.addressLine1 ?? existing.addressLine1,
      addressLine2: request.addressLine2 ?? existing.addressLine2,
      landmark: request.landmark ?? existing.landmark,
      city: request.city ?? existing.city,
      state: request.state ?? existing.state,
      latitude: request.latitude ?? existing.latitude,
      longitude: request.longitude ?? existing.longitude,
      isDefault: request.isDefault ?? existing.isDefault,
    );
    _addresses[idx] = updated;
    return updated;
  }

  @override
  Future<void> deleteAddress(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _addresses.removeWhere((a) => a.id == id);
  }
}
