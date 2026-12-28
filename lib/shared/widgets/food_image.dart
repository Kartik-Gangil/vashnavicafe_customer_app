import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

class FoodImage extends StatelessWidget {
  const FoodImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.borderRadius = AppRadius.md,
    this.fit = BoxFit.cover,
  });

  final String url;
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        url,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => Container(
          width: width,
          height: height,
          color: AppColors.primaryTint,
          alignment: Alignment.center,
          child: const Icon(Icons.fastfood_rounded, color: AppColors.primary, size: 28),
        ),
      ),
    );
  }
}
