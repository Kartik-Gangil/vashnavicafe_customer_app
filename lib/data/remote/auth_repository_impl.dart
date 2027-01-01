import 'dart:convert';
import 'package:customer_app/core/network/customer_api_client.dart';
import 'package:customer_app/core/network/customer_api_exception.dart';
import 'package:customer_app/core/services/phone_auth_service.dart';
import 'package:customer_app/core/services/push_token_service.dart';
import 'package:customer_app/core/storage/secure_token_storage.dart';
import 'package:customer_app/core/storage/storage_service.dart';
import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/data/models/registration_draft.dart';
import 'package:customer_app/data/models/session.dart';
import 'package:customer_app/data/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this.apiClient,
    required this.tokenStorage,
    required this.storageService,
    required this.phoneAuthService,
    required this.pushRegistrationService,
  });

  final CustomerApiClient apiClient;
  final TokenStorage tokenStorage;
  final StorageService storageService;
  final PhoneAuthService phoneAuthService;
  final PushRegistrationService pushRegistrationService;

  RegistrationDraft? _inMemoryDraft;

  @override
  Future<void> sendOtp(String phone) => phoneAuthService.sendOtp(phone);

  @override
  Future<bool> verifyOtp(String code) async {
    await verifyOtpAndAuthenticate(code);
    return true;
  }

  @override
  Future<Session> verifyOtpAndAuthenticate(
    String code, {
    String? phone,
  }) async {
    final idToken = await phoneAuthService.verifyOtpAndGetIdToken(code);
    final res = await apiClient.verifyOtp(idToken: idToken);
    await tokenStorage.writeAccessToken(res.accessToken);
    final session = Session.fromApiCustomer(res.customer);
    final resolved = session.phone.isEmpty && phone != null
        ? session.copyWith(phone: phone)
        : session;
    await saveSession(resolved);
    return resolved;
  }

  @override
  Future<Session?> fetchProfile() async {
    try {
      final dto = await apiClient.getProfile();
      final existing = await getSession();
      final session = Session.fromApiProfile(
        dto,
        dob: existing?.dob,
        gender: existing?.gender,
      );
      await saveSession(session);
      return session;
    } on CustomerApiException catch (e) {
      if (e.isUnauthorized) {
        await tokenStorage.deleteAccessToken();
      }
      rethrow;
    }
  }

  @override
  Future<Session?> updateProfile({
    String? name,
    String? email,
    bool clearEmail = false,
    String? dob,
    bool clearDob = false,
    String? gender,
    bool clearGender = false,
  }) async {
    try {
      final dto = await apiClient.updateProfile(
        UpdateProfileRequest(
          name: name,
          email: email,
          includeNullEmail: clearEmail,
        ),
      );
      final existing = await getSession();
      final session = Session.fromApiProfile(
        dto,
        dob: clearDob ? null : (dob ?? existing?.dob),
        gender: clearGender ? null : (gender ?? existing?.gender),
      );
      await saveSession(session);
      return session;
    } on CustomerApiException catch (e) {
      if (e.isUnauthorized) {
        await tokenStorage.deleteAccessToken();
      }
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    try {
      final token = await tokenStorage.readAccessToken();
      if (token != null && token.isNotEmpty) {
        await apiClient.logout();
      }
    } on CustomerApiException catch (e) {
      if (!e.isUnauthorized) {
        rethrow;
      }
    } finally {
      await tokenStorage.deleteAccessToken();
      await storageService.clearSession();
    }
  }

  @override
  Future<bool> registerPushTokenIfAvailable({String locale = 'en-IN'}) async {
    final payload = await pushRegistrationService.buildRequest(locale: locale);
    if (payload == null) return false;
    try {
      return await apiClient.registerPushToken(payload);
    } on CustomerApiException catch (e) {
      if (e.isUnauthorized) {
        await tokenStorage.deleteAccessToken();
      }
      rethrow;
    }
  }

  @override
  Future<void> saveProfile() async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<Session?> getSession() async {
    final json = await storageService.getSession();
    if (json == null) return null;
    try {
      return Session.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveSession(Session session) async {
    await storageService.saveSession(jsonEncode(session.toJson()));
  }

  @override
  Future<void> clearSession() async {
    await tokenStorage.deleteAccessToken();
    await storageService.clearSession();
  }

  @override
  Future<RegistrationDraft?> getRegistrationDraft() async => _inMemoryDraft;

  @override
  Future<void> saveRegistrationDraft(RegistrationDraft draft) async {
    _inMemoryDraft = draft;
  }

  @override
  Future<void> clearRegistrationDraft() async {
    _inMemoryDraft = null;
  }
}
