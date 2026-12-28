import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/data/models/delivery_address.dart';

abstract class AddressRepository {
  Future<List<DeliveryAddress>> getAddresses();
  Future<DeliveryAddress> saveAddress(DeliveryAddress address);
  Future<DeliveryAddress> createAddress(CreateAddressRequest request);
  Future<DeliveryAddress> updateAddress(
    String id,
    UpdateAddressRequest request,
  );
  Future<void> deleteAddress(String id);
}
