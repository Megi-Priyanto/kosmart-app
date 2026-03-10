import 'package:flutter/material.dart';

class AppColors {
  // Primary - Amber (sama persis dari web: #f59e0b)
  static const Color primary = Color(0xFFF59E0B);
  static const Color primaryDark = Color(0xFFD97706);
  static const Color primaryLight = Color(0xFFFEF3C7);
  static const Color primarySurface = Color(0xFFFFFBEB);

  // Background (Light - sesuai request user)
  static const Color background = Color(0xFFF8FAFC);    // web: #f8fafc
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);

  // Text (dari web: #0f172a, #64748b, #94a3b8)
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textTertiary = Color(0xFF94A3B8);
  static const Color textHint = Color(0xFFCBD5E1);

  // Border (dari web: rgba(15,23,42,0.08))
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderLight = Color(0xFFF1F5F9);

  // Status
  static const Color success = Color(0xFF16A34A);
  static const Color successSurface = Color(0xFFF0FDF4);
  static const Color successBorder = Color(0xFF86EFAC);

  static const Color error = Color(0xFFDC2626);
  static const Color errorSurface = Color(0xFFFEF2F2);
  static const Color errorBorder = Color(0xFFFCA5A5);

  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSurface = Color(0xFFFFFBEB);

  static const Color info = Color(0xFF3B82F6);
  static const Color infoSurface = Color(0xFFEFF6FF);

  // Nav Bar
  static const Color navBackground = Color(0xFFFFFFFF);
  static const Color navBorder = Color(0xFFE2E8F0);
  static const Color navActive = Color(0xFFF59E0B);
  static const Color navInactive = Color(0xFF94A3B8);

  // Card shadow
  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: const Color(0xFF0F172A).withOpacity(0.06),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> navShadow = [
    BoxShadow(
      color: const Color(0xFF0F172A).withOpacity(0.08),
      blurRadius: 16,
      offset: const Offset(0, -4),
    ),
  ];
}