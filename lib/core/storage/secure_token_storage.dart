import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

/// Secure storage abstraction for customer JWT access token and device ID,
/// backed by [FlutterSecureStorage] in production and [InMemoryTokenStorage]
/// in unit/widget tests.
abstract class TokenStorage {
  Future<String?> readAccessToken();
  Future<void> writeAccessToken(String token);
  Future<void> deleteAccessToken();
  Future<String> getOrCreateDeviceId();
}

class FlutterSecureTokenStorage implements TokenStorage {
  FlutterSecureTokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const String _accessTokenKey = 'customer_access_token';
  static const String _deviceIdKey = 'customer_device_id';

  @override
  Future<String?> readAccessToken() => _storage.read(key: _accessTokenKey);

  @override
  Future<void> writeAccessToken(String token) =>
      _storage.write(key: _accessTokenKey, value: token);

  @override
  Future<void> deleteAccessToken() => _storage.delete(key: _accessTokenKey);

  @override
  Future<String> getOrCreateDeviceId() async {
    final existing = await _storage.read(key: _deviceIdKey);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final created = const Uuid().v4();
    await _storage.write(key: _deviceIdKey, value: created);
    return created;
  }
}

class InMemoryTokenStorage implements TokenStorage {
  InMemoryTokenStorage({String? initialToken, String? initialDeviceId})
      : _token = initialToken,
        _deviceId = initialDeviceId;

  String? _token;
  String? _deviceId;

  @override
  Future<String?> readAccessToken() async => _token;

  @override
  Future<void> writeAccessToken(String token) async {
    _token = token;
  }

  @override
  Future<void> deleteAccessToken() async {
    _token = null;
  }

  @override
  Future<String> getOrCreateDeviceId() async {
    _deviceId ??= const Uuid().v4();
    return _deviceId!;
  }
}

final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => FlutterSecureTokenStorage(),
);
