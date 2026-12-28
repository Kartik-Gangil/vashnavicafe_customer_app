import 'dart:async';

import 'package:customer_app/core/config/app_config.dart';
import 'package:customer_app/core/network/customer_api_exception.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Abstraction for Firebase Phone Auth on the Flutter client.
/// Flow in customer-app-api.json:
/// "Verify phone number with Firebase Phone Auth on Flutter client ->
///  call POST /api/customer/auth/verify-otp with Firebase idToken ->
///  store returned accessToken in FlutterSecureStorage"
abstract class PhoneAuthService {
  Future<void> sendOtp(String phoneE164);
  Future<String> verifyOtpAndGetIdToken(String smsCode);
}

/// Default dev/fallback implementation used until Firebase config files
/// (`google-services.json` / `GoogleService-Info.plist`) and `firebase_auth`
/// are supplied. Override [phoneAuthServiceProvider] with a FirebaseAuth
/// adapter in production builds.
class DevPhoneAuthService implements PhoneAuthService {
  String _lastPhone = '';

  @override
  Future<void> sendOtp(String phoneE164) async {
    _lastPhone = phoneE164;
    if (phoneE164.endsWith('0000')) {
      throw const CustomerApiException(
        statusCode: 400,
        code: 'INVALID_PHONE',
        message: "We couldn't send an OTP to that number.",
      );
    }
  }

  @override
  Future<String> verifyOtpAndGetIdToken(String smsCode) async {
    if (smsCode.length != AppConfig.otpLength || smsCode == '000000') {
      throw const CustomerApiException(
        statusCode: 401,
        code: 'INVALID_OTP',
        message: 'Incorrect OTP',
      );
    }
    return 'firebase-dev-idtoken-${_lastPhone.replaceAll('+', '')}-$smsCode';
  }
}

/// Firebase-backed implementation of [PhoneAuthService] that uses
/// `FirebaseAuth.instance.signInWithCredential` to exchange the SMS code for
/// a Firebase ID token.
///
/// Activate for production builds by overriding [phoneAuthServiceProvider]
/// to provide this class (after adding `google-services.json` /
/// `GoogleService-Info.plist` and running `flutter pub get`).
class FirebasePhoneAuthService implements PhoneAuthService {
  FirebasePhoneAuthService([FirebaseAuth? auth]) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;
  String? _verificationId;

  @override
  Future<void> sendOtp(String phoneE164) async {
    final completer = Completer<void>();
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneE164,
      verificationCompleted: (_) {},
      verificationFailed: (FirebaseAuthException e) => completer.completeError(e),
      codeSent: (String verificationId, int? resendToken) {
        _verificationId = verificationId;
        completer.complete();
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _verificationId = verificationId;
      },
    );
    return completer.future;
  }

  @override
  Future<String> verifyOtpAndGetIdToken(String smsCode) async {
    if (_verificationId == null) {
      throw FirebaseAuthException(
        code: 'MISSING_VERIFICATION_ID',
        message: 'Call sendOtp before verifyOtpAndGetIdToken.',
      );
    }
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: smsCode,
      );
      final userCredential = await _auth.signInWithCredential(credential);
      final idToken = await userCredential.user?.getIdToken();
      if (idToken == null) {
        throw FirebaseAuthException(
          code: 'MISSING_ID_TOKEN',
          message: 'Firebase user has no ID token.',
        );
      }
      return idToken;
    } catch (e) {
      debugPrint('FIREBASE_ERR: $e');
      rethrow;
    }
  }
}

final phoneAuthServiceProvider = Provider<PhoneAuthService>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.isLiveApiEnabled) {
    return FirebasePhoneAuthService();
  }
  return DevPhoneAuthService();
});
