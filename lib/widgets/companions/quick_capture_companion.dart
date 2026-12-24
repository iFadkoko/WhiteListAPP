import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/task_model.dart';
import '../../providers/event_provider.dart';
import '../../providers/task_provider.dart';
import 'companion_manager.dart';
import 'companion_overlay.dart';
import 'task_companion.dart' show priorityColor, priorityLabel;

class QuickCaptureCompanionCard extends StatefulWidget {
  final CompanionWrap wrap;
  const QuickCaptureCompanionCard({super.key, required this.wrap});

  @override
  State<QuickCaptureCompanionCard> createState() => _QuickCaptureState();
}

class _QuickCaptureState extends State<QuickCaptureCompanionCard> {
  final _ctrl = TextEditingController();
  String? _eventId;
  TaskPriority _priority = TaskPriority.medium;
  bool _tomorrow = false;
  String? _last;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _add(String fallbackEventId) async {
    final title = _ctrl.text.trim();
    if (title.isEmpty) return;
    final tp = context.read<TaskProvider>();
    await tp.createTask(
      eventId: _eventId ?? fallbackEventId,
      title: title,
      description: _tomorrow ? 'Due tomorrow' : null,
      priority: _priority,
    );
    if (!mounted) return;
    setState(() {
      _last = title;
      _ctrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ep = context.watch<EventProvider>();
    final events = ep.allEvents;
    final fallback = events.isNotEmpty ? events.first.id : '';
    final selected = _eventId ?? fallback;

    return widget.wrap(
      title: 'Quick Capture',
      icon: Icons.bolt,
      body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                  color: CompColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(12)),
              child: TextField(
                controller: _ctrl,
                style: compBody(13),
                cursorColor: CompColors.brand,
                onSubmitted: (_) => _add(fallback),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'What needs doing?',
                  hintStyle:
                      compBody(13, color: CompColors.onSurfaceVariant),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _label('EVENT GROUP'),
            Wrap(spacing: 6, runSpacing: 6, children: [
              if (events.isEmpty)
                const CompPill(
                    label: 'General', dot: CompColors.brand, active: true,
                    activeColor: CompColors.brand)
              else
                for (final e in events.take(8))
                  CompPill(
                    label: e.title,
                    dot: CompColors.fromHex(e.color),
                    active: selected == e.id,
                    activeColor: CompColors.fromHex(e.color),
                    onTap: () => setState(() => _eventId = e.id),
                  ),
            ]),
            const SizedBox(height: 12),
            _label('PRIORITY'),
            Row(children: [
              for (final p in TaskPriority.values.reversed)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: CompPill(
                    label: priorityLabel(p),
                    dot: priorityColor(p),
                    active: _priority == p,
                    activeColor: priorityColor(p),
                    onTap: () => setState(() => _priority = p),
                  ),
                ),
            ]),
            const SizedBox(height: 12),
            _label('DUE'),
            Row(children: [
              CompPill(
                  label: 'Today',
                  active: !_tomorrow,
                  activeColor: CompColors.onSurface,
                  onTap: () => setState(() => _tomorrow = false)),
              const SizedBox(width: 6),
              CompPill(
                  label: 'Tomorrow',
                  active: _tomorrow,
                  activeColor: CompColors.onSurface,
                  onTap: () => setState(() => _tomorrow = true)),
            ]),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: CompButton(
                  label: 'Add Task',
                  icon: Icons.add,
                  onTap: () => _add(fallback)),
            ),
            if (_last != null) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: CompColors.surface,
                    borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  const Icon(Icons.check_circle,
                      size: 14, color: CompColors.low),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text('Added: $_last',
                          overflow: TextOverflow.ellipsis,
                          style: compBody(12))),
                ]),
              ),
            ],
          ]),
    );
  }

  Widget _label(String s) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(s,
            style: compBody(10,
                color: CompColors.onSurfaceVariant, weight: FontWeight.w700)),
      );
}
