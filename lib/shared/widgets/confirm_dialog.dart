import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import 'app_button.dart';

class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({super.key, required this.title, required this.message, this.destructive = false, this.onConfirm, this.onCancel});
  final String title;
  final String message;
  final bool destructive;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      title: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      content: Text(message, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
      actions: [
        AppButton(text: 'Cancel', onPressed: onCancel ?? () => Navigator.of(context).pop(), variant: AppButtonVariant.outline, fullWidth: false),
        const SizedBox(width: 12),
        AppButton(text: destructive ? 'Confirm' : 'OK', onPressed: onConfirm ?? () => Navigator.of(context).pop(), variant: AppButtonVariant.primary, fullWidth: false),
      ],
    );
  }
}
