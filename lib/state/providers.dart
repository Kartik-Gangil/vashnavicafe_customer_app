import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/core/config/app_config.dart';
import 'package:customer_app/core/money/money.dart';
import 'package:customer_app/core/network/customer_api_client.dart';
import 'package:customer_app/core/services/phone_auth_service.dart';
import 'package:customer_app/core/services/push_token_service.dart';
import 'package:customer_app/core/storage/secure_token_storage.dart';
import 'package:customer_app/core/storage/storage_service.dart';
import 'package:customer_app/data/mock/address_repository_mock.dart';
import 'package:customer_app/data/mock/auth_repository_mock.dart';
import 'package:customer_app/data/mock/catalog_repository_mock.dart';
import 'package:customer_app/data/mock/order_repository_mock.dart';
import 'package:customer_app/data/models/coupon.dart';
import 'package:customer_app/data/remote/address_repository_impl.dart';
import 'package:customer_app/data/remote/auth_repository_impl.dart';
import 'package:customer_app/data/remote/catalog_repository_impl.dart';
import 'package:customer_app/data/remote/order_repository_impl.dart';
import 'package:customer_app/data/repositories/address_repository.dart';
import 'package:customer_app/data/repositories/auth_repository.dart';
import 'package:customer_app/data/repositories/catalog_repository.dart';
import 'package:customer_app/data/repositories/order_repository.dart';

export 'package:customer_app/core/config/app_config.dart' show appConfigProvider;
export 'package:customer_app/state/app_state_notifier.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.isLiveApiEnabled) {
    return AuthRepositoryImpl(
      apiClient: ref.watch(customerApiClientProvider),
      tokenStorage: ref.watch(tokenStorageProvider),
      storageService: StorageService.instance,
      phoneAuthService: ref.watch(phoneAuthServiceProvider),
      pushRegistrationService: ref.watch(pushRegistrationServiceProvider),
    );
  }
  return AuthRepositoryMock(StorageService.instance);
});

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.isLiveApiEnabled) {
    return CatalogRepositoryImpl(
      apiClient: ref.watch(customerApiClientProvider),
      config: config,
    );
  }
  return CatalogRepositoryMock();
});

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.isLiveApiEnabled) {
    return OrderRepositoryImpl(
      apiClient: ref.watch(customerApiClientProvider),
      tokenStorage: ref.watch(tokenStorageProvider),
      config: config,
    );
  }
  return OrderRepositoryMock();
});

final addressRepositoryProvider = Provider<AddressRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.isLiveApiEnabled) {
    return AddressRepositoryImpl(
      apiClient: ref.watch(customerApiClientProvider),
      tokenStorage: ref.watch(tokenStorageProvider),
    );
  }
  return AddressRepositoryMock();
});

class CouponState {
  const CouponState({this.coupon, this.discount = Money.zero});
  final Coupon? coupon;
  final Money discount;
}

class CouponNotifier extends StateNotifier<CouponState> {
  CouponNotifier() : super(const CouponState());
  void select(Coupon coupon, Money discount) =>
      state = CouponState(coupon: coupon, discount: discount);
  void clear() => state = const CouponState();
}

final couponProvider = StateNotifierProvider<CouponNotifier, CouponState>(
  (ref) => CouponNotifier(),
);
