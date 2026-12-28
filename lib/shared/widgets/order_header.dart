import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

class OrderHeader extends StatelessWidget {
  const OrderHeader({super.key, required this.title, this.onBack, this.rightAction});
  final String title;
  final VoidCallback? onBack;
  final Widget? rightAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          if (onBack != null)
            InkWell(onTap: onBack, child: const Icon(Icons.arrow_back, size: 20)),
          if (onBack != null) const SizedBox(width: 12),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
          if (rightAction != null) rightAction!,
        ],
      ),
    );
  }
}
