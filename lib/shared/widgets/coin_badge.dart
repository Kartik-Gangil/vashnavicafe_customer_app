import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

class CoinBadge extends StatelessWidget {
  const CoinBadge({super.key, required this.coins});
  final int coins;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: AppColors.warning.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(AppRadius.full)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.monetization_on, color: AppColors.warning, size: 16),
          const SizedBox(width: 4),
          Text('$coins', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.warning)),
        ],
      ),
    );
  }
}
