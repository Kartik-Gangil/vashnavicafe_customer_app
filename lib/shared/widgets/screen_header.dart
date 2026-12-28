import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, this.title, this.onBack, this.rightIcon, this.onRight, this.rightLabel, this.showBack = true});
  final String? title;
  final VoidCallback? onBack;
  final IconData? rightIcon;
  final VoidCallback? onRight;
  final String? rightLabel;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          if (showBack)
            InkWell(onTap: onBack ?? () => Navigator.of(context).pop(), child: const Icon(Icons.arrow_back, size: 20)),
          if (showBack) const SizedBox(width: 12),
          if (title != null)
            Expanded(child: Text(title!, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
          if (rightLabel != null)
            InkWell(onTap: onRight, child: Text(rightLabel!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary))),
          if (rightIcon != null) InkWell(onTap: onRight, child: Icon(rightIcon, size: 20, color: AppColors.primary)),
        ],
      ),
    );
  }
}
