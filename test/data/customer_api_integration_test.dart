import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:customer_app/core/config/app_config.dart';
import 'package:customer_app/core/network/customer_api_client.dart';
import 'package:customer_app/core/services/phone_auth_service.dart';
import 'package:customer_app/core/services/push_token_service.dart';
import 'package:customer_app/core/storage/secure_token_storage.dart';
import 'package:customer_app/core/storage/storage_service.dart';
import 'package:customer_app/data/models/cart_item.dart';
import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/data/models/order.dart';
import 'package:customer_app/data/models/registration_draft.dart';
import 'package:customer_app/data/remote/address_repository_impl.dart';
import 'package:customer_app/data/remote/auth_repository_impl.dart';
import 'package:customer_app/data/remote/catalog_repository_impl.dart';
import 'package:customer_app/data/remote/order_repository_impl.dart';
import 'package:customer_app/state/app_state_notifier.dart';

class _FakePushTokenProvider implements PushTokenProvider {
  @override
  Future<String?> getPushToken() async => 'ExponentPushToken[customer-test]';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const baseUrl = 'https://restro.example.vercel.app';
  const liveConfig = AppConfig(
    apiBaseUrl: baseUrl,
    restaurantUsername: 'spicekitchen',
    useLiveApiOverride: true,
  );

  test('End-to-end live repository + AppStateNotifier flow', () async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.instance.init();

    final tokenStorage = InMemoryTokenStorage(initialDeviceId: 'dev_cust_1');
    final calledEndpoints = <String>[];

    final mockHttp = MockClient((req) async {
      calledEndpoints.add('${req.method} ${req.url.path}');
      switch ('${req.method} ${req.url.path}') {
        case 'POST /api/customer/auth/verify-otp':
          return http.Response(
            jsonEncode({
              'accessToken': 'jwt_live_cust',
              'expiresIn': 2592000,
              'customer': {
                'id': 'clx_cust_1',
                'phone': '+919876543210',
                'name': 'Rahul Sharma',
                'email': 'rahul@example.com',
              },
            }),
            200,
          );
        case 'GET /api/customer/restaurants/spicekitchen':
          return http.Response(
            jsonEncode({
              'id': 'clx_rest_1',
              'name': 'Spice Kitchen',
              'slug': 'spice-kitchen',
              'username': 'spicekitchen',
              'serviceDelivery': true,
              'serviceTakeaway': true,
              'deliveryFeeFlat': 30,
              'minDeliveryOrder': 199,
            }),
            200,
          );
        case 'GET /api/customer/restaurants/spicekitchen/menu':
          return http.Response(
            jsonEncode({
              'restaurantId': 'clx_rest_1',
              'username': 'spicekitchen',
              'name': 'Spice Kitchen',
              'menu': {
                'categories': [
                  {'id': 'cat_1', 'name': 'Momos', 'sortOrder': 1, 'isActive': true},
                ],
                'items': [
                  {
                    'id': 'item_1',
                    'categoryId': 'cat_1',
                    'name': 'Paneer Momos',
                    'shortDescription': 'Steamed',
                    'price': 200,
                    'isActive': true,
                    'available': true,
                    'variants': [
                      {'id': 'var_full', 'name': 'Full', 'price': 200},
                    ],
                  },
                ],
              },
            }),
            200,
          );
        case 'POST /api/customer/addresses':
          return http.Response(
            jsonEncode({
              'id': 'clx_addr_1',
              'label': 'Home',
              'addressLine1': '123 MG Road',
              'city': 'Kota',
              'isDefault': true,
            }),
            201,
          );
        case 'GET /api/customer/addresses':
          return http.Response(
            jsonEncode({
              'addresses': [
                {
                  'id': 'clx_addr_1',
                  'label': 'Home',
                  'addressLine1': '123 MG Road',
                  'city': 'Kota',
                  'isDefault': true,
                },
              ],
            }),
            200,
          );
        case 'POST /api/customer/orders/quote':
          return http.Response(
            jsonEncode({
              'restaurantId': 'clx_rest_1',
              'orderType': 'DELIVERY',
              'subtotal': 400,
              'taxTotal': 20,
              'deliveryFee': 30,
              'roundOff': 0,
              'grandTotal': 450,
              'minDeliveryOrder': 199,
              'lines': [],
            }),
            200,
          );
        case 'POST /api/customer/orders':
          return http.Response(
            jsonEncode({
              'id': 'clx_order_104',
              'orderNumber': 104,
              'orderType': 'DELIVERY',
              'status': 'OPEN',
              'subtotal': 400,
              'taxTotal': 20,
              'deliveryFee': 30,
              'roundOff': 0,
              'grandTotal': 450,
              'createdAt': '2026-12-25T11:15:00.000Z',
              'items': [],
              'payments': [
                {
                  'id': 'clx_pay_1',
                  'mode': 'CASH',
                  'provider': 'MANUAL',
                  'status': 'PENDING',
                  'amount': 450,
                },
              ],
              'delivery': {
                'id': 'clx_del_1',
                'status': 'UNASSIGNED',
              },
            }),
            201,
          );
        case 'GET /api/customer/orders':
          return http.Response(jsonEncode({'orders': []}), 200);
        case 'GET /api/customer/orders/clx_order_104':
          return http.Response(
            jsonEncode({
              'id': 'clx_order_104',
              'orderNumber': 104,
              'orderType': 'DELIVERY',
              'status': 'OPEN',
              'subtotal': 400,
              'taxTotal': 20,
              'deliveryFee': 30,
              'roundOff': 0,
              'grandTotal': 450,
              'delivery': {
                'id': 'clx_del_1',
                'status': 'OUT_FOR_DELIVERY',
                'rider': {
                  'id': 'clx_rider_1',
                  'name': 'Amit Kumar',
                  'phone': '+919811122233',
                  'vehicleType': 'BIKE',
                  'vehicleNumber': 'RJ20AB1234',
                  'lastLatitude': 25.19,
                  'lastLongitude': 75.84,
                },
              },
            }),
            200,
          );
        case 'GET /api/customer/profile':
          return http.Response(
            jsonEncode({
              'id': 'clx_cust_1',
              'phone': '+919876543210',
              'name': 'Rahul Sharma',
              'email': 'rahul@example.com',
              'isActive': true,
            }),
            200,
          );
        case 'POST /api/customer/push-tokens':
          return http.Response(jsonEncode({'ok': true}), 200);
        case 'POST /api/customer/auth/logout':
          return http.Response(jsonEncode({'ok': true}), 200);
        default:
          return http.Response('Not found', 404);
      }
    });

    final apiClient = CustomerApiClient(
      baseUrl: baseUrl,
      tokenStorage: tokenStorage,
      httpClient: mockHttp,
    );
    final authRepo = AuthRepositoryImpl(
      apiClient: apiClient,
      tokenStorage: tokenStorage,
      storageService: StorageService.instance,
      phoneAuthService: DevPhoneAuthService(),
      pushRegistrationService: PushRegistrationService(
        tokenStorage: tokenStorage,
        pushTokenProvider: _FakePushTokenProvider(),
        config: liveConfig,
      ),
    );
    final catalogRepo = CatalogRepositoryImpl(
      apiClient: apiClient,
      config: liveConfig,
    );
    final addressRepo = AddressRepositoryImpl(
      apiClient: apiClient,
      tokenStorage: tokenStorage,
    );
    final orderRepo = OrderRepositoryImpl(
      apiClient: apiClient,
      tokenStorage: tokenStorage,
      config: liveConfig,
    );

    final notifier = AppStateNotifier(
      StorageService.instance,
      hydrateOnInit: false,
      authRepository: authRepo,
      addressRepository: addressRepo,
      orderRepository: orderRepo,
      config: liveConfig,
    );

    notifier.setRegistrationDraft(const RegistrationDraft(phone: '9876543210'));
    await authRepo.sendOtp('+919876543210');
    final session = await notifier.verifyOtpAndLogin('123456');
    expect(await tokenStorage.readAccessToken(), 'jwt_live_cust');
    notifier.setSession(session);

    final catalog = await catalogRepo.getCatalog();
    notifier.setRestaurant(catalog.restaurant);
    expect(catalog.menuItems.length, 1);

    final addr = await addressRepo.createAddress(
      const CreateAddressRequest(
        label: 'Home',
        addressLine1: '123 MG Road',
        city: 'Kota',
        isDefault: true,
      ),
    );
    notifier.setAddresses([addr]);
    notifier.setSelectedAddressId(addr.id);

    notifier.addCartItems([
      CartItem(
        food: catalog.menuItems.first,
        quantity: 2,
        size: 'Full',
        spice: 'Medium',
        extras: const [],
        variantId: catalog.menuItems.first.variants.first.id,
      ),
    ]);

    final quote = await notifier.quoteCart();
    expect(quote?.grandTotal, 450);

    final created = await notifier.placeCustomerOrder(
      paymentMethod: ApiPaymentMethod.cod,
      addressId: addr.id,
    );
    expect(created, isNotNull);
    expect(created!.orderNumber, 104);
    expect(notifier.state.cart, isEmpty);

    final detail = await notifier.fetchOrderDetail(created.id);
    expect(detail?.status, OrderStatus.outForDelivery);
    expect(detail?.delivery?.rider?.name, 'Amit Kumar');

    await notifier.logout();
    expect(await tokenStorage.readAccessToken(), isNull);
    expect(notifier.state.session, isNull);
    expect(calledEndpoints, contains('POST /api/customer/auth/logout'));
  });
}
