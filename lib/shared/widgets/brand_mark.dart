import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 48});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.restaurant, color: Colors.white, size: size * 0.54),
          Positioned(
            right: size * 0.16,
            bottom: size * 0.18,
            child: Icon(Icons.eco, color: Colors.white.withValues(alpha: 0.9), size: size * 0.24),
          ),
        ],
      ),
    );
  }
}
