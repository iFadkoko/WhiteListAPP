import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/task_model.dart';
import '../../providers/event_provider.dart';
import '../../providers/task_provider.dart';
import 'companion_manager.dart';
import 'companion_overlay.dart';

Color priorityColor(TaskPriority p) => switch (p) {
      TaskPriority.high => CompColors.high,
      TaskPriority.medium => CompColors.medium,
      TaskPriority.low => CompColors.low,
    };

String priorityLabel(TaskPriority p) => switch (p) {
      TaskPriority.high => 'High',
      TaskPriority.medium => 'Medium',
      TaskPriority.low => 'Low',
    };

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Tasks belonging to today's events or created today.
List<TaskModel> todaysTasks(TaskProvider tp, EventProvider ep) {
  final now = DateTime.now();
  final ids = ep.eventsForDay(now).map((e) => e.id).toSet();
  return tp.allTasks
      .where((t) => ids.contains(t.eventId) || _sameDay(t.createdAt, now))
      .toList();
}

class TaskCompanionCard extends StatefulWidget {
  final CompanionWrap wrap;
  final VoidCallback onExpand;
  const TaskCompanionCard(
      {super.key, required this.wrap, required this.onExpand});

  @override
  State<TaskCompanionCard> createState() => _TaskCompanionCardState();
}

class _TaskCompanionCardState extends State<TaskCompanionCard> {
  bool _stack = true;
  int _rotation = 0;
  Offset _drag = Offset.zero;

  void _endSwipe(TaskProvider tp, TaskModel top) {
    final d = _drag;
    setState(() => _drag = Offset.zero);
    if (d.dx < -80) {
      tp.deleteTask(top.id);
    } else if (d.dy < -80) {
      tp.toggleComplete(top);
    } else if (d.dx > 80) {
      setState(() => _rotation++); // pending: send to back of stack
    }
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<TaskProvider>();
    final ep = context.watch<EventProvider>();
    final tasks = todaysTasks(tp, ep);
    final done = tasks.where((t) => t.isCompleted).length;
    final pending = tasks.where((t) => !t.isCompleted).toList();
    final progress = tasks.isEmpty ? 0.0 : done / tasks.length;

    return widget.wrap(
      title: "Today's Tasks",
      icon: Icons.task_alt,
      badge: '$done/${tasks.length}',
      badgeDot: CompColors.low,
      onExpand: widget.onExpand,
      body: SizedBox(
        height: 330,
        child: Column(children: [
          Row(children: [
            _modeBtn('Stack', Icons.layers_outlined, true),
            const SizedBox(width: 6),
            _modeBtn('List', Icons.view_list_outlined, false),
          ]),
          const SizedBox(height: 10),
          Expanded(
              child: tasks.isEmpty
                  ? Center(
                      child: Text('Nothing due today. Add a task to begin.',
                          textAlign: TextAlign.center,
                          style: compBody(12,
                              color: CompColors.onSurfaceVariant)))
                  : _stack
                      ? _buildStack(tp, pending)
                      : _buildList(tp, tasks)),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: CompColors.surfaceHigh,
                color: CompColors.low),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: CompButton(
                label: 'Full Tasks',
                icon: Icons.arrow_forward,
                color: CompColors.surfaceHigh,
                textColor: CompColors.onSurface,
                onTap: widget.onExpand),
          ),
        ]),
      ),
    );
  }

  Widget _modeBtn(String label, IconData icon, bool stack) {
    final active = _stack == stack;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _stack = stack),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
              color: active ? CompColors.onSurface : CompColors.surfaceHigh,
              borderRadius: BorderRadius.circular(10)),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon,
                size: 14,
                color: active ? CompColors.black : CompColors.onSurface),
            const SizedBox(width: 6),
            Text(label,
                style: compBody(12,
                    color: active ? CompColors.black : CompColors.onSurface,
                    weight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }

  Widget _cardBody(TaskModel t) {
    final c = priorityColor(t.priority);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration:
          BoxDecoration(color: c, borderRadius: BorderRadius.circular(16)),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            CompPill(label: priorityLabel(t.priority), dot: c),
            const SizedBox(height: 10),
            Text(t.title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: compHeadline(16, color: CompColors.black).copyWith(
                    decoration:
                        t.isCompleted ? TextDecoration.lineThrough : null)),
            if (t.description != null && t.description!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(t.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: compBody(12, color: CompColors.black)),
            ],
          ]),
    );
  }

  Widget _buildStack(TaskProvider tp, List<TaskModel> pending) {
    if (pending.isEmpty) {
      return Center(
          child: Text('All done for today ✓',
              style: compBody(13, color: CompColors.onSurfaceVariant)));
    }
    final n = pending.length;
    final ordered = [for (var i = 0; i < n; i++) pending[(i + _rotation) % n]];
    final visible = ordered.take(3).toList();
    final top = visible.first;
    return Column(children: [
      Expanded(
        child: Stack(alignment: Alignment.topCenter, children: [
          for (var i = visible.length - 1; i >= 1; i--)
            Positioned(
              top: 10.0 * i,
              left: 8.0 * i,
              right: 8.0 * i,
              child: Opacity(opacity: 1 - 0.25 * i, child: _cardBody(visible[i])),
            ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: GestureDetector(
              onPanUpdate: (d) => setState(() => _drag += d.delta),
              onPanEnd: (_) => _endSwipe(tp, top),
              child: Transform.translate(
                offset: _drag,
                child: _cardBody(top),
              ),
            ),
          ),
        ]),
      ),
      Text('← Delete   ↑ Done   → Later',
          style: compBody(10, color: CompColors.onSurfaceVariant)),
    ]);
  }

  Widget _buildList(TaskProvider tp, List<TaskModel> tasks) {
    return ListView.separated(
      itemCount: tasks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final t = tasks[i];
        return Dismissible(
          key: ValueKey(t.id),
          background: Container(
              color: CompColors.low,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 16),
              child: const Icon(Icons.undo, color: CompColors.black)),
          secondaryBackground: Container(
              color: CompColors.high,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 16),
              child: const Icon(Icons.delete, color: CompColors.black)),
          confirmDismiss: (dir) async {
            if (dir == DismissDirection.endToStart) {
              tp.deleteTask(t.id);
              return true;
            }
            if (t.isCompleted) tp.toggleComplete(t);
            return false;
          },
          child: Row(children: [
            Expanded(child: _cardBody(t)),
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: InkResponse(
                onTap: () => tp.toggleComplete(t),
                child: Icon(
                    t.isCompleted
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: t.isCompleted
                        ? CompColors.low
                        : CompColors.onSurfaceVariant),
              ),
            ),
          ]),
        );
      },
    );
  }
}
