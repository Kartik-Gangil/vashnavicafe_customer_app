import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

class OrderStatusCard extends StatelessWidget {
  const OrderStatusCard({super.key, required this.stage, required this.time, required this.isCurrent, required this.isDone});
  final String stage;
  final String time;
  final bool isCurrent;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final color = isDone ? AppColors.success : isCurrent ? AppColors.primary : AppColors.textSecondary;
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(stage, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isDone || isCurrent ? AppColors.textPrimary : AppColors.textSecondary)),
            const SizedBox(height: 2),
            Text(time, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ],
        )),
      ],
    );
  }
}
