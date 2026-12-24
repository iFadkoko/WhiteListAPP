import 'package:flutter/material.dart';
import '../models/task_model.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback? onTap;
  final VoidCallback? onToggle;
  final VoidCallback? onDelete;
  final EdgeInsetsGeometry? margin;
  final bool embeddedInEventGroup;
  final bool showDismissible;

  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.onToggle,
    this.onDelete,
    this.margin,
    this.embeddedInEventGroup = false,
    this.showDismissible = true,
  });

  // Stitch Pure Obsidian & Luminous tokens
  static const Color _brandPrimary = Color(0xFF4D41DF);
  static const Color _priorityHigh = Color(0xFFEF4444);
  static const Color _priorityMedium = Color(0xFFFACC15);
  static const Color _priorityLow = Color(0xFF22C55E);

  static const Color _darkSurfaceLow = Color(0xFF0D0D0F);
  static const Color _darkSurfaceContainer = Color(0xFF141417);
  static const Color _darkSurfaceHighest = Color(0xFF27272C);
  static const Color _darkOnSurface = Color(0xFFF5F5F7);
  static const Color _darkOnSurfaceVariant = Color(0xFFA1A1AA);

  static const Color _lightSurfaceLowest = Color(0xFFFFFFFF);
  static const Color _lightSurfaceLow = Color(0xFFEFF4FF);
  static const Color _lightSurfaceContainer = Color(0xFFE5EEFF);
  static const Color _lightSurfaceHighest = Color(0xFFD3E4FE);
  static const Color _lightOnSurface = Color(0xFF0B1C30);
  static const Color _lightOnSurfaceVariant = Color(0xFF475569);

  Color get _priorityColor {
    switch (task.priority) {
      case TaskPriority.high:
        return _priorityHigh;
      case TaskPriority.medium:
        return _priorityMedium;
      case TaskPriority.low:
        return _priorityLow;
    }
  }

  String get _priorityLabel {
    switch (task.priority) {
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }

  @override
  Widget build(BuildContext context) {
    final useDarkTonal =
        embeddedInEventGroup || Theme.of(context).brightness == Brightness.dark;

    final rowBg = useDarkTonal
        ? (task.isCompleted ? _darkSurfaceLow : _darkSurfaceContainer)
        : (task.isCompleted ? _lightSurfaceLow : _lightSurfaceContainer);

    final titleColor = useDarkTonal
        ? (task.isCompleted ? _darkOnSurfaceVariant : _darkOnSurface)
        : (task.isCompleted ? _lightOnSurfaceVariant : _lightOnSurface);

    final descColor = useDarkTonal
        ? _darkOnSurfaceVariant
        : _lightOnSurfaceVariant;

    final uncheckedFill = useDarkTonal
        ? _darkSurfaceHighest
        : _lightSurfaceHighest;

    final pillBg = useDarkTonal ? _darkSurfaceHighest : _lightSurfaceLowest;
    final pillText = useDarkTonal ? _darkOnSurface : _lightOnSurface;

    final effectiveMargin =
        margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 6);

    final cardContent = Container(
      margin: effectiveMargin,
      decoration: BoxDecoration(
        color: rowBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tonal No-Line Checkbox
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onToggle,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 1, right: 14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      curve: Curves.easeOut,
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: task.isCompleted ? _brandPrimary : uncheckedFill,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: task.isCompleted
                          ? const Icon(
                              Icons.check_rounded,
                              size: 15,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                ),

                // Title, Description & Neutral Tonal Priority Pill
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              task.title,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: const [
                                  'Segoe UI',
                                  'Roboto',
                                  'sans-serif',
                                ],
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                height: 1.35,
                                letterSpacing: -0.1,
                                color: titleColor,
                                decoration: task.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                decorationColor: descColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Neutral tonal pill + colored priority dot (No Same-Hue Opacity)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: pillBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: _priorityColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _priorityLabel,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontFamilyFallback: const [
                                      'Segoe UI',
                                      'Roboto',
                                      'sans-serif',
                                    ],
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                    color: pillText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (task.description != null &&
                          task.description!.trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          task.description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: const [
                              'Segoe UI',
                              'Roboto',
                              'sans-serif',
                            ],
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            height: 1.4,
                            color: descColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!showDismissible || onDelete == null) {
      return cardContent;
    }

    return Dismissible(
      key: ValueKey('task_card_${task.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete?.call(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        margin: effectiveMargin,
        decoration: BoxDecoration(
          color: _priorityHigh,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Delete',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
                color: Colors.black,
              ),
            ),
            SizedBox(width: 6),
            Icon(Icons.delete_outline_rounded, color: Colors.black, size: 20),
          ],
        ),
      ),
      child: cardContent,
    );
  }
}
