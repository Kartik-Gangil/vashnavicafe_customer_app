import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/brand_mark.dart';

class SplashScreenRoute extends StatefulWidget {
  const SplashScreenRoute({super.key});
  @override
  State<SplashScreenRoute> createState() => _SplashScreenRouteState();
}

class _SplashScreenRouteState extends State<SplashScreenRoute> with SingleTickerProviderStateMixin {
  late final AnimationController _dotController;

  @override
  void initState() {
    super.initState();
    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 2200), () {
        if (mounted) context.go('/login');
      });
    });
  }

  @override
  void dispose() {
    _dotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: _FoodDoodleBackground()),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const BrandMark(size: 88),
                  const SizedBox(height: 20),
                  const Text(
                    'Vaishnavi',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Cafe & Restaurant',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Delicious food,\ndelivered with love ❤️',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 36),
                  AnimatedBuilder(
                    animation: _dotController,
                    builder: (_, __) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (i) {
                          final phase = (_dotController.value * 3 - i).abs();
                          final active = phase < 0.7 || phase > 2.3;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: active ? 10 : 8,
                            height: active ? 10 : 8,
                            decoration: BoxDecoration(
                              color: active ? AppColors.primary : AppColors.primary.withValues(alpha: 0.35),
                              shape: BoxShape.circle,
                            ),
                          );
                        }),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FoodDoodleBackground extends StatelessWidget {
  const _FoodDoodleBackground();

  @override
  Widget build(BuildContext context) {
    const icons = [
      Icons.ramen_dining_outlined,
      Icons.local_pizza_outlined,
      Icons.local_cafe_outlined,
      Icons.fastfood_outlined,
      Icons.rice_bowl_outlined,
      Icons.bakery_dining_outlined,
      Icons.icecream_outlined,
      Icons.lunch_dining_outlined,
    ];
    return IgnorePointer(
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 24,
          mainAxisSpacing: 32,
        ),
        itemCount: 32,
        itemBuilder: (_, index) {
          final icon = icons[index % icons.length];
          return Transform.rotate(
            angle: (index.isEven ? 1 : -1) * 0.25,
            child: Icon(
              icon,
              size: 32,
              color: AppColors.primary.withValues(alpha: 0.06),
            ),
          );
        },
      ),
    );
  }
}
