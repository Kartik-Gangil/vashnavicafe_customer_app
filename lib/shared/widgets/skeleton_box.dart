import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/app_tokens.dart';

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width = double.infinity, required this.height});
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.primaryTint,
      child: Container(width: width, height: height, decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.md))),
    );
  }
}
