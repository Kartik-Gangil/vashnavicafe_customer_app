import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/core/config/app_config.dart';
import 'package:customer_app/core/storage/secure_token_storage.dart';
import 'package:customer_app/data/models/customer_api_models.dart';

/// Abstraction for obtaining a push notification token (FCM / Expo) for
/// `POST /api/customer/push-tokens`.
abstract class PushTokenProvider {
  Future<String?> getPushToken();
}

class DefaultPushTokenProvider implements PushTokenProvider {
  const DefaultPushTokenProvider();

  @override
  Future<String?> getPushToken() async => null;
}

class PushRegistrationService {
  const PushRegistrationService({
    required this.tokenStorage,
    required this.pushTokenProvider,
    required this.config,
  });

  final TokenStorage tokenStorage;
  final PushTokenProvider pushTokenProvider;
  final AppConfig config;

  String get platformName {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return 'ios';
      default:
        return 'android';
    }
  }

  Future<PushTokenRequest?> buildRequest({String locale = 'en-IN'}) async {
    final token = await pushTokenProvider.getPushToken();
    if (token == null || token.isEmpty) {
      return null;
    }
    final deviceId = await tokenStorage.getOrCreateDeviceId();
    return PushTokenRequest(
      deviceId: deviceId,
      expoPushToken: token,
      platform: platformName,
      appVersion: config.appVersion,
      locale: locale,
    );
  }
}

final pushTokenProvider = Provider<PushTokenProvider>(
  (ref) => const DefaultPushTokenProvider(),
);

final pushRegistrationServiceProvider = Provider<PushRegistrationService>(
  (ref) => PushRegistrationService(
    tokenStorage: ref.watch(tokenStorageProvider),
    pushTokenProvider: ref.watch(pushTokenProvider),
    config: ref.watch(appConfigProvider),
  ),
);
