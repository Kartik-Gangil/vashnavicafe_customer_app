import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  final _secure = const FlutterSecureStorage();
  SharedPreferences? _prefs;

  static const String _sessionKey = 'session';
  static const String _cartKey = 'cart';
  static const String _favoritesKey = 'favorites';
  static const String _lastOrderKey = 'lastOrder';
  static const String _readNotificationsKey = 'readNotificationIds';
  static const String _notificationsEnabledKey = 'notificationsEnabled';
  static const String _schemaVersionKey = 'schemaVersion';
  static const int _schemaVersion = 1;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final version = _prefs?.getInt(_schemaVersionKey) ?? 0;
    if (version != _schemaVersion) {
      await _prefs?.remove(_cartKey);
      await _prefs?.remove(_favoritesKey);
      await _prefs?.remove(_lastOrderKey);
      await _prefs?.setInt(_schemaVersionKey, _schemaVersion);
    }
  }

  // Session (secure storage)
  Future<String?> getSession() => _secure.read(key: _sessionKey);
  Future<void> saveSession(String json) => _secure.write(key: _sessionKey, value: json);
  Future<void> clearSession() => _secure.delete(key: _sessionKey);

  // Cart (shared_preferences)
  Future<String?> getCart() async => _prefs?.getString(_cartKey);
  Future<void> saveCart(String json) => _prefs?.setString(_cartKey, json) ?? Future.value();
  Future<void> clearCart() => _prefs?.remove(_cartKey) ?? Future.value();

  // Favorites
  Future<String?> getFavorites() async => _prefs?.getString(_favoritesKey);
  Future<void> saveFavorites(String json) => _prefs?.setString(_favoritesKey, json) ?? Future.value();
  Future<void> clearFavorites() => _prefs?.remove(_favoritesKey) ?? Future.value();

  // Last order
  Future<String?> getLastOrder() async => _prefs?.getString(_lastOrderKey);
  Future<void> saveLastOrder(String json) => _prefs?.setString(_lastOrderKey, json) ?? Future.value();
  Future<void> clearLastOrder() => _prefs?.remove(_lastOrderKey) ?? Future.value();

  // Notifications
  Future<List<String>> getReadNotificationIds() async =>
      _prefs?.getStringList(_readNotificationsKey) ?? const [];
  Future<void> saveReadNotificationIds(List<String> ids) =>
      _prefs?.setStringList(_readNotificationsKey, ids) ?? Future.value();
  Future<void> clearReadNotificationIds() =>
      _prefs?.remove(_readNotificationsKey) ?? Future.value();
  Future<bool> getNotificationsEnabled() async =>
      _prefs?.getBool(_notificationsEnabledKey) ?? true;
  Future<void> saveNotificationsEnabled(bool enabled) =>
      _prefs?.setBool(_notificationsEnabledKey, enabled) ?? Future.value();
}
