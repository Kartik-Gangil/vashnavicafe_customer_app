import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

class AppChip extends StatelessWidget {
  const AppChip({super.key, required this.label, this.selected = false, this.onSelected});
  final String label;
  final bool selected;
  final VoidCallback? onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: selected ? AppColors.primary : AppColors.textSecondary)),
      selected: selected,
      onSelected: (_) => onSelected?.call(),
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primaryTint,
      checkmarkColor: AppColors.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.full), side: BorderSide(color: selected ? AppColors.primary : AppColors.border)),
      side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
    );
  }
}
