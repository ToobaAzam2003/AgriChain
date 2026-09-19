import 'package:flutter/material.dart';

class AppColors {
  // Main brand colours
  static const Color primary = Color(0xFF1B5E3A);
  static const Color primaryDark = Color(0xFF0F3D2A);
  static const Color secondary = Color(0xFF5A9A62);

  // Creative natural accents
  static const Color accent = Color(0xFFD8A63C);
  static const Color sage = Color(0xFFA9C5A0);
  static const Color lightSage = Color(0xFFE4EFE1);

  // Backgrounds and surfaces
  static const Color background = Color(0xFFF7F4EA);
  static const Color surface = Color(0xFFFFFDF7);
  static const Color card = Color(0xFFFFFEFA);

  // Typography
  static const Color textPrimary = Color(0xFF17352A);
  static const Color textSecondary = Color(0xFF64736B);
  static const Color divider = Color(0xFFDDE5DC);

  // Status colours
  static const Color pending = Color(0xFFE59A2F);
  static const Color verified = Color(0xFF2E7D32);
  static const Color rejected = Color(0xFFC94A4A);
  static const Color information = Color(0xFF3977A8);

  // Reusable brand gradient
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primary, secondary],
  );

  // Softer background gradient
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF1F7ED), background],
  );
}
