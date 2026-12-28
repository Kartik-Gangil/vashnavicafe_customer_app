import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:customer_app/core/config/app_config.dart';
import 'package:customer_app/core/network/customer_api_exception.dart';
import 'package:customer_app/core/storage/secure_token_storage.dart';
import 'package:customer_app/data/models/customer_api_models.dart';

/// HTTP client implementing all 15 client endpoints of restro-POS Customer
/// Ordering App API (customer-app-api.json v1.0.0).
///
/// Note: `POST /api/customer/webhooks/payments/{provider}` is server-to-server
/// only and intentionally not exposed here.
class CustomerApiClient {
  CustomerApiClient({
    required String baseUrl,
    required this.tokenStorage,
    http.Client? httpClient,
  })  : _baseUrl = _normalizeBaseUrl(baseUrl),
        _httpClient = httpClient ?? http.Client();

  final String _baseUrl;
  final TokenStorage tokenStorage;
  final http.Client _httpClient;

  static String _normalizeBaseUrl(String raw) {
    final trimmed = raw.trim();
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }

  Uri _uri(String path) => Uri.parse('$_baseUrl$path');

  Future<Map<String, String>> _headers({required bool authRequired}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (authRequired) {
      final token = await tokenStorage.readAccessToken();
      if (token == null || token.isEmpty) {
        throw const CustomerApiException(
          statusCode: 401,
          code: 'UNAUTHORIZED',
          message: 'Missing customer access token.',
        );
      }
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Map<String, dynamic> _decodeObject(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CustomerApiException.fromResponse(
        response.statusCode,
        response.body,
      );
    }
    if (response.body.isEmpty) return const {};
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    throw CustomerApiException(
      statusCode: response.statusCode,
      code: 'INVALID_RESPONSE',
      message: 'Expected JSON object response.',
    );
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CustomerApiException.fromResponse(
        response.statusCode,
        response.body,
      );
    }
  }

  // -------------------------------------------------------------------------
  // Auth
  // -------------------------------------------------------------------------

  /// 1. POST /api/customer/auth/verify-otp (authRequired: false)
  Future<VerifyOtpResponse> verifyOtp({required String idToken}) async {
    final response = await _httpClient.post(
      _uri('/api/customer/auth/verify-otp'),
      headers: await _headers(authRequired: false),
      body: jsonEncode({'idToken': idToken}),
    );
    debugPrint('API_STATUS: ${response.statusCode} | BODY: ${response.body}');
    return VerifyOtpResponse.fromJson(_decodeObject(response));
  }

  /// 2. POST /api/customer/auth/logout (authRequired: true)
  Future<bool> logout() async {
    final response = await _httpClient.post(
      _uri('/api/customer/auth/logout'),
      headers: await _headers(authRequired: true),
    );
    final data = _decodeObject(response);
    return (data['ok'] as bool?) ?? true;
  }

  // -------------------------------------------------------------------------
  // Profile
  // -------------------------------------------------------------------------

  /// 3. GET /api/customer/profile (authRequired: true)
  Future<CustomerProfileDto> getProfile() async {
    final response = await _httpClient.get(
      _uri('/api/customer/profile'),
      headers: await _headers(authRequired: true),
    );
    return CustomerProfileDto.fromJson(_decodeObject(response));
  }

  /// 4. PATCH /api/customer/profile (authRequired: true)
  Future<CustomerProfileDto> updateProfile(UpdateProfileRequest request) async {
    final response = await _httpClient.patch(
      _uri('/api/customer/profile'),
      headers: await _headers(authRequired: true),
      body: jsonEncode(request.toJson()),
    );
    return CustomerProfileDto.fromJson(_decodeObject(response));
  }

  // -------------------------------------------------------------------------
  // Addresses
  // -------------------------------------------------------------------------

  /// 5. GET /api/customer/addresses (authRequired: true)
  Future<List<CustomerAddressDto>> listAddresses() async {
    final response = await _httpClient.get(
      _uri('/api/customer/addresses'),
      headers: await _headers(authRequired: true),
    );
    final data = _decodeObject(response);
    final raw = (data['addresses'] as List?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(CustomerAddressDto.fromJson)
        .toList(growable: false);
  }

  /// 6. POST /api/customer/addresses (authRequired: true)
  Future<CustomerAddressDto> createAddress(CreateAddressRequest request) async {
    final response = await _httpClient.post(
      _uri('/api/customer/addresses'),
      headers: await _headers(authRequired: true),
      body: jsonEncode(request.toJson()),
    );
    return CustomerAddressDto.fromJson(_decodeObject(response));
  }

  /// 7. PATCH /api/customer/addresses/{id} (authRequired: true)
  Future<CustomerAddressDto> updateAddress(
    String id,
    UpdateAddressRequest request,
  ) async {
    final encodedId = Uri.encodeComponent(id);
    final response = await _httpClient.patch(
      _uri('/api/customer/addresses/$encodedId'),
      headers: await _headers(authRequired: true),
      body: jsonEncode(request.toJson()),
    );
    return CustomerAddressDto.fromJson(_decodeObject(response));
  }

  /// 8. DELETE /api/customer/addresses/{id} (authRequired: true)
  Future<void> deleteAddress(String id) async {
    final encodedId = Uri.encodeComponent(id);
    final response = await _httpClient.delete(
      _uri('/api/customer/addresses/$encodedId'),
      headers: await _headers(authRequired: true),
    );
    _ensureSuccess(response);
  }

  // -------------------------------------------------------------------------
  // Restaurants (Public)
  // -------------------------------------------------------------------------

  /// 9. GET /api/customer/restaurants/{username} (authRequired: false)
  Future<RestaurantProfileDto> getRestaurant(String username) async {
    final encoded = Uri.encodeComponent(username);
    final response = await _httpClient.get(
      _uri('/api/customer/restaurants/$encoded'),
      headers: await _headers(authRequired: false),
    );
    return RestaurantProfileDto.fromJson(_decodeObject(response));
  }

  /// 10. GET /api/customer/restaurants/{username}/menu (authRequired: false)
  Future<RestaurantMenuResponseDto> getRestaurantMenu(String username) async {
    final encoded = Uri.encodeComponent(username);
    final response = await _httpClient.get(
      _uri('/api/customer/restaurants/$encoded/menu'),
      headers: await _headers(authRequired: false),
    );
    return RestaurantMenuResponseDto.fromJson(_decodeObject(response));
  }

  // -------------------------------------------------------------------------
  // Orders
  // -------------------------------------------------------------------------

  /// 11. POST /api/customer/orders/quote (authRequired: true)
  Future<OrderQuoteDto> quoteOrder(QuoteOrderRequest request) async {
    final response = await _httpClient.post(
      _uri('/api/customer/orders/quote'),
      headers: await _headers(authRequired: true),
      body: jsonEncode(request.toJson()),
    );
    return OrderQuoteDto.fromJson(_decodeObject(response));
  }

  /// 12. POST /api/customer/orders (authRequired: true)
  Future<CustomerOrderDto> createOrder(CreateOrderRequest request) async {
    final response = await _httpClient.post(
      _uri('/api/customer/orders'),
      headers: await _headers(authRequired: true),
      body: jsonEncode(request.toJson()),
    );
    return CustomerOrderDto.fromJson(_decodeObject(response));
  }

  /// 13. GET /api/customer/orders (authRequired: true)
  Future<List<CustomerOrderDto>> listOrders() async {
    final response = await _httpClient.get(
      _uri('/api/customer/orders'),
      headers: await _headers(authRequired: true),
    );
    final data = _decodeObject(response);
    final raw = (data['orders'] as List?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(CustomerOrderDto.fromJson)
        .toList(growable: false);
  }

  /// 14. GET /api/customer/orders/{orderId} (authRequired: true)
  Future<CustomerOrderDto> getOrderDetail(String orderId) async {
    final encodedId = Uri.encodeComponent(orderId);
    final response = await _httpClient.get(
      _uri('/api/customer/orders/$encodedId'),
      headers: await _headers(authRequired: true),
    );
    return CustomerOrderDto.fromJson(_decodeObject(response));
  }

  // -------------------------------------------------------------------------
  // Notifications
  // -------------------------------------------------------------------------

  /// 15. POST /api/customer/push-tokens (authRequired: true)
  Future<bool> registerPushToken(PushTokenRequest request) async {
    final response = await _httpClient.post(
      _uri('/api/customer/push-tokens'),
      headers: await _headers(authRequired: true),
      body: jsonEncode(request.toJson()),
    );
    final data = _decodeObject(response);
    return (data['ok'] as bool?) ?? true;
  }
}

final httpClientProvider = Provider<http.Client>((ref) => http.Client());

final customerApiClientProvider = Provider<CustomerApiClient>((ref) {
  final config = ref.watch(appConfigProvider);
  return CustomerApiClient(
    baseUrl: config.apiBaseUrl,
    tokenStorage: ref.watch(tokenStorageProvider),
    httpClient: ref.watch(httpClientProvider),
  );
});
