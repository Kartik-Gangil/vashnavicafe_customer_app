import 'package:customer_app/core/network/customer_api_client.dart';
import 'package:customer_app/core/network/customer_api_exception.dart';
import 'package:customer_app/core/storage/secure_token_storage.dart';
import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/data/models/delivery_address.dart';
import 'package:customer_app/data/repositories/address_repository.dart';

class AddressRepositoryImpl implements AddressRepository {
  AddressRepositoryImpl({
    required this.apiClient,
    required this.tokenStorage,
  });

  final CustomerApiClient apiClient;
  final TokenStorage tokenStorage;

  @override
  Future<List<DeliveryAddress>> getAddresses() async {
    try {
      final list = await apiClient.listAddresses();
      return list.map(DeliveryAddress.fromApi).toList(growable: false);
    } on CustomerApiException catch (e) {
      if (e.isUnauthorized) {
        await tokenStorage.deleteAccessToken();
      }
      rethrow;
    }
  }

  @override
  Future<DeliveryAddress> saveAddress(DeliveryAddress address) =>
      createAddress(address.toCreateRequest());

  @override
  Future<DeliveryAddress> createAddress(CreateAddressRequest request) async {
    try {
      final dto = await apiClient.createAddress(request);
      return DeliveryAddress.fromApi(dto);
    } on CustomerApiException catch (e) {
      if (e.isUnauthorized) {
        await tokenStorage.deleteAccessToken();
      }
      rethrow;
    }
  }

  @override
  Future<DeliveryAddress> updateAddress(
    String id,
    UpdateAddressRequest request,
  ) async {
    try {
      final dto = await apiClient.updateAddress(id, request);
      return DeliveryAddress.fromApi(dto);
    } on CustomerApiException catch (e) {
      if (e.isUnauthorized) {
        await tokenStorage.deleteAccessToken();
      }
      rethrow;
    }
  }

  @override
  Future<void> deleteAddress(String id) async {
    try {
      await apiClient.deleteAddress(id);
    } on CustomerApiException catch (e) {
      if (e.isUnauthorized) {
        await tokenStorage.deleteAccessToken();
      }
      rethrow;
    }
  }
}
