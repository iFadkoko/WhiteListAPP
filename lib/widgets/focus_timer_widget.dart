import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class FocusTimerWidget extends StatelessWidget {
  final int minutes;
  final int seconds;
  final double progress;
  final bool isBreak;
  final bool isRunning;
  final double? focusProgress;
  final double? breakProgress;
  final double size;

  const FocusTimerWidget({
    super.key,
    required this.minutes,
    required this.seconds,
    required this.progress,
    this.isBreak = false,
    this.isRunning = false,
    this.focusProgress,
    this.breakProgress,
    this.size = 260,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scale = size / 280.0;
    final outerStroke = 12.0 * scale;
    final innerStroke = 8.0 * scale;
    final ringGap = 8.0 * scale;
    final innerCircleSize = size * (192.0 / 280.0);

    final activeColor = isBreak ? AppColors.focusBreak : AppColors.focusActive;
    final trackColor =
        isDark ? const Color(0xFF1D1D21) : const Color(0xFFE5EEFF);
    final innerBgColor =
        isDark ? const Color(0xFF141417) : const Color(0xFFFFFFFF);
    final digitColor =
        isDark ? const Color(0xFFF5F5F7) : const Color(0xFF0B1C30);
    final labelColor = isBreak
        ? (isDark ? AppColors.focusBreak : const Color(0xFFB45309))
        : (isDark ? const Color(0xFF8B85FF) : const Color(0xFF4D41DF));

    final effectiveFocusProgress =
        (focusProgress ?? (isBreak ? 1.0 : progress)).clamp(0.0, 1.0);
    final effectiveBreakProgress =
        (breakProgress ?? (isBreak ? progress : 1.0)).clamp(0.0, 1.0);

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: isBreak ? 1.0 : 0.0),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        builder: (context, modeT, child) {
          // Inactive mode ring dims smoothly to 50% opacity; active is 100%.
          final focusOpacity = 1.0 - (0.5 * modeT);
          final breakOpacity = 0.5 + (0.5 * modeT);

          return Stack(
            alignment: Alignment.center,
            children: [
              // Active running ambient glow
              if (isRunning)
                Container(
                  width: innerCircleSize * 0.96,
                  height: innerCircleSize * 0.96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: activeColor.withValues(
                          alpha: isDark ? 0.18 : 0.14,
                        ),
                        blurRadius: 36 * scale,
                        spreadRadius: 8 * scale,
                      ),
                    ],
                  ),
                ),

              // Dual concentric Focus & Break rings
              SizedBox(
                width: size,
                height: size,
                child: CustomPaint(
                  painter: _DualTimerRingPainter(
                    focusProgress: effectiveFocusProgress,
                    breakProgress: effectiveBreakProgress,
                    focusOpacity: focusOpacity,
                    breakOpacity: breakOpacity,
                    focusColor: AppColors.focusActive,
                    breakColor: AppColors.focusBreak,
                    trackColor: trackColor,
                    outerStrokeWidth: outerStroke,
                    innerStrokeWidth: innerStroke,
                    ringGap: ringGap,
                  ),
                ),
              ),

              child!,
            ],
          );
        },
        child: Container(
          width: innerCircleSize,
          height: innerCircleSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: innerBgColor,
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: const Color(0xFF0B1C30).withValues(alpha: 0.06),
                      blurRadius: 20 * scale,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                style: TextStyle(
                  fontSize: (52.0 * scale).clamp(28.0, 56.0),
                  fontWeight: FontWeight.w700,
                  color: digitColor,
                  letterSpacing: -1.0 * scale,
                  height: 1.08,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              SizedBox(height: 4 * scale),
              Text(
                isBreak ? 'BREAK' : 'FOCUS',
                style: TextStyle(
                  fontSize: (12.0 * scale).clamp(10.0, 13.0),
                  fontWeight: FontWeight.w600,
                  color: labelColor,
                  letterSpacing: 2.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DualTimerRingPainter extends CustomPainter {
  final double focusProgress;
  final double breakProgress;
  final double focusOpacity;
  final double breakOpacity;
  final Color focusColor;
  final Color breakColor;
  final Color trackColor;
  final double outerStrokeWidth;
  final double innerStrokeWidth;
  final double ringGap;

  _DualTimerRingPainter({
    required this.focusProgress,
    required this.breakProgress,
    required this.focusOpacity,
    required this.breakOpacity,
    required this.focusColor,
    required this.breakColor,
    required this.trackColor,
    required this.outerStrokeWidth,
    required this.innerStrokeWidth,
    required this.ringGap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = (size.width - outerStrokeWidth) / 2;
    final innerRadius = outerRadius -
        (outerStrokeWidth / 2) -
        ringGap -
        (innerStrokeWidth / 2);

    // Outer Focus Ring (Focus Mode = #6C63FF)
    _drawRing(
      canvas: canvas,
      center: center,
      radius: outerRadius,
      strokeWidth: outerStrokeWidth,
      progress: focusProgress,
      color: focusColor,
      opacity: focusOpacity,
    );

    // Inner Break Ring (Break Mode = #FFD966)
    if (innerRadius > innerStrokeWidth) {
      _drawRing(
        canvas: canvas,
        center: center,
        radius: innerRadius,
        strokeWidth: innerStrokeWidth,
        progress: breakProgress,
        color: breakColor,
        opacity: breakOpacity,
      );
    }
  }

  void _drawRing({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double strokeWidth,
    required double progress,
    required Color color,
    required double opacity,
  }) {
    // Base tonal track
    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    // Subtle standby hue on track so active/inactive ring identity is clear at 0%
    final standbyPaint = Paint()
      ..color = color.withValues(alpha: 0.16 * opacity)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, standbyPaint);

    if (progress > 0) {
      final activePaint = Paint()
        ..color = color.withValues(alpha: opacity)
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweep,
        false,
        activePaint,
      );

      // Soft tip glow when ring is active (100% opacity) and partial
      if (opacity > 0.75 && progress < 1.0) {
        final tipAngle = -math.pi / 2 + sweep;
        final tipOffset = Offset(
          center.dx + radius * math.cos(tipAngle),
          center.dy + radius * math.sin(tipAngle),
        );
        final glowPaint = Paint()
          ..color = color.withValues(alpha: 0.35 * opacity)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
        canvas.drawCircle(tipOffset, strokeWidth * 0.6, glowPaint);
      }
    } else {
      // Crisp 12-o'clock origin dot when ready at 0%
      final originDot = Offset(center.dx, center.dy - radius);
      final dotPaint = Paint()..color = color.withValues(alpha: opacity);
      canvas.drawCircle(originDot, strokeWidth / 2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DualTimerRingPainter oldDelegate) {
    return oldDelegate.focusProgress != focusProgress ||
        oldDelegate.breakProgress != breakProgress ||
        oldDelegate.focusOpacity != focusOpacity ||
        oldDelegate.breakOpacity != breakOpacity ||
        oldDelegate.focusColor != focusColor ||
        oldDelegate.breakColor != breakColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.outerStrokeWidth != outerStrokeWidth ||
        oldDelegate.innerStrokeWidth != innerStrokeWidth ||
        oldDelegate.ringGap != ringGap;
  }
}
