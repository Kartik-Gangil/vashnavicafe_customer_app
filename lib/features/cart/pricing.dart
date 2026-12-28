import '../../core/config/app_config.dart';
import '../../core/money/money.dart';

class PricingConfig {
  const PricingConfig({
    required this.packagingFee,
    required this.deliveryFee,
    required this.freeDeliveryThreshold,
    required this.gstPercent,
  });
  final Money packagingFee;
  final Money deliveryFee;
  final Money freeDeliveryThreshold;
  final double gstPercent;
}

class Bill {
  const Bill({
    required this.itemTotal,
    required this.packaging,
    required this.delivery,
    required this.deliveryWaived,
    required this.couponDiscount,
    required this.coinDiscount,
    required this.gst,
    required this.toPay,
  });
  final Money itemTotal;
  final Money packaging;
  final Money delivery;
  final bool deliveryWaived;
  final Money couponDiscount;
  final Money coinDiscount;
  final Money gst;
  final Money toPay;
}

Bill computeBill({
  required Money itemTotal,
  required PricingConfig cfg,
  Money couponDiscount = Money.zero,
  Money coinDiscount = Money.zero,
  bool includeDelivery = true,
}) {
  final waived = includeDelivery && itemTotal >= cfg.freeDeliveryThreshold;
  final delivery = !includeDelivery
      ? Money.zero
      : (waived ? Money.zero : cfg.deliveryFee);
  final rawTaxable = itemTotal - couponDiscount - coinDiscount;
  final taxable = rawTaxable.paise < 0 ? Money.zero : rawTaxable;
  final gst = Money((taxable.paise * cfg.gstPercent / 100).round());
  final toPay = itemTotal + cfg.packagingFee + delivery + gst - couponDiscount - coinDiscount;
  return Bill(
    itemTotal: itemTotal,
    packaging: cfg.packagingFee,
    delivery: delivery,
    deliveryWaived: waived,
    couponDiscount: couponDiscount,
    coinDiscount: coinDiscount,
    gst: gst,
    toPay: toPay.paise < 0 ? Money.zero : toPay,
  );
}

PricingConfig defaultPricingConfig() => PricingConfig(
  packagingFee: AppConfig.packagingFee,
  deliveryFee: AppConfig.deliveryFee,
  freeDeliveryThreshold: AppConfig.freeDeliveryThreshold,
  gstPercent: AppConfig.gstPercent,
);
