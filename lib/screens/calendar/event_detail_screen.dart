import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
      if (!mounted) return;
      context.read<TaskProvider>().loadTasksForEvent(widget.event.id);
    });
  }

  Future<void> _edit() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => EventFormScreen(event: widget.event)));
    if (mounted) {
      // Refresh event data
      context.read<EventProvider>().loadAllEvents();
    }
  }

  void _addTask() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => TaskFormScreen(eventId: widget.event.id)));
  }

  @override
  Widget build(BuildContext context) {
    final t = EventTones.of(context);
    final taskProv = context.watch<TaskProvider>();
    final eventColor = EventTones.parse(widget.event.color);
    final tasks = taskProv.eventTasks;

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 600;
            final pad = isDesktop ? 32.0 : 20.0;
            // Task cards carry their own 16px horizontal margin.
            final listPad = pad - 16;

            return Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 896),
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(listPad, isDesktop ? 32 : 20, listPad, 40),
                  itemCount: tasks.isEmpty ? 3 : tasks.length + 2,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTopBar(t, isDesktop),
                            SizedBox(height: isDesktop ? 28 : 20),
                            isDesktop ? _buildDesktopHeader(t, eventColor) : _buildMobileHeader(t, eventColor),
                            SizedBox(height: isDesktop ? 28 : 24),
                            _buildTasksHeader(t, taskProv, isDesktop),
                            const SizedBox(height: 8),
                          ],
                        ),
                      );
                    }
                    if (tasks.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.only(top: 24),
                        child: EmptyStateWidget(
                          icon: Icons.checklist_rounded,
                          title: 'No tasks yet',
                          subtitle: 'Tap Add Task to link tasks to this event',
                        ),
                      );
                    }
                    final taskIndex = index - 1;
                    if (taskIndex >= tasks.length) return const SizedBox.shrink();
                    final task = tasks[taskIndex];
                    return TaskCard(
                      task: task,
                      onToggle: () => taskProv.toggleComplete(task),
                      onDelete: () => taskProv.deleteTask(task.id),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => TaskFormScreen(eventId: widget.event.id, task: task)),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopBar(EventTones t, bool isDesktop) {
    final back = isDesktop
        ? InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.arrow_back_rounded, size: 18, color: t.variant),
                  const SizedBox(width: 8),
                  Text('Back to Calendar', style: t.body(14, color: t.variant)),
                ],
              ),
            ),
          )
        : EventIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Back', onTap: () => Navigator.pop(context));

    return Row(
      children: [
        back,
        const Spacer(),
        EventIconButton(icon: Icons.edit_rounded, tooltip: 'Edit event', onTap: _edit),
        const SizedBox(width: 8),
        EventIconButton(icon: Icons.delete_outline_rounded, tooltip: 'Delete event', onTap: () => _confirmDelete(context)),
      ],
    );
  }

  /// Desktop: full solid event-colored header with black text and a square
  /// black indicator (Stitch `desktop-event-detail`).
  Widget _buildDesktopHeader(EventTones t, Color eventColor) {
    final desc = widget.event.description;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: eventColor, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 8),
              Text(
                DateFormat('EEEE, d MMMM yyyy').format(widget.event.date),
                style: GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black, letterSpacing: 0.2),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.event.title,
            style: GoogleFonts.spaceGrotesk(fontSize: 36, fontWeight: FontWeight.w700, color: Colors.black, letterSpacing: -1, height: 1.15),
          ),
          if (desc != null && desc.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(desc, style: GoogleFonts.inter(fontSize: 14, color: Colors.black, height: 1.4)),
          ],
        ],
      ),
    );
  }

  /// Mobile: tonal card with a vertical event-colored pill (Stitch `mobile-event-detail`).
  Widget _buildMobileHeader(EventTones t, Color eventColor) {
    final desc = widget.event.description;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: t.low, borderRadius: BorderRadius.circular(24)),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 6, decoration: BoxDecoration(color: eventColor, borderRadius: BorderRadius.circular(3))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(DateFormat('EEE, d MMM yyyy').format(widget.event.date), style: t.mono(12)),
                  const SizedBox(height: 2),
                  Text(widget.event.title, style: t.headline(22, weight: FontWeight.w600)),
                  if (desc != null && desc.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(desc, style: t.body(12, color: t.variant, weight: FontWeight.w500)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTasksHeader(EventTones t, TaskProvider taskProv, bool isDesktop) {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  'Linked Tasks (${taskProv.eventTasks.length})',
                  overflow: TextOverflow.ellipsis,
                  style: t.headline(isDesktop ? 18 : 15, weight: FontWeight.w600, spacing: -0.2),
                ),
              ),
              const SizedBox(width: 10),
              Text('${taskProv.completedCount}/${taskProv.eventTasks.length} done', style: t.mono(12)),
            ],
          ),
        ),
        Material(
          color: t.container,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: _addTask,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_rounded, size: 16, color: t.onSurface),
                  const SizedBox(width: 6),
                  Text('Add Task', style: t.label(color: t.onSurface)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context) {
    final t = EventTones.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: t.container,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Delete Event', style: t.headline(18, weight: FontWeight.w600)),
        content: Text('This will also delete all tasks in this event. Continue?', style: t.body(14, color: t.variant)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: t.body(14, weight: FontWeight.w600, color: t.variant)),
          ),
          TextButton(
            style: TextButton.styleFrom(
              backgroundColor: AppColors.error,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              context.read<EventProvider>().deleteEvent(widget.event.id);
              Navigator.pop(ctx); // close dialog
              Navigator.pop(context); // go back
            },
            child: Text('Delete', style: t.body(14, weight: FontWeight.w600, color: Colors.black)),
          ),
        ],
      ),
    );
  }
}
