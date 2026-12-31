import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:customer_app/core/theme/app_tokens.dart';

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.borderRadius = AppRadius.md,
  });

  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.primaryTint,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

class _ShimmerBlock extends StatelessWidget {
  const _ShimmerBlock({
    this.width = double.infinity,
    required this.height,
    this.borderRadius = AppRadius.md,
  });

  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

/// Home screen skeleton: header, search bar, promo banner, chips, 2x2 food grid.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.primaryTint,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                _ShimmerBlock(width: 36, height: 36, borderRadius: AppRadius.full),
                SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ShimmerBlock(width: 110, height: 12),
                    SizedBox(height: 6),
                    _ShimmerBlock(width: 160, height: 14),
                  ],
                ),
                Spacer(),
                _ShimmerBlock(width: 36, height: 36, borderRadius: AppRadius.full),
              ],
            ),
            const SizedBox(height: 16),
            const _ShimmerBlock(height: 46, borderRadius: AppRadius.full),
            const SizedBox(height: 18),
            const _ShimmerBlock(height: 140, borderRadius: AppRadius.lg),
            const SizedBox(height: 20),
            const _ShimmerBlock(width: 130, height: 16),
            const SizedBox(height: 12),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 5,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, __) => const _ShimmerBlock(
                  width: 78,
                  height: 36,
                  borderRadius: AppRadius.full,
                ),
              ),
            ),
            const SizedBox(height: 22),
            const _ShimmerBlock(width: 150, height: 16),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 4,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.82,
              ),
              itemBuilder: (_, __) => const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _ShimmerBlock(height: double.infinity, borderRadius: AppRadius.lg),
                  ),
                  SizedBox(height: 8),
                  _ShimmerBlock(width: 110, height: 14),
                  SizedBox(height: 6),
                  _ShimmerBlock(width: 64, height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vertical list skeleton for items, favorites, coupons, offers, addresses, and search.
class ListSkeleton extends StatelessWidget {
  const ListSkeleton({
    super.key,
    this.itemCount = 6,
    this.imageSize = 68,
    this.padding = const EdgeInsets.all(16),
  });

  final int itemCount;
  final double imageSize;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.primaryTint,
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: padding,
        itemCount: itemCount,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, __) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ShimmerBlock(
              width: imageSize,
              height: imageSize,
              borderRadius: AppRadius.md,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ShimmerBlock(height: 14),
                  SizedBox(height: 8),
                  _ShimmerBlock(width: 180, height: 12),
                  SizedBox(height: 8),
                  _ShimmerBlock(width: 90, height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 3-column grid skeleton matching CategoriesScreen.
class CategoryGridSkeleton extends StatelessWidget {
  const CategoryGridSkeleton({super.key, this.itemCount = 9});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.primaryTint,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        itemCount: itemCount,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 16,
          mainAxisSpacing: 20,
          childAspectRatio: 0.78,
        ),
        itemBuilder: (_, __) => const Column(
          children: [
            Expanded(
              child: _ShimmerBlock(height: double.infinity, borderRadius: AppRadius.lg),
            ),
            SizedBox(height: 8),
            _ShimmerBlock(width: 64, height: 12),
          ],
        ),
      ),
    );
  }
}

/// Detail screen skeleton for Menu Item, Customize, Order Details, and Order Confirmation.
class DetailSkeleton extends StatelessWidget {
  const DetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.primaryTint,
      child: const SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ShimmerBlock(height: 220, borderRadius: AppRadius.lg),
            SizedBox(height: 18),
            _ShimmerBlock(width: 210, height: 20),
            SizedBox(height: 10),
            _ShimmerBlock(width: 140, height: 14),
            SizedBox(height: 18),
            _ShimmerBlock(height: 12),
            SizedBox(height: 8),
            _ShimmerBlock(width: 260, height: 12),
            SizedBox(height: 24),
            _ShimmerBlock(height: 60, borderRadius: AppRadius.md),
            SizedBox(height: 12),
            _ShimmerBlock(height: 60, borderRadius: AppRadius.md),
            SizedBox(height: 12),
            _ShimmerBlock(height: 60, borderRadius: AppRadius.md),
          ],
        ),
      ),
    );
  }
}

/// Timeline skeleton matching OrderTrackingScreen.
class OrderTrackingSkeleton extends StatelessWidget {
  const OrderTrackingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.primaryTint,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _ShimmerBlock(width: 180, height: 16),
            const SizedBox(height: 10),
            const Row(
              children: [
                _ShimmerBlock(width: 120, height: 12),
                Spacer(),
                _ShimmerBlock(width: 72, height: 14),
              ],
            ),
            const SizedBox(height: 18),
            const _ShimmerBlock(height: 86, borderRadius: AppRadius.md),
            const SizedBox(height: 24),
            ...List.generate(
              5,
              (_) => const Padding(
                padding: EdgeInsets.only(bottom: 18),
                child: Row(
                  children: [
                    _ShimmerBlock(width: 30, height: 30, borderRadius: AppRadius.full),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _ShimmerBlock(width: 150, height: 14),
                          SizedBox(height: 6),
                          _ShimmerBlock(width: 96, height: 12),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const _ShimmerBlock(height: 92, borderRadius: AppRadius.md),
          ],
        ),
      ),
    );
  }
}
