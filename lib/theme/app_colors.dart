import 'package:flutter/material.dart';

class AppColors {
  // Primary palette (unchanged)
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryLight = Color(0xFF9D97FF);
  static const Color primaryDark = Color(0xFF4A42D4);

  // Accent - updated to yellow
  static const Color accent = Color(0xFFFFD966);       // warm yellow
  static const Color accentLight = Color(0xFFFFF0B5);  // light yellow
  static const Color accentDark = Color(0xFFE6B800);   // darker gold

  // Background - Dark (subtle variations)
  static const Color darkBg = Color(0xFF000000);        // pure black
  static const Color darkSurface = Color(0xFF0A0A0A);   // very dark
  static const Color darkCard = Color(0xFF111111);      // slightly lighter
  static const Color darkElevated = Color(0xFF1A1A1A);  // elevated elements

  // Background - Light (unchanged)
  static const Color lightBg = Color(0xFFF5F5FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightElevated = Color(0xFFF0F0F8);

  // Text - Dark theme (high contrast)
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFEEEEEE);
  static const Color darkTextHint = Color(0xFFCCCCCC);

  // Text - Light theme (unchanged)
  static const Color lightTextPrimary = Color(0xFF1A1A2E);
  static const Color lightTextSecondary = Color(0xFF6B6B8D);
  static const Color lightTextHint = Color(0xFF9999AA);

  // Priority colors (unchanged)
  static const Color priorityHigh = Color(0xFFFF6B6B);
  static const Color priorityMedium = Color(0xFFFFB74D);
  static const Color priorityLow = Color(0xFF69F0AE);

  // Status (unchanged)
  static const Color success = Color(0xFF00E676);
  static const Color warning = Color(0xFFFFB74D);
  static const Color error = Color(0xFFFF5252);
  static const Color info = Color(0xFF448AFF);

  // Focus mode - updated focusBreak to match new accent
  static const Color focusActive = Color(0xFF6C63FF);   // primary remains purple
  static const Color focusBreak = Color(0xFFFFD966);   // now uses yellow accent
  static const Color focusRing = Color(0xFF6C63FF);    // unchanged
}