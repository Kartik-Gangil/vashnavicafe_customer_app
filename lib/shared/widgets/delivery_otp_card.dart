import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:customer_app/core/theme/app_tokens.dart';
import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/shared/widgets/app_snack_bar.dart';

class DeliveryOtpCard extends StatelessWidget {
  const DeliveryOtpCard({super.key, required this.delivery});

  final OrderDeliveryDto delivery;

  @override
  Widget build(BuildContext context) {
    if (!delivery.hasVisibleOtp) return const SizedBox.shrink();
    final otp = delivery.deliveryOtp!.trim();
    final spacedOtp = otp.split('').join('  ');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.pin_outlined,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              const Text(
                'Delivery OTP',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const Spacer(),
              InkWell(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                onTap: () {
                  unawaited(Clipboard.setData(ClipboardData(text: otp)));
                  showAppSnackBar(context, message: 'OTP copied');
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.copy_rounded,
                        size: 15,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Copy',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              spacedOtp,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: 4,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Share this OTP with your delivery partner when your order arrives.',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class DeliveryOtpBadge extends StatelessWidget {
  const DeliveryOtpBadge({super.key, required this.delivery});

  final OrderDeliveryDto delivery;

  @override
  Widget build(BuildContext context) {
    if (!delivery.hasVisibleOtp) return const SizedBox.shrink();
    final otp = delivery.deliveryOtp!.trim();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        'OTP: $otp',
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
          letterSpacing: 0.8,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
