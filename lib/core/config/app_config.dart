import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/core/money/money.dart';

class AppConfig {
  const AppConfig({
    this.appName = 'Vaishnavi Café',
    this.appVersion = '1.0.0+1',
    this.apiBaseUrl = const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://restro-pos-gamma.vercel.app',
    ),
    this.restaurantUsername = const String.fromEnvironment(
      'RESTAURANT_USERNAME',
      defaultValue: 'hdhhou8',
    ),
    this.razorpayKeyId = const String.fromEnvironment(
      'RAZORPAY_KEY_ID',
      defaultValue: '',
    ),
    this.useLiveApiOverride,
  });

  final String appName;
  final String appVersion;
  final String apiBaseUrl;
  final String restaurantUsername;
  final String razorpayKeyId;
  final bool? useLiveApiOverride;

  static const String placeholderBaseUrl = 'https://<your-vercel-domain>';

  /// Enables live REST calls whenever a real API_BASE_URL is configured
  /// or [useLiveApiOverride] is explicitly set to true.
  bool get isLiveApiEnabled {
    if (useLiveApiOverride != null) return useLiveApiOverride!;
    final trimmed = apiBaseUrl.trim();
    return trimmed.isNotEmpty && !trimmed.contains('<your-vercel-domain>');
  }

  /// True when a Razorpay public Key ID is supplied via --dart-define=RAZORPAY_KEY_ID=...
  bool get isRazorpayConfigured => razorpayKeyId.trim().isNotEmpty;

  // Fees (D-06)
  static const Money packagingFee = Money(1000); // ₹10
  static const Money deliveryFee = Money(4000); // ₹40
  static const Money freeDeliveryThreshold = Money(29900); // ₹299
  static const double gstPercent = 5.0; // TODO(OQ-2): GST rate not confirmed

  // Cart limits
  static const int maxQtyPerLine = 10;

  // Restaurant hours (D-13)
  static const bool isOpen = true;
  static const String opensAt = '10:00 AM';

  // OTP (D-01)
  static const int otpResendSeconds = 30;
  static const int otpLength = 6;
  static const String validOtp = '243891';

  // Coins (D-11)
  static const int coinsPerRupee = 10; // 1 coin per full ₹10
  static const int coinValueRupees = 1; // 1 coin = ₹1
  static const int minCoinsRedemption = 20;
}

final appConfigProvider = Provider<AppConfig>((ref) => const AppConfig());
