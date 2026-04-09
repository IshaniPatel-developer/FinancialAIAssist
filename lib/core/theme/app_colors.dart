import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Background
  static const Color bgDark = Color(0xFF0A0E1A);
  static const Color bgCard = Color(0xFF131927);
  static const Color bgCardLight = Color(0xFF1C2438);

  // Primary gradient
  static const Color primaryStart = Color(0xFF6C63FF);
  static const Color primaryEnd = Color(0xFF3ECFCF);

  // Accent
  static const Color accent = Color(0xFF6C63FF);
  static const Color accentTeal = Color(0xFF3ECFCF);
  static const Color accentAmber = Color(0xFFFFB547);
  static const Color accentRed = Color(0xFFFF6B6B);
  static const Color accentGreen = Color(0xFF4ECDC4);

  // Text
  static const Color textPrimary = Color(0xFFEEF2FF);
  static const Color textSecondary = Color(0xFF8A9BB0);
  static const Color textMuted = Color(0xFF4A5568);

  // Category colors
  static const Color food = Color(0xFFFF6B6B);
  static const Color transport = Color(0xFF4ECDC4);
  static const Color shopping = Color(0xFFFFBE0B);
  static const Color entertainment = Color(0xFF845EC2);
  static const Color health = Color(0xFF00C9A7);
  static const Color utilities = Color(0xFF4D9DE0);
  static const Color other = Color(0xFF8A9BB0);

  // Gradient presets
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryStart, primaryEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [bgCard, bgCardLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient glowGradient(Color color) => LinearGradient(
        colors: [color.withOpacity(0.8), color.withOpacity(0.3)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
}
