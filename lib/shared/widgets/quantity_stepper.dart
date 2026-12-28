import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({super.key, required this.value, required this.onChange, this.min = 1, this.max = 10});
  final int value;
  final void Function(int) onChange;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Button(icon: '−', onPressed: value > min ? () => onChange(value - 1) : null, disabled: value <= min),
          Container(width: 1, height: 24, color: AppColors.border),
          Container(
            width: 40,
            alignment: Alignment.center,
            child: Text('$value', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ),
          Container(width: 1, height: 24, color: AppColors.border),
          _Button(icon: '+', onPressed: value < max ? () => onChange(value + 1) : null, disabled: value >= max),
        ],
      ),
    );
  }
}

class _Button extends StatelessWidget {
  final String icon;
  final VoidCallback? onPressed;
  final bool disabled;
  const _Button({required this.icon, this.onPressed, required this.disabled});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        child: Text(icon, style: TextStyle(fontSize: 18, color: disabled ? AppColors.textSecondary : AppColors.textPrimary, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
