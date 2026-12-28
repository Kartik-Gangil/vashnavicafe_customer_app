import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:customer_app/core/network/customer_api_client.dart';
import 'package:customer_app/core/network/customer_api_exception.dart';
import 'package:customer_app/core/storage/secure_token_storage.dart';
import 'package:customer_app/data/models/customer_api_models.dart';

void main() {
  const baseUrl = 'https://restro.example.vercel.app';

  group('CustomerApiClient - All 15 Client Endpoints', () {
    test('Auth: verifyOtp (no auth header) & logout (with Bearer header)', () async {
      final tokenStorage = InMemoryTokenStorage();
      final client = CustomerApiClient(
        baseUrl: '$baseUrl/',
        tokenStorage: tokenStorage,
        httpClient: MockClient((req) async {
          if (req.method == 'POST' &&
              req.url.path == '/api/customer/auth/verify-otp') {
            expect(req.headers.containsKey('Authorization'), isFalse);
            final body = jsonDecode(req.body) as Map<String, dynamic>;
            expect(body['idToken'], 'firebase_id_token_123456');
            return http.Response(
              jsonEncode({
                'accessToken': 'jwt_customer_token',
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
          }
          if (req.method == 'POST' &&
              req.url.path == '/api/customer/auth/logout') {
            expect(
              req.headers['Authorization'],
              'Bearer jwt_customer_token',
            );
            return http.Response(jsonEncode({'ok': true}), 200);
          }
          return http.Response('Not found', 404);
        }),
      );

      final verifyRes =
          await client.verifyOtp(idToken: 'firebase_id_token_123456');
      expect(verifyRes.accessToken, 'jwt_customer_token');
      expect(verifyRes.expiresIn, 2592000);
      expect(verifyRes.customer.id, 'clx_cust_1');
      expect(verifyRes.customer.phone, '+919876543210');

      await tokenStorage.writeAccessToken(verifyRes.accessToken);
      final ok = await client.logout();
      expect(ok, isTrue);
    });

    test('Profile: GET & PATCH /api/customer/profile', () async {
      final tokenStorage = InMemoryTokenStorage(initialToken: 'tok_1');
      final client = CustomerApiClient(
        baseUrl: baseUrl,
        tokenStorage: tokenStorage,
        httpClient: MockClient((req) async {
          expect(req.headers['Authorization'], 'Bearer tok_1');
          if (req.method == 'GET' && req.url.path == '/api/customer/profile') {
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
          }
          if (req.method == 'PATCH' &&
              req.url.path == '/api/customer/profile') {
            final body = jsonDecode(req.body) as Map<String, dynamic>;
            expect(body['name'], 'Rahul S.');
            expect(body.containsKey('email'), isTrue);
            expect(body['email'], isNull);
            return http.Response(
              jsonEncode({
                'id': 'clx_cust_1',
                'phone': '+919876543210',
                'name': 'Rahul S.',
                'email': null,
              }),
              200,
            );
          }
          return http.Response('Not found', 404);
        }),
      );

      final profile = await client.getProfile();
      expect(profile.isActive, isTrue);
      expect(profile.name, 'Rahul Sharma');

      final updated = await client.updateProfile(
        const UpdateProfileRequest(name: 'Rahul S.', includeNullEmail: true),
      );
      expect(updated.name, 'Rahul S.');
      expect(updated.email, isNull);
    });

    test('Addresses: GET, POST, PATCH, DELETE /api/customer/addresses', () async {
      final tokenStorage = InMemoryTokenStorage(initialToken: 'tok_addr');
      final client = CustomerApiClient(
        baseUrl: baseUrl,
        tokenStorage: tokenStorage,
        httpClient: MockClient((req) async {
          expect(req.headers['Authorization'], 'Bearer tok_addr');
          if (req.method == 'GET' &&
              req.url.path == '/api/customer/addresses') {
            return http.Response(
              jsonEncode({
                'addresses': [
                  {
                    'id': 'clx_addr_1',
                    'label': 'Home',
                    'recipientName': 'Rahul Sharma',
                    'recipientPhone': '+919876543210',
                    'addressLine1': '123 MG Road',
                    'addressLine2': 'Flat 4B',
                    'landmark': 'Near City Mall',
                    'city': 'Kota',
                    'state': 'Rajasthan',
                    'postalCode': '324005',
                    'latitude': 25.18,
                    'longitude': 75.83,
                    'isDefault': true,
                  },
                ],
              }),
              200,
            );
          }
          if (req.method == 'POST' &&
              req.url.path == '/api/customer/addresses') {
            final body = jsonDecode(req.body) as Map<String, dynamic>;
            expect(body['label'], 'Work');
            expect(body['addressLine1'], '456 Station Road');
            expect(body['city'], 'Kota');
            return http.Response(
              jsonEncode({
                'id': 'clx_addr_2',
                'label': 'Work',
                'addressLine1': '456 Station Road',
                'city': 'Kota',
                'isDefault': false,
              }),
              201,
            );
          }
          if (req.method == 'PATCH' &&
              req.url.path == '/api/customer/addresses/clx_addr_2') {
            final body = jsonDecode(req.body) as Map<String, dynamic>;
            expect(body['isDefault'], isTrue);
            return http.Response(
              jsonEncode({
                'id': 'clx_addr_2',
                'label': 'Work',
                'addressLine1': '456 Station Road',
                'city': 'Kota',
                'isDefault': true,
              }),
              200,
            );
          }
          if (req.method == 'DELETE' &&
              req.url.path == '/api/customer/addresses/clx_addr_2') {
            return http.Response('', 204);
          }
          return http.Response('Not found', 404);
        }),
      );

      final list = await client.listAddresses();
      expect(list.length, 1);
      expect(list.first.isDefault, isTrue);

      final created = await client.createAddress(
        const CreateAddressRequest(
          label: 'Work',
          addressLine1: '456 Station Road',
          city: 'Kota',
          isDefault: false,
        ),
      );
      expect(created.id, 'clx_addr_2');

      final patched = await client.updateAddress(
        'clx_addr_2',
        const UpdateAddressRequest(isDefault: true),
      );
      expect(patched.isDefault, isTrue);

      await client.deleteAddress('clx_addr_2');
    });

    test('Restaurants: GET restaurant profile & menu (public, no auth)', () async {
      final tokenStorage = InMemoryTokenStorage();
      final client = CustomerApiClient(
        baseUrl: baseUrl,
        tokenStorage: tokenStorage,
        httpClient: MockClient((req) async {
          expect(req.headers.containsKey('Authorization'), isFalse);
          if (req.url.path == '/api/customer/restaurants/spicekitchen') {
            return http.Response(
              jsonEncode({
                'id': 'clx_rest_1',
                'name': 'Spice Kitchen',
                'slug': 'spice-kitchen',
                'username': 'spicekitchen',
                'tagline': 'Fresh Indian Cuisine',
                'brandColor': '#FF5722',
                'cuisines': ['North Indian', 'Chinese'],
                'businessHours': {},
                'serviceDineIn': true,
                'serviceTakeaway': true,
                'serviceDelivery': true,
                'deliveryFeeFlat': 30,
                'minDeliveryOrder': 199,
                'deliveryRadiusKm': 5,
                'pricesTaxInclusive': false,
              }),
              200,
            );
          }
          if (req.url.path == '/api/customer/restaurants/spicekitchen/menu') {
            return http.Response(
              jsonEncode({
                'restaurantId': 'clx_rest_1',
                'username': 'spicekitchen',
                'name': 'Spice Kitchen',
                'menu': {
                  'categories': [
                    {
                      'id': 'cat_1',
                      'name': 'Momos',
                      'sortOrder': 1,
                      'isActive': true,
                    },
                  ],
                  'items': [
                    {
                      'id': 'item_1',
                      'categoryId': 'cat_1',
                      'name': 'Paneer Momos',
                      'shortDescription': 'Steamed dumplings',
                      'price': 80,
                      'isActive': true,
                      'available': true,
                      'tax': {'kind': 'GOODS', 'rate': 5, 'inclusive': false},
                      'images': [
                        {'id': 'img_1', 'url': 'https://img.test/m.jpg', 'isPrimary': true}
                      ],
                      'variants': [
                        {'id': 'var_half', 'name': 'Half', 'price': 60},
                        {'id': 'var_full', 'name': 'Full', 'price': 80},
                      ],
                      'modifierGroups': [
                        {
                          'id': 'mg_1',
                          'name': 'Chutney',
                          'minSelect': 0,
                          'maxSelect': 2,
                          'isRequired': false,
                          'modifiers': [
                            {'id': 'mod_1', 'name': 'Extra Spicy', 'priceDelta': 10},
                          ],
                        },
                      ],
                    },
                  ],
                },
              }),
              200,
            );
          }
          return http.Response('Not found', 404);
        }),
      );

      final rest = await client.getRestaurant('spicekitchen');
      expect(rest.id, 'clx_rest_1');
      expect(rest.deliveryFeeFlat, 30);
      expect(rest.minDeliveryOrder, 199);

      final menuRes = await client.getRestaurantMenu('spicekitchen');
      expect(menuRes.menu.categories.length, 1);
      expect(menuRes.menu.items.first.variants.length, 2);
      expect(menuRes.menu.items.first.modifierGroups.first.modifiers.first.id, 'mod_1');
    });

    test('Orders & Push Tokens: quote, create, list, detail, registerPushToken', () async {
      final tokenStorage = InMemoryTokenStorage(initialToken: 'tok_ord');
      final client = CustomerApiClient(
        baseUrl: baseUrl,
        tokenStorage: tokenStorage,
        httpClient: MockClient((req) async {
          expect(req.headers['Authorization'], 'Bearer tok_ord');
          if (req.method == 'POST' &&
              req.url.path == '/api/customer/orders/quote') {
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
                'lines': [
                  {
                    'menuItemId': 'item_1',
                    'name': 'Paneer Butter Masala',
                    'variantName': 'Full',
                    'quantity': 2,
                    'unitPrice': 200,
                    'modifiers': [],
                    'taxRate': 5,
                    'taxInclusive': false,
                    'lineTotal': 420,
                  },
                ],
              }),
              200,
            );
          }
          if (req.method == 'POST' && req.url.path == '/api/customer/orders') {
            final body = jsonDecode(req.body) as Map<String, dynamic>;
            expect(body['idempotencyKey'], 'uuid-1234-5678');
            expect(body['paymentMethod'], 'COD');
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
                'restaurant': {
                  'id': 'clx_rest_1',
                  'name': 'Spice Kitchen',
                  'username': 'spicekitchen',
                },
                'items': [],
                'payments': [
                  {
                    'id': 'clx_pay_1',
                    'mode': 'CASH',
                    'provider': 'MANUAL',
                    'status': 'PENDING',
                    'amount': 450,
                    'paidAt': null,
                  },
                ],
                'delivery': {
                  'id': 'clx_del_1',
                  'status': 'UNASSIGNED',
                },
              }),
              201,
            );
          }
          if (req.method == 'GET' && req.url.path == '/api/customer/orders') {
            return http.Response(
              jsonEncode({
                'orders': [
                  {
                    'id': 'clx_order_104',
                    'orderNumber': 104,
                    'orderType': 'DELIVERY',
                    'status': 'OPEN',
                    'subtotal': 400,
                    'taxTotal': 20,
                    'deliveryFee': 30,
                    'roundOff': 0,
                    'grandTotal': 450,
                  },
                ],
              }),
              200,
            );
          }
          if (req.method == 'GET' &&
              req.url.path == '/api/customer/orders/clx_order_104') {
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
                  'estimatedMinutes': 12,
                  'rider': {
                    'id': 'clx_rider_1',
                    'name': 'Amit Kumar',
                    'phone': '+919811122233',
                    'vehicleType': 'BIKE',
                    'vehicleNumber': 'RJ20AB1234',
                    'lastLatitude': 25.19,
                    'lastLongitude': 75.84,
                    'lastLocationAt': '2026-12-25T11:25:00.000Z',
                  },
                },
              }),
              200,
            );
          }
          if (req.method == 'POST' &&
              req.url.path == '/api/customer/push-tokens') {
            final body = jsonDecode(req.body) as Map<String, dynamic>;
            expect(body['platform'], 'android');
            return http.Response(jsonEncode({'ok': true}), 200);
          }
          return http.Response('Not found', 404);
        }),
      );

      final quote = await client.quoteOrder(
        const QuoteOrderRequest(
          restaurantId: 'clx_rest_1',
          items: [OrderItemInputDto(menuItemId: 'item_1', quantity: 2)],
        ),
      );
      expect(quote.grandTotal, 450);

      final order = await client.createOrder(
        const CreateOrderRequest(
          restaurantId: 'clx_rest_1',
          idempotencyKey: 'uuid-1234-5678',
          addressId: 'clx_addr_1',
          items: [OrderItemInputDto(menuItemId: 'item_1', quantity: 2)],
        ),
      );
      expect(order.orderNumber, 104);
      expect(order.delivery?.status, ApiDeliveryStatus.unassigned);

      final list = await client.listOrders();
      expect(list.length, 1);

      final detail = await client.getOrderDetail('clx_order_104');
      expect(detail.delivery?.status, ApiDeliveryStatus.outForDelivery);
      expect(detail.delivery?.rider?.name, 'Amit Kumar');
      expect(detail.delivery?.rider?.lastLatitude, 25.19);

      final pushOk = await client.registerPushToken(
        const PushTokenRequest(
          deviceId: 'dev_1',
          expoPushToken: 'ExponentPushToken[abc]',
          platform: 'android',
          appVersion: '1.0.0+1',
        ),
      );
      expect(pushOk, isTrue);
    });

    test('Parses Zod errorFormat (400/409) & rejects missing token (401)', () async {
      final tokenStorage = InMemoryTokenStorage();
      final client = CustomerApiClient(
        baseUrl: baseUrl,
        tokenStorage: tokenStorage,
        httpClient: MockClient((req) async {
          return http.Response(
            jsonEncode({
              'error': {
                'code': 'VALIDATION_ERROR',
                'message': 'Validation failed',
                'fieldErrors': {
                  'addressLine1': ['Must be at least 3 characters'],
                },
              },
            }),
            400,
          );
        }),
      );

      await expectLater(
        () => client.getProfile(),
        throwsA(
          isA<CustomerApiException>()
              .having((e) => e.isUnauthorized, 'isUnauthorized', isTrue),
        ),
      );

      await tokenStorage.writeAccessToken('tok_val');
      await expectLater(
        () => client.createAddress(
          const CreateAddressRequest(
            label: 'Home',
            addressLine1: 'ab',
            city: 'Kota',
          ),
        ),
        throwsA(
          isA<CustomerApiException>()
              .having((e) => e.isValidationError, 'isValidationError', isTrue)
              .having((e) => e.code, 'code', 'VALIDATION_ERROR')
              .having(
                (e) => e.displayMessage,
                'displayMessage',
                'Must be at least 3 characters',
              ),
        ),
      );
    });
  });
}
