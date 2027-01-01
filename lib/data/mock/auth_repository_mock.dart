import 'dart:convert';
import 'package:customer_app/core/storage/storage_service.dart';
import 'package:customer_app/data/models/registration_draft.dart';
import 'package:customer_app/data/models/session.dart';
import 'package:customer_app/data/repositories/auth_repository.dart';

class AuthRepositoryMock implements AuthRepository {
  AuthRepositoryMock(this._storage);
  final StorageService _storage;

  static const Duration _delay = Duration(milliseconds: 700);

  @override
  Future<void> sendOtp(String phone) async {
    await Future.delayed(_delay);
    if (phone.endsWith('0000')) {
      throw Exception("We couldn't send an OTP to that number.");
    }
  }

  @override
  Future<bool> verifyOtp(String code) async {
    await Future.delayed(const Duration(milliseconds: 650));
    // Dev mock accepts any 6-digit OTP (matches DevPhoneAuthService behavior).
    // The only invalid codes are wrong-length or all zeros.
    if (code.length != 6 || code == '000000') {
      throw Exception("That code doesn't match. Please try again.");
    }
    return true;
  }

  @override
  Future<Session> verifyOtpAndAuthenticate(
    String code, {
    String? phone,
  }) async {
    await verifyOtp(code);
    return Session(
      phone: phone ?? '',
      name: '',
      email: null,
    );
  }

  @override
  Future<Session?> fetchProfile() => getSession();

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
    final existing = await getSession();
    if (existing == null) return null;
    final updated = existing.copyWith(
      name: name,
      email: email,
      clearEmail: clearEmail,
      dob: dob,
      clearDob: clearDob,
      gender: gender,
      clearGender: clearGender,
    );
    await saveSession(updated);
    return updated;
  }

  @override
  Future<void> logout() => clearSession();

  @override
  Future<bool> registerPushTokenIfAvailable({String locale = 'en-IN'}) async =>
      false;

  @override
  Future<void> saveProfile() async {
    await Future.delayed(const Duration(milliseconds: 450));
  }

  @override
  Future<bool> requestPermission() async {
    await Future.delayed(const Duration(milliseconds: 700));
    return true;
  }

  @override
  Future<Session?> getSession() async {
    final json = await _storage.getSession();
    if (json == null) return null;
    return Session.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  @override
  Future<void> saveSession(Session session) async {
    await _storage.saveSession(jsonEncode(session.toJson()));
  }

  @override
  Future<void> clearSession() => _storage.clearSession();

  @override
  Future<RegistrationDraft?> getRegistrationDraft() async {
    final json = await _storage.getSession();
    if (json == null) return null;
    return RegistrationDraft.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  @override
  Future<void> saveRegistrationDraft(RegistrationDraft draft) async {
    // In-memory only per D-15; not persisted
  }

  @override
  Future<void> clearRegistrationDraft() async {}
}
