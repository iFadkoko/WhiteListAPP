import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/event_model.dart';
import '../../providers/task_provider.dart';
import '../../providers/event_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/task_card.dart';
import '../../widgets/empty_state.dart';
import '../tasks/task_form_screen.dart';
import 'event_form_screen.dart';

class EventDetailScreen extends StatefulWidget {
  final EventModel event;

  const EventDetailScreen({super.key, required this.event});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Load tasks for this event
    Future.microtask(() {
      context.read<TaskProvider>().loadTasksForEvent(widget.event.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final taskProv = context.watch<TaskProvider>();
    final eventColor = _parseColor(widget.event.color);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded, size: 20),
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => EventFormScreen(event: widget.event)));
              if (mounted) {
                // Refresh event data
                context.read<EventProvider>().loadAllEvents();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, size: 20),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Event info header
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [eventColor.withValues(alpha: 0.2), eventColor.withValues(alpha: 0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: eventColor.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(width: 4, height: 24, decoration: BoxDecoration(color: eventColor, borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 12),
                    Expanded(child: Text(widget.event.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
                  ],
                ),
                if (widget.event.description != null && widget.event.description!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(widget.event.description!, style: TextStyle(fontSize: 14, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 14, color: isDark ? AppColors.darkTextHint : AppColors.lightTextHint),
                    const SizedBox(width: 6),
                    Text(DateFormat('EEEE, d MMMM yyyy').format(widget.event.date), style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextHint : AppColors.lightTextHint)),
                  ],
                ),
              ],
            ),
          ),

          // Task header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Text('Tasks', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const Spacer(),
                Text(
                  '${taskProv.completedCount}/${taskProv.eventTasks.length}',
                  style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Task list
          Expanded(
            child: taskProv.eventTasks.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.checklist_rounded,
                    title: 'No tasks yet',
                    subtitle: 'Tap + to add tasks to this event',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: taskProv.eventTasks.length,
                    itemBuilder: (context, index) {
                      final task = taskProv.eventTasks[index];
                      return TaskCard(
                        task: task,
                        onToggle: () => taskProv.toggleComplete(task),
                        onDelete: () => taskProv.deleteTask(task.id),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TaskFormScreen(eventId: widget.event.id, task: task))),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'event_detail_fab',
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TaskFormScreen(eventId: widget.event.id))),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Event'),
        content: const Text('This will also delete all tasks in this event. Continue?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              context.read<EventProvider>().deleteEvent(widget.event.id);
              Navigator.pop(ctx); // close dialog
              Navigator.pop(context); // go back
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppColors.primary;
    }
  }
}
