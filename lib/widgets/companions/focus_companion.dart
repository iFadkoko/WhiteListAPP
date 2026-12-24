import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/focus_provider.dart';
import '../../providers/task_provider.dart';
import 'companion_manager.dart';
import 'companion_overlay.dart';

class FocusCompanionCard extends StatelessWidget {
  final CompanionWrap wrap;
  final VoidCallback onExpand;
  const FocusCompanionCard(
      {super.key, required this.wrap, required this.onExpand});

  @override
  Widget build(BuildContext context) {
    final f = context.watch<FocusProvider>();
    final tasks = context.watch<TaskProvider>().allTasks;
    final next = tasks.where((t) => !t.isCompleted).toList();

    final isBreak = f.state == FocusState.breakTime;
    final ringColor = isBreak ? CompColors.accent : CompColors.brand;
    final running = f.state == FocusState.running;
    final paused = f.state == FocusState.paused;

    final label = switch (f.state) {
      FocusState.idle => 'Ready',
      FocusState.running => 'Focusing',
      FocusState.paused => 'Paused',
      FocusState.breakTime => 'Break',
      FocusState.completed => 'Session complete',
    };
    final session = isBreak
        ? 'Take a breather'
        : (next.isNotEmpty ? next.first.title : 'Deep Focus session');

    final mm = f.minutes.toString().padLeft(2, '0');
    final ss = f.seconds.toString().padLeft(2, '0');

    return wrap(
      title: 'Focus',
      icon: Icons.timer_outlined,
      badge: label,
      badgeDot: ringColor,
      onExpand: onExpand,
      body: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
          width: 160,
          height: 160,
          child: Stack(alignment: Alignment.center, children: [
            CustomPaint(
                size: const Size(160, 160),
                painter: _RingPainter(
                    progress: f.state == FocusState.idle ? 0 : f.progress,
                    color: ringColor)),
            Column(mainAxisSize: MainAxisSize.min, children: [
              Text('$mm:$ss', style: compHeadline(36)),
              Text(isBreak ? 'BREAK' : 'FOCUS',
                  style: compBody(10,
                      color: CompColors.onSurfaceVariant,
                      weight: FontWeight.w600)),
            ]),
          ]),
        ),
        const SizedBox(height: 12),
        Text(session,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: compBody(13, weight: FontWeight.w600)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            flex: 3,
            child: CompButton(
              icon: running
                  ? Icons.pause
                  : Icons.play_arrow,
              label: running
                  ? 'Pause'
                  : paused
                      ? 'Resume'
                      : isBreak
                          ? 'Skip'
                          : 'Start',
              onTap: () {
                if (running) {
                  f.pause();
                } else if (paused) {
                  f.resume();
                } else if (isBreak) {
                  f.reset();
                } else {
                  if (f.state == FocusState.completed) f.reset();
                  f.start();
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: CompButton(
              icon: Icons.coffee_outlined,
              label: '5m Break',
              color: CompColors.surfaceHigh,
              textColor: CompColors.onSurface,
              onTap: isBreak ? null : f.startBreak,
            ),
          ),
        ]),
      ]),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  _RingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const w = 10.0;
    final rect = Offset.zero & size;
    final r = Rect.fromCircle(center: rect.center, radius: size.width / 2 - w);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..color = CompColors.surfaceHigh;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(r, 0, math.pi * 2, false, track);
    if (progress > 0) {
      canvas.drawArc(r, -math.pi / 2, math.pi * 2 * progress.clamp(0.0, 1.0),
          false, arc);
    }
  }

  @override
  bool shouldRepaint(_RingPainter o) =>
      o.progress != progress || o.color != color;
}
