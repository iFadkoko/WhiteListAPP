import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Calendar day cell following Stitch's **No-Line Rule**: uses clean tonal
/// surface shifts (`#141417` regular, `#27272C` today, `#4D41DF` / `#6C63FF`
/// selected) without heavy outlines or translucent same-hue borders.
class CalendarDayCell extends StatelessWidget {
  final DateTime day;
  final bool isSelected;
  final bool isToday;
  final bool isOutside;
  final int taskCount;
  final bool hasCompletedAll;
  final List<Color>? eventColors;

  const CalendarDayCell({
    super.key,
    required this.day,
    this.isSelected = false,
    this.isToday = false,
    this.isOutside = false,
    this.taskCount = 0,
    this.hasCompletedAll = false,
    this.eventColors,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color bgColor;
    if (isSelected) {
      bgColor = AppColors.lightPrimary;
    } else if (isToday) {
      bgColor = isDark
          ? AppColors.darkSurfaceHighest
          : AppColors.lightSurfaceHighest;
    } else if (isOutside) {
      bgColor = Colors.transparent;
    } else {
      bgColor = isDark
          ? AppColors.darkSurfaceContainer
          : AppColors.lightSurfaceLowest;
    }

    final Color textColor;
    if (isSelected) {
      textColor = Colors.white;
    } else if (isOutside) {
      textColor = isDark
          ? AppColors.darkOutline.withValues(alpha: 0.5)
          : AppColors.lightOutline.withValues(alpha: 0.45);
    } else if (isToday) {
      textColor = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    } else {
      final hasEvents =
          taskCount > 0 || (eventColors != null && eventColors!.isNotEmpty);
      textColor = isDark
          ? (hasEvents ? AppColors.darkOnSurface : AppColors.darkOnSurfaceVariant)
          : (hasEvents ? AppColors.lightOnSurface : AppColors.lightOnSurfaceVariant);
    }

    final List<Color> dots;
    if (eventColors != null && eventColors!.isNotEmpty) {
      dots = eventColors!
          .take(3)
          .map((c) => isSelected ? Colors.white : c)
          .toList();
    } else if (taskCount > 0) {
      final count = taskCount > 3 ? 3 : taskCount;
      dots = List.generate(count, (index) {
        if (isSelected) {
          return index == 1 ? AppColors.accent : Colors.white;
        }
        return hasCompletedAll ? AppColors.success : AppColors.primary;
      });
    } else {
      dots = const [];
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Center(
            child: Text(
              '${day.day}',
              style: AppTheme.monoStyle(
                fontSize: 13.5,
                fontWeight: isSelected || isToday
                    ? FontWeight.w700
                    : (dots.isNotEmpty ? FontWeight.w600 : FontWeight.w500),
                color: textColor,
                letterSpacing: 0,
              ),
            ),
          ),
          if (dots.isNotEmpty)
            Positioned(
              bottom: 5,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < dots.length; i++)
                    Container(
                      width: 5,
                      height: 5,
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      decoration: BoxDecoration(
                        color: dots[i],
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
