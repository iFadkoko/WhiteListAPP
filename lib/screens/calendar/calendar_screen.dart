import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../providers/calendar_provider.dart';
import '../../providers/event_provider.dart';
import '../../providers/task_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/calendar_day_cell.dart';
import '../../widgets/empty_state.dart';
import 'event_form_screen.dart';
import 'event_detail_screen.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) => const _CalendarContent();
}

class _CalendarContent extends StatelessWidget {
  const _CalendarContent();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final calProv = context.watch<CalendarProvider>();
    final eventProv = context.watch<EventProvider>();
    final taskProv = context.watch<TaskProvider>();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Calendar', style: Theme.of(context).textTheme.displayMedium),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('MMMM yyyy').format(calProv.focusedDay),
                        style: TextStyle(fontSize: 14, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                      ),
                    ],
                  ),
                  const Spacer(),
                  _ActionButton(
                    icon: Icons.today_rounded,
                    onTap: () {
                      calProv.goToToday();
                      eventProv.selectDate(DateTime.now());
                    },
                  ),
                  const SizedBox(width: 8),
                  _ActionButton(
                    icon: calProv.calendarFormat == CalendarFormat.month ? Icons.view_week_rounded : Icons.calendar_month_rounded,
                    onTap: () => calProv.toggleCalendarFormat(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Calendar widget
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                borderRadius: BorderRadius.circular(20),
                border: isDark ? null : Border.all(color: Colors.grey.shade200),
              ),
              child: TableCalendar(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: calProv.focusedDay,
                selectedDayPredicate: (day) => isSameDay(calProv.selectedDay, day),
                calendarFormat: calProv.calendarFormat,
                startingDayOfWeek: StartingDayOfWeek.monday,
                onDaySelected: (selected, focused) {
                  calProv.selectDay(selected, focused);
                  eventProv.selectDate(selected);
                },
                onPageChanged: (focused) => calProv.setFocusedDay(focused),
                onFormatChanged: (format) => calProv.setCalendarFormat(format),
                headerVisible: false,
                daysOfWeekHeight: 40,
                rowHeight: 52,
                calendarBuilders: CalendarBuilders(
                  defaultBuilder: (ctx, day, focused) => _buildDayCell(ctx, day, eventProv, isSelected: false, isToday: false, isOutside: false),
                  selectedBuilder: (ctx, day, focused) => _buildDayCell(ctx, day, eventProv, isSelected: true, isToday: false, isOutside: false),
                  todayBuilder: (ctx, day, focused) => _buildDayCell(ctx, day, eventProv, isSelected: false, isToday: true, isOutside: false),
                  outsideBuilder: (ctx, day, focused) => _buildDayCell(ctx, day, eventProv, isSelected: false, isToday: false, isOutside: true),
                  dowBuilder: (ctx, day) {
                    final text = DateFormat.E().format(day).substring(0, 2);
                    return Center(
                      child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? AppColors.darkTextHint : AppColors.lightTextHint)),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Selected date header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(width: 4, height: 20, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 10),
                  Text(_formatSelectedDate(calProv.selectedDay), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Text('${eventProv.selectedDateEvents.length} events', style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Event list
            Expanded(
              child: eventProv.selectedDateEvents.isEmpty
                  ? const EmptyStateWidget(
                      icon: Icons.event_available_rounded,
                      title: 'No events for this day',
                      subtitle: 'Tap + to add a new event',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 80),
                      itemCount: eventProv.selectedDateEvents.length,
                      itemBuilder: (context, index) {
                        final event = eventProv.selectedDateEvents[index];
                        final taskCount = taskProv.taskCountForEvent(event.id);
                        final completedCount = taskProv.completedCountForEvent(event.id);

                        return _EventCard(
                          event: event,
                          taskCount: taskCount,
                          completedCount: completedCount,
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(event: event))),
                          onDelete: () => eventProv.deleteEvent(event.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'calendar_fab',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EventFormScreen(initialDate: calProv.selectedDay)),
        ),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }

  Widget _buildDayCell(BuildContext context, DateTime day, EventProvider eventProv, {required bool isSelected, required bool isToday, required bool isOutside}) {
    final events = eventProv.eventsForDay(day);
    return CalendarDayCell(day: day, isSelected: isSelected, isToday: isToday, isOutside: isOutside, taskCount: events.length, hasCompletedAll: false);
  }

  String _formatSelectedDate(DateTime date) {
    final now = DateTime.now();
    if (isSameDay(date, now)) return 'Today';
    if (isSameDay(date, now.add(const Duration(days: 1)))) return 'Tomorrow';
    if (isSameDay(date, now.subtract(const Duration(days: 1)))) return 'Yesterday';
    return DateFormat('EEEE, d MMM').format(date);
  }
}

class _EventCard extends StatelessWidget {
  final dynamic event;
  final int taskCount;
  final int completedCount;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _EventCard({required this.event, required this.taskCount, required this.completedCount, required this.onTap, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color eventColor = _parseColor(event.color);

    return Dismissible(
      key: Key(event.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.delete_outline, color: AppColors.error),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(16),
          border: isDark ? null : Border.all(color: Colors.grey.shade200),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(width: 4, height: 44, decoration: BoxDecoration(color: eventColor, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(event.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        if (event.description != null && event.description!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(event.description!, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                          ),
                        const SizedBox(height: 6),
                        Text('$completedCount/$taskCount tasks', style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextHint : AppColors.lightTextHint)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: isDark ? AppColors.darkTextHint : AppColors.lightTextHint),
                ],
              ),
            ),
          ),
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

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _ActionButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? AppColors.darkCard : AppColors.lightElevated,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(width: 42, height: 42, child: Icon(icon, size: 20)),
      ),
    );
  }
}
