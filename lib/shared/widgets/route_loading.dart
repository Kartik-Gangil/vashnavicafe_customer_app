import 'package:flutter/material.dart';
import 'package:customer_app/core/theme/app_tokens.dart';
import 'package:customer_app/shared/widgets/skeleton_box.dart';

class RouteLoading extends StatelessWidget {
  const RouteLoading({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: child ?? const ListSkeleton(),
        ),
      );
}

class RouteNotFound extends StatelessWidget {
  final String resource;
  const RouteNotFound({super.key, this.resource = 'This item'});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: AppColors.textSecondary),
              const SizedBox(height: 16),
              const Text('Not found', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              Text('$resource is unavailable or no longer exists.', style: const TextStyle(fontSize: 14, color: AppColors.textSecondary), textAlign: TextAlign.center),
            ],
          ),
        ),
      );
}
