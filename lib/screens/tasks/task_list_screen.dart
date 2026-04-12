import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/event_provider.dart';
import '../../providers/task_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/task_card.dart';
import '../../widgets/empty_state.dart';
import '../calendar/event_detail_screen.dart';
import 'task_form_screen.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final eventProv = context.watch<EventProvider>();
    final taskProv = context.watch<TaskProvider>();

    // Group tasks by event
    final events = eventProv.allEvents;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tasks', style: Theme.of(context).textTheme.displayMedium),
                    const SizedBox(height: 4),
                    Text(
                      '${taskProv.allTasks.where((t) => !t.isCompleted).length} pending tasks',
                      style: TextStyle(fontSize: 14, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Events with their tasks
            Expanded(
              child: events.isEmpty
                  ? const EmptyStateWidget(
                      icon: Icons.event_note_rounded,
                      title: 'No events yet',
                      subtitle: 'Create events from the Calendar tab first',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 40),
                      itemCount: events.length,
                      itemBuilder: (context, index) {
                        final event = events[index];
                        final tasks = taskProv.tasksForEvent(event.id);
                        if (tasks.isEmpty) return const SizedBox.shrink();

                        final eventColor = _parseColor(event.color);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Event header
                            InkWell(
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(event: event))),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                                child: Row(
                                  children: [
                                    Container(width: 4, height: 18, decoration: BoxDecoration(color: eventColor, borderRadius: BorderRadius.circular(2))),
                                    const SizedBox(width: 10),
                                    Expanded(child: Text(event.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
                                    Text(
                                      '${tasks.where((t) => t.isCompleted).length}/${tasks.length}',
                                      style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextHint : AppColors.lightTextHint),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(Icons.chevron_right_rounded, size: 18, color: isDark ? AppColors.darkTextHint : AppColors.lightTextHint),
                                  ],
                                ),
                              ),
                            ),
                            // Tasks
                            ...tasks.map((task) => TaskCard(
                              task: task,
                              onToggle: () => taskProv.toggleComplete(task),
                              onDelete: () => taskProv.deleteTask(task.id),
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TaskFormScreen(eventId: event.id, task: task))),
                            )),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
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
