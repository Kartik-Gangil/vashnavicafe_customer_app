import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

void showAppSnackBar(BuildContext context, {required String message, bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message, style: const TextStyle(fontSize: 14, color: Colors.white)),
      backgroundColor: error ? AppColors.danger : AppColors.primary,
      duration: const Duration(seconds: 3),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
