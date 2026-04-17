// ─────────────────────────────────────────────
// lib/core/constants/app_colors.dart
// ─────────────────────────────────────────────
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary palette
  static const Color primary = Color(0xFF4F46E5);       // Indigo
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color primaryDark = Color(0xFF3730A3);

  // Secondary palette
  static const Color secondary = Color(0xFF10B981);     // Emerald
  static const Color secondaryLight = Color(0xFF6EE7B7);
  static const Color secondaryDark = Color(0xFF059669);

  // Background
  static const Color background = Color(0xFF0F172A);    // Slate-900
  static const Color surface = Color(0xFF1E293B);       // Slate-800
  static const Color surfaceLight = Color(0xFF334155);  // Slate-700
  static const Color card = Color(0xFF1E293B);

  // Text
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textHint = Color(0xFF64748B);

  // Feedback
  static const Color success = Color(0xFF22C55E);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // Level colors
  static const Color level1 = Color(0xFF6366F1);   // Violet
  static const Color level2 = Color(0xFF10B981);   // Emerald
  static const Color level3 = Color(0xFFF59E0B);   // Amber
  static const Color level4 = Color(0xFFEF4444);   // Red
  static const Color level5 = Color(0xFFEC4899);   // Pink

  // Quiz
  static const Color correct = Color(0xFF22C55E);
  static const Color incorrect = Color(0xFFEF4444);
  static const Color selected = Color(0xFF4F46E5);
  static const Color unselected = Color(0xFF334155);

  // Locked / Unlocked
  static const Color locked = Color(0xFF475569);
  static const Color unlocked = Color(0xFF4F46E5);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static Color levelColor(int level) {
    switch (level) {
      case 1: return level1;
      case 2: return level2;
      case 3: return level3;
      case 4: return level4;
      case 5: return level5;
      default: return primary;
    }
  }
}
