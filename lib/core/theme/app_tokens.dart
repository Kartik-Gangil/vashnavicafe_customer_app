import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFFFF6A00);
  static const secondary = Color(0xFF111827);
  static const textPrimary = Color(0xFF1F2937);
  static const textSecondary = Color(0xFF6B7280);
  static const background = Color(0xFFFFFFFF);
  static const screenBg = Color(0xFFF8F8FB);
  static const primaryTint = Color(0xFFFFF1E6);
  static const coinBg = Color(0xFFFFF7E6);
  static const coinGold = Color(0xFFF59E0B);
  static const border = Color(0xFFE5E7EB);
  static const surface = Color(0xFFF9FAFB);
  static const success = Color(0xFF16A34A);
  static const successTint = Color(0xFFECFDF5);
  static const danger = Color(0xFFDC2626);
  static const dangerTint = Color(0xFFFEF2F2);
  static const warning = Color(0xFFF59E0B);
  static const overlay = Color(0x80111827);
}

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class AppRadius {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const full = 999.0;
}

abstract final class AppTypography {
  static const double h1 = 24;
  static const double h2 = 20;
  static const double h3 = 16;
  static const double body = 14;
  static const double caption = 12;
  static const double price = 16;
  static const double min = 12;
}
