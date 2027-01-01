import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:customer_app/core/strings/app_strings.dart';
import 'package:customer_app/core/theme/app_tokens.dart';
import 'package:customer_app/data/models/order.dart';
import 'package:customer_app/shared/widgets/app_scaffold.dart';
import 'package:customer_app/shared/widgets/app_snack_bar.dart';
import 'package:customer_app/shared/widgets/delivery_otp_card.dart';
import 'package:customer_app/state/providers.dart';

class LiveTrackingRoute extends ConsumerStatefulWidget {
  final String orderId;
  const LiveTrackingRoute({required this.orderId, super.key});

  @override
  ConsumerState<LiveTrackingRoute> createState() => _LiveTrackingRouteState();
}

class _LiveTrackingRouteState extends ConsumerState<LiveTrackingRoute> {
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_refresh());
    });
    _pollTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => unawaited(_refresh()),
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (!ref.read(appConfigProvider).isLiveApiEnabled) return;
    try {
      await ref.read(appStateProvider.notifier).fetchOrderDetail(widget.orderId);
    } catch (_) {
      // Keep current tracking view if transient error.
    }
  }

  Future<void> _callRider(String phone, String name) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (mounted) {
      showAppSnackBar(context, message: 'Calling $name ($phone)...');
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = ref
        .watch(appStateProvider)
        .orders
        .where((o) => o.id == widget.orderId)
        .firstOrNull;
    final del = order?.delivery;
    final rider = del?.rider;
    final etaMinutes = del?.estimatedMinutes;
    final etaBubbleText = etaMinutes != null ? '$etaMinutes mins\naway' : '5 mins\naway';
    final etaHeading = order?.status == OrderStatus.delivered
        ? 'Order Delivered'
        : 'Your order is on the way';
    final etaSubheading = order?.status == OrderStatus.delivered
        ? 'Delivered successfully'
        : etaMinutes != null
            ? 'Arriving in $etaMinutes mins'
            : 'Arriving in 5 mins';

    final riderName = rider?.name ?? 'Delivery Partner';
    final riderSub = rider != null
        ? [
            if (rider.vehicleType != null) rider.vehicleType!,
            if (rider.vehicleNumber != null) rider.vehicleNumber!,
          ].join(' · ')
        : 'Your Delivery Partner';

    return AppScaffold(
      title: AppStrings.liveTracking,
      showBack: true,
      rightAction: IconButton(
        icon: const Icon(Icons.refresh_rounded, color: AppColors.textPrimary),
        onPressed: _refresh,
      ),
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _LiveMapPainter(),
                  ),
                ),
                const Positioned(
                  top: 110,
                  left: 72,
                  child: Icon(
                    Icons.location_on_rounded,
                    color: AppColors.primary,
                    size: 42,
                  ),
                ),
                Positioned(
                  bottom: 92,
                  right: 88,
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.14),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.delivery_dining_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),
                ),
                Positioned(
                  top: 120,
                  right: 54,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Text(
                      etaBubbleText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
                if (rider?.lastLatitude != null &&
                    rider?.lastLongitude != null)
                  Positioned(
                    bottom: 14,
                    left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        'Rider GPS: ${rider!.lastLatitude!.toStringAsFixed(4)}, ${rider.lastLongitude!.toStringAsFixed(4)}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.xl),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  etaHeading,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  etaSubheading,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (del?.hasVisibleOtp == true) ...[
                  const SizedBox(height: 14),
                  DeliveryOtpCard(delivery: del!),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 21,
                      backgroundColor: AppColors.primaryTint,
                      child: Icon(
                        Icons.person_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            riderName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            riderSub.isEmpty
                                ? 'Your Delivery Partner'
                                : riderSub,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Text(
                      '4.8',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: 3),
                    const Icon(
                      Icons.star_rounded,
                      color: AppColors.warning,
                      size: 17,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: (rider?.phone.isNotEmpty ?? false)
                            ? () => unawaited(
                                  _callRider(
                                    rider!.phone,
                                    riderName,
                                  ),
                                )
                            : null,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          minimumSize: const Size.fromHeight(40),
                        ),
                        child: const Icon(
                          Icons.call_outlined,
                          size: 19,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => context.push('/support'),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          minimumSize: const Size.fromHeight(40),
                        ),
                        child: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 19,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.info_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Need help with your order?',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Our support team is here for you.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => context.push('/support'),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.sm),
                            ),
                            minimumSize: const Size.fromHeight(38),
                          ),
                          child: const Text(
                            AppStrings.contactSupport,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFFF3F4F6);
    canvas.drawRect(Offset.zero & size, bg);

    final park = Paint()..color = const Color(0xFFD1FAE5);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.62, size.height * 0.14, 90, 70),
        const Radius.circular(14),
      ),
      park,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.08, size.height * 0.56, 84, 64),
        const Radius.circular(14),
      ),
      park,
    );

    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(0, size.height * 0.25),
      Offset(size.width, size.height * 0.42),
      road,
    );
    canvas.drawLine(
      Offset(size.width * 0.28, 0),
      Offset(size.width * 0.52, size.height),
      road,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.72),
      Offset(size.width, size.height * 0.58),
      road,
    );

    final routePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(92, 146)
      ..lineTo(size.width * 0.48, size.height * 0.45)
      ..lineTo(size.width - 108, size.height - 112);
    canvas.drawPath(path, routePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
