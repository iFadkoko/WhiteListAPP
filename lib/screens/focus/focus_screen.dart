import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/focus_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/focus_timer_widget.dart';

class FocusScreen extends StatelessWidget {
  const FocusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final focusProvider = context.watch<FocusProvider>();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 16),

                // Header
                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Focus Mode',
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getStatusText(focusProvider),
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Timer
                FocusTimerWidget(
                  minutes: focusProvider.minutes,
                  seconds: focusProvider.seconds,
                  progress: focusProvider.progress,
                  isBreak: focusProvider.state == FocusState.breakTime,
                  isRunning: focusProvider.state == FocusState.running,
                ),

                const SizedBox(height: 40),

                // Duration picker (only when idle)
                if (focusProvider.state == FocusState.idle) ...[
                  Text(
                    'Session Duration',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: FocusProvider.presetDurations.map((duration) {
                      final isSelected =
                          focusProvider.selectedDuration == duration;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: InkWell(
                          onTap: () => focusProvider.setDuration(duration),
                          borderRadius: BorderRadius.circular(12),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : isDark
                                      ? AppColors.darkCard
                                      : AppColors.lightElevated,
                              borderRadius: BorderRadius.circular(12),
                              border: isSelected
                                  ? null
                                  : Border.all(
                                      color: isDark
                                          ? AppColors.darkElevated
                                          : Colors.grey.shade300,
                                    ),
                            ),
                            child: Center(
                              child: Text(
                                '${duration}m',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : isDark
                                          ? AppColors.darkTextPrimary
                                          : AppColors.lightTextPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 32),
                ],

                // Controls
                _buildControls(context, focusProvider),

                const SizedBox(height: 32),

                // Today's stats
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.lightCard,
                    borderRadius: BorderRadius.circular(16),
                    border: isDark
                        ? null
                        : Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        color: AppColors.warning,
                        size: 28,
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Today's Focus",
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${focusProvider.totalFocusMinutesToday} minutes',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        '${focusProvider.todaySessions.where((s) => s.completed).length} sessions',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                // Recent sessions
                if (focusProvider.todaySessions.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Sessions Today',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...focusProvider.todaySessions.take(5).map((session) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkCard
                            : AppColors.lightCard,
                        borderRadius: BorderRadius.circular(12),
                        border: isDark
                            ? null
                            : Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            session.completed
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            size: 18,
                            color: session.completed
                                ? AppColors.success
                                : AppColors.error,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${session.durationMinutes} min',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${session.startedAt.hour.toString().padLeft(2, '0')}:${session.startedAt.minute.toString().padLeft(2, '0')}',
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControls(BuildContext context, FocusProvider provider) {
    switch (provider.state) {
      case FocusState.idle:
        return _PrimaryButton(
          label: 'Start Focus',
          icon: Icons.play_arrow_rounded,
          onTap: () => provider.start(),
        );

      case FocusState.running:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _SecondaryButton(
              label: 'Reset',
              icon: Icons.stop_rounded,
              onTap: () => provider.reset(),
            ),
            const SizedBox(width: 16),
            _PrimaryButton(
              label: 'Pause',
              icon: Icons.pause_rounded,
              onTap: () => provider.pause(),
            ),
          ],
        );

      case FocusState.paused:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _SecondaryButton(
              label: 'Reset',
              icon: Icons.stop_rounded,
              onTap: () => provider.reset(),
            ),
            const SizedBox(width: 16),
            _PrimaryButton(
              label: 'Resume',
              icon: Icons.play_arrow_rounded,
              onTap: () => provider.resume(),
            ),
          ],
        );

      case FocusState.completed:
        return Column(
          children: [
            const Text(
              '🎉 Session Complete!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SecondaryButton(
                  label: 'Skip Break',
                  icon: Icons.skip_next_rounded,
                  onTap: () => provider.reset(),
                ),
                const SizedBox(width: 16),
                _PrimaryButton(
                  label: 'Take Break',
                  icon: Icons.coffee_rounded,
                  onTap: () => provider.startBreak(),
                  color: AppColors.focusBreak,
                ),
              ],
            ),
          ],
        );

      case FocusState.breakTime:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _PrimaryButton(
              label: 'End Break',
              icon: Icons.stop_rounded,
              onTap: () => provider.reset(),
            ),
          ],
        );
    }
  }

  String _getStatusText(FocusProvider provider) {
    switch (provider.state) {
      case FocusState.idle:
        return 'Ready to focus';
      case FocusState.running:
        return 'Stay focused...';
      case FocusState.paused:
        return 'Paused';
      case FocusState.breakTime:
        return 'Take a break ☕';
      case FocusState.completed:
        return 'Great job! 🎉';
    }
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  const _PrimaryButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final btnColor = color ?? AppColors.primary;
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 22),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: btnColor,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _SecondaryButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor:
            isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
        side: BorderSide(
          color: isDark ? AppColors.darkElevated : Colors.grey.shade300,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
