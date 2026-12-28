import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../state/app_state_notifier.dart';
import '../../../core/theme/app_tokens.dart';

class BootstrapScreen extends ConsumerWidget {
  const BootstrapScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appStateProvider);
    if (!appState.hydrated) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const BrandMarkWidget(size: 64),
              const SizedBox(height: 16),
              const CircularProgressIndicator(color: AppColors.primary),
            ],
          ),
        ),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.go(appState.session != null ? '/home' : '/splash');
    });
    return const SizedBox.shrink();
  }
}

class BrandMarkWidget extends StatelessWidget {
  final double size;
  const BrandMarkWidget({super.key, this.size = 48});
  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
    child: const Icon(Icons.restaurant, color: Colors.white, size: 28),
  );
}
