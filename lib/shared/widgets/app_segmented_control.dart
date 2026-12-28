import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

class AppSegmentedControl extends StatelessWidget {
  const AppSegmentedControl({super.key, required this.items, required this.selectedIndex, this.onSelected});
  final List<String> items;
  final int selectedIndex;
  final void Function(int)? onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(items.length, (index) {
          final selected = index == selectedIndex;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => onSelected?.call(index),
              borderRadius: BorderRadius.circular(AppRadius.full),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primaryTint : AppColors.background,
                  border: Border.all(color: selected ? AppColors.primary : AppColors.border),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  items[index],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? AppColors.primary : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
