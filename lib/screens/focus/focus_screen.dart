import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/focus_session_model.dart';
import '../../providers/focus_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/focus_timer_widget.dart';

class FocusScreen extends StatelessWidget {
  const FocusScreen({super.key});

  static const double _desktopBreakpoint = 600;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final focusProvider = context.watch<FocusProvider>();
    final palette = _FocusPalette.of(isDark);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= _desktopBreakpoint;
            if (isDesktop) {
              return _buildDesktopLayout(
                context,
                focusProvider,
                palette,
                constraints.maxWidth,
              );
            }
            return _buildMobileLayout(context, focusProvider, palette);
          },
        ),
      ),
    );
  }

  // ── Desktop Layout (>= 600px) ──────────────────────────────────────

  Widget _buildDesktopLayout(
    BuildContext context,
    FocusProvider provider,
    _FocusPalette palette,
    double availableWidth,
  ) {
    final isBreak = provider.state == FocusState.breakTime;
    final isRunning = provider.state == FocusState.running;
    final completedSessions =
        provider.todaySessions.where((s) => s.completed).toList();
    final timerSize = availableWidth >= 840 ? 280.0 : 236.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            'Focus Mode',
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w700,
              letterSpacing: -1.0,
              height: 1.15,
              color: palette.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _getDesktopSubtitle(provider),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: palette.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 28),

          // Two-column workspace (8:4 ratio)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: Timer Stage
              Expanded(
                flex: 7,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 32,
                  ),
                  decoration: BoxDecoration(
                    color: palette.surfaceLow,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ModeSwitcher(
                        isBreak: isBreak,
                        focusMinutes: provider.selectedDuration,
                        breakMinutes: provider.breakDuration,
                        compact: false,
                        palette: palette,
                        onSelectFocus: () {
                          if (isBreak) provider.reset();
                        },
                        onSelectBreak: () {
                          if (!isBreak) provider.startBreak();
                        },
                      ),
                      const SizedBox(height: 28),
                      FocusTimerWidget(
                        minutes: provider.minutes,
                        seconds: provider.seconds,
                        progress: provider.progress,
                        isBreak: isBreak,
                        isRunning: isRunning,
                        focusProgress: isBreak ? 1.0 : provider.progress,
                        breakProgress: isBreak ? provider.progress : 1.0,
                        size: timerSize,
                      ),
                      const SizedBox(height: 28),
                      if (provider.state == FocusState.idle) ...[
                        _DurationPresets(
                          selectedDuration: provider.selectedDuration,
                          onSelected: provider.setDuration,
                          palette: palette,
                          compact: false,
                        ),
                        const SizedBox(height: 24),
                      ],
                      _buildControls(
                        context,
                        provider,
                        palette,
                        isDesktop: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 24),

              // Right: Summary + Today's Sessions Rail
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _TodaySummaryCard(
                      totalMinutes: provider.totalFocusMinutesToday,
                      completedCount: completedSessions.length,
                      palette: palette,
                    ),
                    const SizedBox(height: 20),
                    _SessionsTodayCard(
                      sessions: provider.todaySessions,
                      palette: palette,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Mobile Layout (< 600px) ────────────────────────────────────────

  Widget _buildMobileLayout(
    BuildContext context,
    FocusProvider provider,
    _FocusPalette palette,
  ) {
    final isBreak = provider.state == FocusState.breakTime;
    final isRunning = provider.state == FocusState.running;
    final completedCount =
        provider.todaySessions.where((s) => s.completed).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Header + neutral tonal session pill (no same-hue opacity badge)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Focus Mode',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.75,
                        height: 1.2,
                        color: palette.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_formatDuration(provider.totalFocusMinutesToday)} focused today · ${_getStatusText(provider)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: palette.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: palette.surfaceHigh,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$completedCount ${completedCount == 1 ? 'session' : 'sessions'}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: palette.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Mode Switcher
          _ModeSwitcher(
            isBreak: isBreak,
            focusMinutes: provider.selectedDuration,
            breakMinutes: provider.breakDuration,
            compact: true,
            palette: palette,
            onSelectFocus: () {
              if (isBreak) provider.reset();
            },
            onSelectBreak: () {
              if (!isBreak) provider.startBreak();
            },
          ),
          const SizedBox(height: 22),

          // Dual-Ring Timer
          FocusTimerWidget(
            minutes: provider.minutes,
            seconds: provider.seconds,
            progress: provider.progress,
            isBreak: isBreak,
            isRunning: isRunning,
            focusProgress: isBreak ? 1.0 : provider.progress,
            breakProgress: isBreak ? provider.progress : 1.0,
            size: 220,
          ),
          const SizedBox(height: 22),

          // Duration Presets (idle only)
          if (provider.state == FocusState.idle) ...[
            _DurationPresets(
              selectedDuration: provider.selectedDuration,
              onSelected: provider.setDuration,
              palette: palette,
              compact: true,
            ),
            const SizedBox(height: 20),
          ],

          // Controls
          _buildControls(
            context,
            provider,
            palette,
            isDesktop: false,
          ),
          const SizedBox(height: 24),

          // Today's Focus summary card
          _TodaySummaryCard(
            totalMinutes: provider.totalFocusMinutesToday,
            completedCount: completedCount,
            palette: palette,
          ),
          const SizedBox(height: 16),

          // Sessions Today list
          _SessionsTodayCard(
            sessions: provider.todaySessions,
            palette: palette,
          ),
        ],
      ),
    );
  }

  // ── Controls ───────────────────────────────────────────────────────

  Widget _buildControls(
    BuildContext context,
    FocusProvider provider,
    _FocusPalette palette, {
    required bool isDesktop,
  }) {
    switch (provider.state) {
      case FocusState.idle:
        final startBtn = _ActionButton(
          label: 'Start Focus',
          icon: Icons.play_arrow_rounded,
          backgroundColor: palette.actionPrimary,
          foregroundColor: Colors.white,
          expanded: !isDesktop,
          onTap: provider.start,
        );
        if (!isDesktop) return startBtn;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _IconSquareButton(
              icon: Icons.restart_alt_rounded,
              tooltip: 'Reset timer',
              palette: palette,
              onTap: provider.reset,
            ),
            const SizedBox(width: 12),
            startBtn,
          ],
        );

      case FocusState.running:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              flex: isDesktop ? 0 : 1,
              child: _ActionButton(
                label: 'Reset',
                icon: Icons.stop_rounded,
                backgroundColor: palette.surfaceContainer,
                foregroundColor: palette.onSurface,
                onTap: provider.reset,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: isDesktop ? 0 : 2,
              child: _ActionButton(
                label: 'Pause',
                icon: Icons.pause_rounded,
                backgroundColor: palette.actionPrimary,
                foregroundColor: Colors.white,
                onTap: provider.pause,
              ),
            ),
          ],
        );

      case FocusState.paused:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              flex: isDesktop ? 0 : 1,
              child: _ActionButton(
                label: 'Reset',
                icon: Icons.stop_rounded,
                backgroundColor: palette.surfaceContainer,
                foregroundColor: palette.onSurface,
                onTap: provider.reset,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: isDesktop ? 0 : 2,
              child: _ActionButton(
                label: 'Resume',
                icon: Icons.play_arrow_rounded,
                backgroundColor: palette.actionPrimary,
                foregroundColor: Colors.white,
                onTap: provider.resume,
              ),
            ),
          ],
        );

      case FocusState.completed:
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: palette.surfaceHigh,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF22C55E),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Session Complete!',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: palette.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  flex: isDesktop ? 0 : 1,
                  child: _ActionButton(
                    label: 'Skip Break',
                    icon: Icons.skip_next_rounded,
                    backgroundColor: palette.surfaceContainer,
                    foregroundColor: palette.onSurface,
                    onTap: provider.reset,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: isDesktop ? 0 : 2,
                  child: _ActionButton(
                    label: 'Take Break',
                    icon: Icons.coffee_rounded,
                    backgroundColor: AppColors.focusBreak,
                    foregroundColor: Colors.black,
                    onTap: provider.startBreak,
                  ),
                ),
              ],
            ),
          ],
        );

      case FocusState.breakTime:
        return _ActionButton(
          label: 'End Break',
          icon: Icons.stop_rounded,
          backgroundColor: AppColors.focusBreak,
          foregroundColor: Colors.black,
          expanded: !isDesktop,
          onTap: provider.reset,
        );
    }
  }

  String _getDesktopSubtitle(FocusProvider provider) {
    switch (provider.state) {
      case FocusState.idle:
        return 'Deep work Pomodoro timer with 5-minute restorative breaks.';
      case FocusState.running:
        return 'Stay focused — ${provider.selectedDuration}m deep work session in progress.';
      case FocusState.paused:
        return 'Session paused — resume when you are ready.';
      case FocusState.breakTime:
        return 'Take a restorative 5-minute break.';
      case FocusState.completed:
        return 'Great job! Take a 5-minute break or start another session.';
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
        return 'Take a break';
      case FocusState.completed:
        return 'Great job!';
    }
  }
}

// ── Mode Switcher ────────────────────────────────────────────────────

class _ModeSwitcher extends StatelessWidget {
  final bool isBreak;
  final int focusMinutes;
  final int breakMinutes;
  final bool compact;
  final _FocusPalette palette;
  final VoidCallback onSelectFocus;
  final VoidCallback onSelectBreak;

  const _ModeSwitcher({
    required this.isBreak,
    required this.focusMinutes,
    required this.breakMinutes,
    required this.compact,
    required this.palette,
    required this.onSelectFocus,
    required this.onSelectBreak,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ModeTab(
            label: compact ? 'Focus (${focusMinutes}m)' : 'Focus',
            icon: compact ? null : Icons.timer_outlined,
            isSelected: !isBreak,
            selectedBg: palette.actionPrimary,
            selectedFg: Colors.white,
            unselectedFg: palette.onSurfaceVariant,
            compact: compact,
            onTap: onSelectFocus,
          ),
          const SizedBox(width: 4),
          _ModeTab(
            label: compact ? 'Break (${breakMinutes}m)' : '${breakMinutes}m Break',
            icon: compact ? null : Icons.coffee_rounded,
            iconColor: isBreak ? Colors.black : AppColors.focusBreak,
            isSelected: isBreak,
            selectedBg: AppColors.focusBreak,
            selectedFg: Colors.black,
            unselectedFg: palette.onSurfaceVariant,
            compact: compact,
            onTap: onSelectBreak,
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? iconColor;
  final bool isSelected;
  final Color selectedBg;
  final Color selectedFg;
  final Color unselectedFg;
  final bool compact;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.icon,
    this.iconColor,
    required this.isSelected,
    required this.selectedBg,
    required this.selectedFg,
    required this.unselectedFg,
    required this.compact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = isSelected ? selectedFg : unselectedFg;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 14 : 16,
            vertical: compact ? 7 : 8,
          ),
          decoration: BoxDecoration(
            color: isSelected ? selectedBg : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: iconColor ?? fg),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Duration Presets ─────────────────────────────────────────────────

class _DurationPresets extends StatelessWidget {
  final int selectedDuration;
  final ValueChanged<int> onSelected;
  final _FocusPalette palette;
  final bool compact;

  const _DurationPresets({
    required this.selectedDuration,
    required this.onSelected,
    required this.palette,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: compact ? 6 : 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: FocusProvider.presetDurations.map((duration) {
        final isSelected = selectedDuration == duration;
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onSelected(duration),
            borderRadius: BorderRadius.circular(999),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOut,
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 13 : 16,
                vertical: compact ? 7 : 8,
              ),
              decoration: BoxDecoration(
                color:
                    isSelected ? palette.actionPrimary : palette.surfaceContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${duration}m',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : palette.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Today's Summary & Sessions Cards ─────────────────────────────────

class _TodaySummaryCard extends StatelessWidget {
  final int totalMinutes;
  final int completedCount;
  final _FocusPalette palette;

  const _TodaySummaryCard({
    required this.totalMinutes,
    required this.completedCount,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.surfaceLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Today's Focus",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: palette.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDuration(totalMinutes),
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: palette.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$completedCount ${completedCount == 1 ? 'session' : 'sessions'} completed',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: palette.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: palette.surfaceHigh,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.bolt_rounded,
              color: AppColors.primary,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionsTodayCard extends StatelessWidget {
  final List<FocusSessionModel> sessions;
  final _FocusPalette palette;

  const _SessionsTodayCard({
    required this.sessions,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final visibleSessions = sessions.take(5).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.surfaceLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Sessions Today',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                  color: palette.onSurface,
                ),
              ),
              const Spacer(),
              if (sessions.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: palette.surfaceHigh,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${sessions.length}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: palette.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (visibleSessions.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.surfaceContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'No focus sessions yet today. Start a timer to log your deep work.',
                style: TextStyle(
                  fontSize: 13,
                  color: palette.onSurfaceVariant,
                ),
              ),
            )
          else
            ...visibleSessions.asMap().entries.map((entry) {
              final index = entry.key;
              final session = entry.value;
              final startStr = _formatClock(session.startedAt);
              final timeText = session.endedAt != null
                  ? '$startStr – ${_formatClock(session.endedAt!)}'
                  : startStr;

              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == visibleSessions.length - 1 ? 0 : 10,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: palette.surfaceContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        session.completed
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        size: 18,
                        color: session.completed
                            ? const Color(0xFF22C55E)
                            : const Color(0xFFEF4444),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              session.completed
                                  ? 'Focus Session'
                                  : 'Interrupted Session',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: palette.onSurface,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              timeText,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: palette.onSurfaceVariant,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${session.durationMinutes}m',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: palette.onSurface,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

// ── Shared Action Buttons ────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback onTap;
  final bool expanded;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onTap,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final button = ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 20, color: foregroundColor),
      label: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
          color: foregroundColor,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );

    if (expanded) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}

class _IconSquareButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final _FocusPalette palette;
  final VoidCallback onTap;

  const _IconSquareButton({
    required this.icon,
    required this.tooltip,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: palette.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: 46,
            height: 46,
            child: Icon(
              icon,
              size: 20,
              color: palette.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Helpers & Tonal Palette ──────────────────────────────────────────

String _formatDuration(int totalMinutes) {
  if (totalMinutes >= 60) {
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    return mins == 0 ? '${hours}h' : '${hours}h ${mins}m';
  }
  return '$totalMinutes min';
}

String _formatClock(DateTime dt) {
  final h = dt.hour.toString().padLeft(2, '0');
  final m = dt.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

class _FocusPalette {
  final Color background;
  final Color surfaceLow;
  final Color surfaceContainer;
  final Color surfaceHigh;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color actionPrimary;

  const _FocusPalette({
    required this.background,
    required this.surfaceLow,
    required this.surfaceContainer,
    required this.surfaceHigh,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.actionPrimary,
  });

  factory _FocusPalette.of(bool isDark) {
    if (isDark) {
      return const _FocusPalette(
        background: Color(0xFF000000),
        surfaceLow: Color(0xFF0D0D0F),
        surfaceContainer: Color(0xFF141417),
        surfaceHigh: Color(0xFF1D1D21),
        onSurface: Color(0xFFF5F5F7),
        onSurfaceVariant: Color(0xFFA1A1AA),
        actionPrimary: Color(0xFF4D41DF),
      );
    }
    return const _FocusPalette(
      background: Color(0xFFF8F9FF),
      surfaceLow: Color(0xFFEFF4FF),
      surfaceContainer: Color(0xFFE5EEFF),
      surfaceHigh: Color(0xFFDCE8FF),
      onSurface: Color(0xFF0B1C30),
      onSurfaceVariant: Color(0xFF475569),
      actionPrimary: Color(0xFF4D41DF),
    );
  }
}
