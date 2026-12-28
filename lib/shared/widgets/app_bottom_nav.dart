import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.cartCount,
  });
  final int currentIndex;
  final void Function(int) onTap;
  final int cartCount;

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.home_outlined, Icons.home_rounded, 'Home'),
      (Icons.search_outlined, Icons.search_rounded, 'Search'),
      (Icons.shopping_cart_outlined, Icons.shopping_cart_rounded, 'Cart'),
      (Icons.grid_view_outlined, Icons.grid_view_rounded, 'Orders'),
      (Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.8)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (i) {
              final selected = i == currentIndex;
              final item = items[i];
              final color = selected ? AppColors.primary : AppColors.textSecondary;
              Widget iconWidget = Icon(selected ? item.$2 : item.$1, color: color, size: 22);
              if (i == 2 && cartCount > 0) {
                iconWidget = Badge(
                  backgroundColor: AppColors.primary,
                  textColor: Colors.white,
                  label: Text('$cartCount', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
                  child: iconWidget,
                );
              }
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      iconWidget,
                      const SizedBox(height: 3),
                      Text(
                        item.$3,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
