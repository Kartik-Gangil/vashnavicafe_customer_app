import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

enum OnlinePaymentChannel {
  upi,
  card,
  netbanking,
}

enum RazorpayCheckoutStatus {
  success,
  cancelled,
  failed,
}

class RazorpayCheckoutResult {
  const RazorpayCheckoutResult({
    required this.status,
    this.paymentId,
    this.orderId,
    this.signature,
    this.errorCode,
    this.message,
  });

  final RazorpayCheckoutStatus status;
  final String? paymentId;
  final String? orderId;
  final String? signature;
  final int? errorCode;
  final String? message;

  bool get isSuccess => status == RazorpayCheckoutStatus.success;
}

class RazorpayPaymentService {
  Razorpay? _razorpay;
  Completer<RazorpayCheckoutResult>? _activeCompleter;

  Future<RazorpayCheckoutResult> openCheckout({
    required String keyId,
    required int amountPaise,
    required OnlinePaymentChannel channel,
    required String description,
    String merchantName = 'Vashnavi Cafe',
    String? orderId,
    String? customerName,
    String? customerPhone,
    String? customerEmail,
  }) {
    final existing = _activeCompleter;
    if (existing != null && !existing.isCompleted) {
      return Future.value(
        const RazorpayCheckoutResult(
          status: RazorpayCheckoutStatus.failed,
          message: 'A payment window is already open.',
        ),
      );
    }

    final completer = Completer<RazorpayCheckoutResult>();
    _activeCompleter = completer;

    final razorpay = _ensureInstance();

    final prefill = <String, Object>{
      if (customerName != null && customerName.trim().isNotEmpty)
        'name': customerName.trim(),
      if (customerPhone != null && customerPhone.trim().isNotEmpty)
        'contact': customerPhone.trim(),
      if (customerEmail != null && customerEmail.trim().isNotEmpty)
        'email': customerEmail.trim(),
    };

    final options = <String, Object>{
      'key': keyId.trim(),
      'amount': amountPaise,
      'currency': 'INR',
      'name': merchantName,
      'description': description,
      if (orderId != null && orderId.trim().isNotEmpty)
        'order_id': orderId.trim(),
      if (prefill.isNotEmpty) 'prefill': prefill,
      'method': <String, bool>{
        'upi': channel == OnlinePaymentChannel.upi,
        'card': channel == OnlinePaymentChannel.card,
        'netbanking': channel == OnlinePaymentChannel.netbanking,
        'wallet': false,
        'emi': false,
        'paylater': false,
      },
      'theme': <String, String>{
        'color': '#FF6A00',
      },
      'retry': <String, Object>{
        'enabled': true,
        'max_count': 2,
      },
    };

    try {
      razorpay.open(options);
    } catch (e) {
      _complete(
        RazorpayCheckoutResult(
          status: RazorpayCheckoutStatus.failed,
          message: 'Could not open payment checkout: $e',
        ),
      );
    }

    return completer.future;
  }

  Razorpay _ensureInstance() {
    if (_razorpay != null) return _razorpay!;
    final rzp = Razorpay();
    rzp.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleSuccess);
    rzp.on(Razorpay.EVENT_PAYMENT_ERROR, _handleError);
    rzp.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    _razorpay = rzp;
    return rzp;
  }

  void _handleSuccess(PaymentSuccessResponse response) {
    _complete(
      RazorpayCheckoutResult(
        status: RazorpayCheckoutStatus.success,
        paymentId: response.paymentId,
        orderId: response.orderId,
        signature: response.signature,
      ),
    );
  }

  void _handleError(PaymentFailureResponse response) {
    final isCancelled = response.code == Razorpay.PAYMENT_CANCELLED;
    _complete(
      RazorpayCheckoutResult(
        status: isCancelled
            ? RazorpayCheckoutStatus.cancelled
            : RazorpayCheckoutStatus.failed,
        errorCode: response.code,
        message: response.message ??
            (isCancelled ? 'Payment cancelled.' : 'Payment failed. Please try again.'),
      ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    _complete(
      RazorpayCheckoutResult(
        status: RazorpayCheckoutStatus.failed,
        message: 'External wallet selected: ${response.walletName ?? 'Unknown'}',
      ),
    );
  }

  void _complete(RazorpayCheckoutResult result) {
    final completer = _activeCompleter;
    _activeCompleter = null;
    if (completer != null && !completer.isCompleted) {
      completer.complete(result);
    }
  }

  void dispose() {
    _razorpay?.clear();
    _razorpay = null;
    _activeCompleter = null;
  }
}

final razorpayPaymentServiceProvider = Provider<RazorpayPaymentService>((ref) {
  final service = RazorpayPaymentService();
  ref.onDispose(service.dispose);
  return service;
});
