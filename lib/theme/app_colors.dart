import 'package:flutter/material.dart';

class AppColors {
  // Brand
  static const Color primary = Color(0xFF1A1A2E);
  static const Color primaryLight = Color(0xFF16213E);
  static const Color accent = Color(0xFFE94560);
  static const Color accentLight = Color(0xFFFF6B8A);

  // Backgrounds
  static const Color backgroundLight = Color(0xFFF8F7F5);
  static const Color backgroundDark = Color(0xFF0F0F1A);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1C1C2E);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF252538);

  // Text
  static const Color textPrimaryLight = Color(0xFF1A1A2E);
  static const Color textPrimaryDark = Color(0xFFF5F5F7);
  static const Color textSecondaryLight = Color(0xFF6B6B80);
  static const Color textSecondaryDark = Color(0xFFA0A0B4);
  static const Color textTertiaryLight = Color(0xFFB0B0C0);
  static const Color textTertiaryDark = Color(0xFF6B6B80);

  // Status
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFF9F0A);
  static const Color error = Color(0xFFFF3B30);
  static const Color info = Color(0xFF0A84FF);

  // Clothing category colors
  static const Color topColor = Color(0xFFFF9A9E);
  static const Color bottomColor = Color(0xFF84FAB0);
  static const Color outerwearColor = Color(0xFFA1C4FD);
  static const Color shoesColor = Color(0xFFFCCF31);
  static const Color accessoryColor = Color(0xFFF093FB);

  // Outfit score colors
  static const Color excellentScore = Color(0xFF34C759);
  static const Color goodScore = Color(0xFF30D158);
  static const Color averageScore = Color(0xFFFF9F0A);
  static const Color poorScore = Color(0xFFFF6B6B);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE94560), Color(0xFFFF6B8A)],
  );

  static const LinearGradient warmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFC4A1A), Color(0xFFF7B733)],
  );

  static const LinearGradient coolGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4776E6), Color(0xFF8E54E9)],
  );
}
