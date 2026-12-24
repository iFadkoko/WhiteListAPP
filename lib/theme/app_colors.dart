import 'package:flutter/material.dart';

/// WhiteList — Pure Obsidian & Luminous Design System color tokens.
///
/// Preserves all legacy [AppColors] static constants as backwards-compatible
/// aliases while exposing the full Stitch tonal surface & event swatch palette.
class AppColors {
  AppColors._();

  // ---------------------------------------------------------------------------
  // Brand & Accents
  // ---------------------------------------------------------------------------
  static const Color brand = Color(0xFF6C63FF); // Electric Violet
  static const Color brandSoft = Color(0xFF8B85FF);
  static const Color accent = Color(0xFFFFD966); // Warm Gold

  // Backwards-compatible brand aliases
  static const Color primary = brand;
  static const Color primaryLight = brandSoft;
  static const Color primaryDark = Color(0xFF4D41DF);
  static const Color accentLight = Color(0xFFFFF0B5);
  static const Color accentDark = Color(0xFFE6B800);

  // ---------------------------------------------------------------------------
  // Semantic Status Colors
  // ---------------------------------------------------------------------------
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFFACC15);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Priority Colors (aligned with semantic tokens)
  static const Color priorityHigh = error; // #EF4444
  static const Color priorityMedium = warning; // #FACC15
  static const Color priorityLow = success; // #22C55E

  // ---------------------------------------------------------------------------
  // Event Swatch Palette (8 Stitch event colors)
  // ---------------------------------------------------------------------------
  static const Color eventViolet = Color(0xFF6C63FF);
  static const Color eventCoral = Color(0xFFFF6B6B);
  static const Color eventTeal = Color(0xFF00D9A6);
  static const Color eventAmber = Color(0xFFFFB74D);
  static const Color eventAzure = Color(0xFF448AFF);
  static const Color eventMagenta = Color(0xFFE040FB);
  static const Color eventCrimson = Color(0xFFFF5252);
  static const Color eventMint = Color(0xFF69F0AE);

  static const List<Color> eventPalette = [
    eventViolet,
    eventCoral,
    eventTeal,
    eventAmber,
    eventAzure,
    eventMagenta,
    eventCrimson,
    eventMint,
  ];

  static const List<String> eventPaletteHex = [
    '#6C63FF',
    '#FF6B6B',
    '#00D9A6',
    '#FFB74D',
    '#448AFF',
    '#E040FB',
    '#FF5252',
    '#69F0AE',
  ];

  // ---------------------------------------------------------------------------
  // Dark Mode — Pure Obsidian Tonal Surfaces (Default)
  // ---------------------------------------------------------------------------
  static const Color darkPrimary = Color(0xFFFFFFFF);
  static const Color darkOnPrimary = Color(0xFF000000);
  static const Color darkPrimaryContainer = Color(0xFF6C63FF);
  static const Color darkOnPrimaryContainer = Color(0xFF0D0D0D);
  static const Color darkSecondary = Color(0xFFA1A1AA);
  static const Color darkOnSecondary = Color(0xFF000000);
  static const Color darkSecondaryContainer = Color(0xFF1D1D21);
  static const Color darkOnSecondaryContainer = Color(0xFFF5F5F7);

  static const Color darkBackground = Color(0xFF000000);
  static const Color darkSurfaceLowest = Color(0xFF000000);
  static const Color darkSurfaceLow = Color(0xFF0D0D0F);
  static const Color darkSurfaceContainer = Color(0xFF141417);
  static const Color darkSurfaceHigh = Color(0xFF1D1D21);
  static const Color darkSurfaceHighest = Color(0xFF27272C);

  static const Color darkOnSurface = Color(0xFFF5F5F7);
  static const Color darkOnSurfaceVariant = Color(0xFFA1A1AA);
  static const Color darkOutline = Color(0xFF71717A);
  static const Color darkOutlineVariant = Color(0xFF27272A);

  // Backwards-compatible Dark aliases
  static const Color darkBg = darkBackground; // #000000
  static const Color darkSurface = darkSurfaceLow; // #0D0D0F
  static const Color darkCard = darkSurfaceContainer; // #141417
  static const Color darkElevated = darkSurfaceHigh; // #1D1D21
  static const Color darkTextPrimary = darkOnSurface; // #F5F5F7
  static const Color darkTextSecondary = darkOnSurfaceVariant; // #A1A1AA
  static const Color darkTextHint = darkOutline; // #71717A

  // ---------------------------------------------------------------------------
  // Light Mode — Luminous Tonal Surfaces
  // ---------------------------------------------------------------------------
  static const Color lightPrimary = Color(0xFF4D41DF);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFF6C63FF);
  static const Color lightOnPrimaryContainer = Color(0xFF0D0D0D);
  static const Color lightSecondary = Color(0xFF0B1C30);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightSecondaryContainer = Color(0xFFE5EEFF);
  static const Color lightOnSecondaryContainer = Color(0xFF0B1C30);

  static const Color lightBackground = Color(0xFFF8F9FF);
  static const Color lightSurfaceLowest = Color(0xFFFFFFFF);
  static const Color lightSurfaceLow = Color(0xFFEFF4FF);
  static const Color lightSurfaceContainer = Color(0xFFE5EEFF);
  static const Color lightSurfaceHigh = Color(0xFFDCE8FF);
  static const Color lightSurfaceHighest = Color(0xFFD3E4FE);

  static const Color lightOnSurface = Color(0xFF0B1C30);
  static const Color lightOnSurfaceVariant = Color(0xFF475569);
  static const Color lightOutline = Color(0xFF64748B);
  static const Color lightOutlineVariant = Color(0xFFCBD5E1);

  // Backwards-compatible Light aliases
  static const Color lightBg = lightBackground; // #F8F9FF
  static const Color lightSurface = lightSurfaceLowest; // #FFFFFF
  static const Color lightCard = lightSurfaceLowest; // #FFFFFF
  static const Color lightElevated = lightSurfaceLow; // #EFF4FF
  static const Color lightTextPrimary = lightOnSurface; // #0B1C30
  static const Color lightTextSecondary = lightOnSurfaceVariant; // #475569
  static const Color lightTextHint = lightOutline; // #64748B

  // ---------------------------------------------------------------------------
  // Focus Mode
  // ---------------------------------------------------------------------------
  static const Color focusActive = brand; // #6C63FF
  static const Color focusBreak = accent; // #FFD966
  static const Color focusRing = brand; // #6C63FF

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Safely parses a hex color string (e.g. `#6C63FF` or `6C63FF`) into a [Color].
  static Color parseHex(String hex, {Color fallback = primary}) {
    final cleaned = hex.trim().replaceFirst('#', '');
    if (cleaned.length == 6) {
      final value = int.tryParse('FF$cleaned', radix: 16);
      if (value != null) return Color(value);
    } else if (cleaned.length == 8) {
      final value = int.tryParse(cleaned, radix: 16);
      if (value != null) return Color(value);
    }
    return fallback;
  }
}
