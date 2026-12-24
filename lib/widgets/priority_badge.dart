import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Priority indicator following Stitch's strict **No Same-Hue Opacity Badges**
/// rule:
/// - Default: neutral tonal pill (`#27272C` dark / `#E5EEFF` light, or `#000000`
///   when [onColoredSurface] is true) with a colored indicator dot and neutral
///   high-contrast text.
/// - [solid]: full solid priority fill (`#EF4444` / `#FACC15` / `#22C55E`) with
///   high-contrast `#000000` text.
/// - [small]: compact `8x8` colored dot.
class PriorityBadge extends StatelessWidget {
  final TaskPriority priority;
  final bool small;
  final bool solid;
  final bool onColoredSurface;
  final bool compactLabel;

  const PriorityBadge({
    super.key,
    required this.priority,
    this.small = false,
    this.solid = false,
    this.onColoredSurface = false,
    this.compactLabel = false,
  });

  Color get _color {
    switch (priority) {
      case TaskPriority.high:
        return AppColors.priorityHigh;
      case TaskPriority.medium:
        return AppColors.priorityMedium;
      case TaskPriority.low:
        return AppColors.priorityLow;
    }
  }

  String get _label {
    switch (priority) {
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return compactLabel ? 'Med' : 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (small) {
      return Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: _color,
          shape: BoxShape.circle,
        ),
      );
    }

    if (solid) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: _color,
          borderRadius: BorderRadius.circular(9999),
        ),
        child: Text(
          _label,
          style: AppTheme.bodyStyle(
            color: Colors.black,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color pillBg;
    final Color textColor;

    if (onColoredSurface) {
      pillBg = AppColors.darkBackground;
      textColor = AppColors.darkOnSurface;
    } else if (isDark) {
      pillBg = AppColors.darkSurfaceHighest;
      textColor = AppColors.darkOnSurface;
    } else {
      pillBg = AppColors.lightSurfaceContainer;
      textColor = AppColors.lightOnSurface;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: pillBg,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: _color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            _label,
            style: AppTheme.bodyStyle(
              color: textColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
