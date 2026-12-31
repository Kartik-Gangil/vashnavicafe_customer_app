import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:customer_app/core/theme/app_tokens.dart';
import 'package:customer_app/shared/widgets/skeleton_box.dart';
import 'package:customer_app/state/app_state_notifier.dart';

class BootstrapScreen extends ConsumerWidget {
  const BootstrapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appStateProvider);
    if (appState.hydrated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go(appState.session != null ? '/home' : '/splash');
      });
    }
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            BrandMarkWidget(size: 64),
            SizedBox(height: 20),
            SkeletonBox(width: 120, height: 10, borderRadius: AppRadius.full),
          ],
        ),
      ),
    );
  }
}

class BrandMarkWidget extends StatelessWidget {
  final double size;
  const BrandMarkWidget({super.key, this.size = 48});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
        child: const Icon(Icons.restaurant, color: Colors.white, size: 28),
      );
}
