import 'package:customer_app/data/models/registration_draft.dart';
import 'package:customer_app/data/models/session.dart';

abstract class AuthRepository {
  Future<void> sendOtp(String phone);
  Future<bool> verifyOtp(String code);
  Future<Session> verifyOtpAndAuthenticate(String code, {String? phone});
  Future<Session?> fetchProfile();
  Future<Session?> updateProfile({
    String? name,
    String? email,
    bool clearEmail = false,
    String? dob,
    bool clearDob = false,
    String? gender,
    bool clearGender = false,
  });
  Future<void> logout();
  Future<bool> registerPushTokenIfAvailable({String locale = 'en-IN'});
  Future<void> saveProfile();
  Future<bool> requestPermission();
  Future<Session?> getSession();
  Future<void> saveSession(Session session);
  Future<void> clearSession();
  Future<RegistrationDraft?> getRegistrationDraft();
  Future<void> saveRegistrationDraft(RegistrationDraft draft);
  Future<void> clearRegistrationDraft();
}
