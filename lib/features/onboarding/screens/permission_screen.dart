import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:customer_app/core/strings/app_strings.dart';
import 'package:customer_app/core/theme/app_tokens.dart';
import 'package:customer_app/data/models/session.dart';
import 'package:customer_app/shared/widgets/app_button.dart';
import 'package:customer_app/state/providers.dart';

class PermissionLocationRoute extends ConsumerStatefulWidget {
  const PermissionLocationRoute({super.key});
  @override
  ConsumerState<PermissionLocationRoute> createState() => _PermissionLocationRouteState();
}

class _PermissionLocationRouteState extends ConsumerState<PermissionLocationRoute> {
  bool _requesting = false;

  Future<void> _handle() async {
    setState(() => _requesting = true);
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) context.go('/permissions/notifications');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              const _LocationMapIllustration(),
              const SizedBox(height: 36),
              const Text(
                AppStrings.allowLocationAccess,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),
              const Text(
                AppStrings.locationDescription,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _requesting ? null : _handle,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF3F4F6),
                    foregroundColor: AppColors.textPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                  ),
                  icon: _requesting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                        )
                      : const Icon(Icons.location_on, color: AppColors.primary, size: 20),
                  label: const Text(
                    AppStrings.useCurrentLocation,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go('/permissions/notifications'),
                child: const Text(
                  AppStrings.skipForNow,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationMapIllustration extends StatelessWidget {
  const _LocationMapIllustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 176,
      height: 176,
      decoration: const BoxDecoration(
        color: Color(0xFFF3F4F6),
        shape: BoxShape.circle,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipOval(
            child: CustomPaint(
              size: const Size(176, 176),
              painter: _MapCirclesPainter(),
            ),
          ),
          const Positioned(
            top: 42,
            child: Icon(Icons.location_on_rounded, size: 68, color: AppColors.primary),
          ),
          Positioned(
            bottom: 48,
            child: Container(
              width: 24,
              height: 7,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapCirclesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final parkPaint = Paint()..color = const Color(0xFFD1FAE5);
    canvas.drawCircle(Offset(size.width * 0.22, size.height * 0.35), 24, parkPaint);
    canvas.drawCircle(Offset(size.width * 0.80, size.height * 0.72), 26, parkPaint);

    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(0, size.height * 0.3), Offset(size.width, size.height * 0.75), roadPaint);
    canvas.drawLine(Offset(size.width * 0.65, 0), Offset(size.width * 0.25, size.height), roadPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PermissionNotificationsRoute extends ConsumerStatefulWidget {
  const PermissionNotificationsRoute({super.key});
  @override
  ConsumerState<PermissionNotificationsRoute> createState() => _PermissionNotificationsRouteState();
}

class _PermissionNotificationsRouteState extends ConsumerState<PermissionNotificationsRoute> {
  bool _requesting = false;

  void _completeOnboarding() {
    final draft = ref.read(appStateProvider).registrationDraft;
    if (draft == null) {
      context.go('/login');
      return;
    }
    final existing = ref.read(appStateProvider).session;
    final session = Session(
      id: existing?.id,
      phone: draft.phone.isNotEmpty ? draft.phone : (existing?.phone ?? ''),
      name: (draft.name?.trim().isNotEmpty ?? false)
          ? draft.name!.trim()
          : (existing?.name ?? ''),
      email: draft.email,
      dob: existing?.dob,
      gender: existing?.gender,
      isActive: existing?.isActive ?? true,
    );
    ref.read(appStateProvider.notifier).setSession(session);
    ref.read(appStateProvider.notifier).setRegistrationDraft(null);
    context.go('/home');
  }

  Future<void> _handleAllow() async {
    setState(() => _requesting = true);
    var granted = false;
    try {
      final status = await Permission.notification.request();
      granted = status.isGranted || status.isProvisional;
    } catch (_) {
      // Platform may not support runtime notification permission (e.g. web).
      granted = true;
    }
    await ref.read(appStateProvider.notifier).setNotificationsEnabled(granted);
    if (granted) {
      try {
        await ref.read(authRepositoryProvider).registerPushTokenIfAvailable();
      } catch (_) {
        // Non-fatal if push registration is unavailable during onboarding.
      }
    }
    if (mounted) _completeOnboarding();
  }

  Future<void> _handleNotNow() async {
    await ref.read(appStateProvider.notifier).setNotificationsEnabled(false);
    if (mounted) _completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            children: [
              const Spacer(),
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: AppColors.coinBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.notifications_active_rounded, size: 78, color: Color(0xFFFBBF24)),
                  ),
                  Positioned(
                    top: 14,
                    right: 18,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        '1',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 36),
              const Text(
                AppStrings.stayInTheLoop,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),
              const Text(
                AppStrings.notificationsDescription,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
              ),
              const Spacer(),
              AppButton(
                text: AppStrings.allowNotifications,
                onPressed: _handleAllow,
                loading: _requesting,
              ),
              const SizedBox(height: 12),
              AppButton(
                text: AppStrings.notNow,
                variant: AppButtonVariant.outline,
                onPressed: _handleNotNow,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
