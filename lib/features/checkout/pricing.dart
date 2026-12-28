import '../../core/config/app_config.dart';
import '../../core/money/money.dart';

class PricingConfig {
  const PricingConfig({
    this.packagingFee,
    this.deliveryFee,
    this.freeDeliveryThreshold,
    this.gstPercent = 5.0,
  });
  final Money? packagingFee;
  final Money? deliveryFee;
  final Money? freeDeliveryThreshold;
  final double gstPercent;
}

PricingConfig defaultPricingConfig() => const PricingConfig();

class Bill {
  const Bill({
    required this.itemTotal,
    required this.packagingFee,
    required this.deliveryFee,
    required this.gst,
    required this.toPay,
    this.deliveryWaived = false,
  });
  final Money itemTotal;
  final Money packagingFee;
  final Money deliveryFee;
  final Money gst;
  final Money toPay;
  final bool deliveryWaived;
}

Bill computeBill({
  required Money itemTotal,
  required PricingConfig cfg,
  Money? couponDiscount,
  Money? coinDiscount,
}) {
  final packagingFee = cfg.packagingFee ?? AppConfig.packagingFee;
  final deliveryFee = cfg.deliveryFee ?? AppConfig.deliveryFee;
  final freeThreshold = cfg.freeDeliveryThreshold ?? AppConfig.freeDeliveryThreshold;
  final deliveryWaived = itemTotal >= freeThreshold;
  final effectiveDelivery = deliveryWaived ? Money.zero : deliveryFee;
  final gst = Money((itemTotal.paise * cfg.gstPercent ~/ 100));
  final discounts = (couponDiscount ?? Money.zero) + (coinDiscount ?? Money.zero);
  final toPay = (itemTotal + packagingFee + effectiveDelivery + gst) - discounts;
  return Bill(
    itemTotal: itemTotal,
    packagingFee: packagingFee,
    deliveryFee: effectiveDelivery,
    gst: gst,
    toPay: toPay,
    deliveryWaived: deliveryWaived,
  );
}
