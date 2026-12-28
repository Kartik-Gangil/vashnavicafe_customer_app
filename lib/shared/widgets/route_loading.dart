import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

class RouteLoading extends StatelessWidget {
  const RouteLoading({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
  );
}

class RouteNotFound extends StatelessWidget {
  final String resource;
  const RouteNotFound({super.key, this.resource = 'This item'});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: AppColors.textSecondary),
          const SizedBox(height: 16),
          Text('Not found', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text('$resource is unavailable or no longer exists.', style: const TextStyle(fontSize: 14, color: AppColors.textSecondary), textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
