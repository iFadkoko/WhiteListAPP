import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../models/event_model.dart';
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

  void _newEvent(BuildContext context, DateTime day) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => EventFormScreen(initialDate: day)));
  }

  @override
  Widget build(BuildContext context) {
    final t = EventTones.of(context);
    final calProv = context.watch<CalendarProvider>();
    final eventProv = context.watch<EventProvider>();
    final taskProv = context.watch<TaskProvider>();

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 600;
            final wide = constraints.maxWidth >= 900;

            final grid = _buildGrid(context, t, calProv, eventProv, isDesktop);
            final agenda = _buildAgenda(context, t, calProv, eventProv, taskProv, isDesktop);

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(isDesktop ? 32 : 20, isDesktop ? 32 : 20, isDesktop ? 32 : 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  isDesktop ? _desktopHeader(context, t, calProv, eventProv) : _mobileHeader(context, t, calProv, eventProv),
                  SizedBox(height: isDesktop ? 28 : 20),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 8, child: grid),
                        const SizedBox(width: 24),
                        Expanded(flex: 4, child: agenda),
                      ],
                    )
                  else ...[
                    grid,
                    const SizedBox(height: 24),
                    agenda,
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ───────────────────────── Headers ─────────────────────────

  Widget _desktopHeader(BuildContext context, EventTones t, CalendarProvider calProv, EventProvider eventProv) {
    void shiftMonth(int delta) {
      final f = calProv.focusedDay;
      calProv.setFocusedDay(DateTime(f.year, f.month + delta, 1));
    }

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('MMMM yyyy').format(calProv.focusedDay),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.headline(36, spacing: -1),
              ),
              const SizedBox(height: 4),
              Text(
                'Schedule color-coded events and inspect linked tasks.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: t.body(14, color: t.variant),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        EventIconButton(icon: Icons.chevron_left_rounded, tooltip: 'Previous month', onTap: () => shiftMonth(-1)),
        const SizedBox(width: 8),
        Material(
          color: t.container,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: () {
              calProv.goToToday();
              eventProv.selectDate(DateTime.now());
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text('Today', style: t.label(color: t.onSurface)),
            ),
          ),
        ),
        const SizedBox(width: 8),
        EventIconButton(icon: Icons.chevron_right_rounded, tooltip: 'Next month', onTap: () => shiftMonth(1)),
        const SizedBox(width: 16),
        EventPrimaryButton(label: 'New Event', icon: Icons.add_rounded, onTap: () => _newEvent(context, calProv.selectedDay)),
      ],
    );
  }

  Widget _mobileHeader(BuildContext context, EventTones t, CalendarProvider calProv, EventProvider eventProv) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Calendar', style: t.headline(30, spacing: -0.75)),
              const SizedBox(height: 2),
              Text(
                '${DateFormat('MMMM yyyy').format(calProv.focusedDay)} · ${eventProv.selectedDateEvents.length} events',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.mono(12),
              ),
            ],
          ),
        ),
        EventIconButton(
          icon: Icons.today_rounded,
          tooltip: 'Today',
          onTap: () {
            calProv.goToToday();
            eventProv.selectDate(DateTime.now());
          },
        ),
        const SizedBox(width: 8),
        EventIconButton(
          icon: calProv.calendarFormat == CalendarFormat.month ? Icons.view_week_rounded : Icons.calendar_month_rounded,
          tooltip: 'Toggle week / month',
          onTap: () => calProv.toggleCalendarFormat(),
        ),
        const SizedBox(width: 8),
        Tooltip(
          message: 'New event',
          child: Material(
            color: EventTones.action,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _newEvent(context, calProv.selectedDay),
              child: const SizedBox(width: 40, height: 40, child: Icon(Icons.add_rounded, size: 22, color: EventTones.onAction)),
            ),
          ),
        ),
      ],
    );
  }

  // ───────────────────────── Month grid ─────────────────────────

  Widget _buildGrid(BuildContext context, EventTones t, CalendarProvider calProv, EventProvider eventProv, bool isDesktop) {
    return Container(
      padding: EdgeInsets.all(isDesktop ? 20 : 8),
      decoration: BoxDecoration(color: t.low, borderRadius: BorderRadius.circular(24)),
      child: TableCalendar(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: calProv.focusedDay,
        selectedDayPredicate: (day) => isSameDay(calProv.selectedDay, day),
        calendarFormat: isDesktop ? CalendarFormat.month : calProv.calendarFormat,
        startingDayOfWeek: StartingDayOfWeek.monday,
        availableGestures: AvailableGestures.horizontalSwipe,
        onDaySelected: (selected, focused) {
          calProv.selectDay(selected, focused);
          eventProv.selectDate(selected);
        },
        onPageChanged: (focused) => calProv.setFocusedDay(focused),
        onFormatChanged: (format) => calProv.setCalendarFormat(format),
        headerVisible: false,
        daysOfWeekHeight: isDesktop ? 36 : 32,
        rowHeight: isDesktop ? 64 : 48,
        calendarBuilders: CalendarBuilders(
          defaultBuilder: (ctx, day, focused) => _dayCell(day, eventProv, isSelected: false, isToday: false, isOutside: false),
          selectedBuilder: (ctx, day, focused) => _dayCell(day, eventProv, isSelected: true, isToday: false, isOutside: false),
          todayBuilder: (ctx, day, focused) => _dayCell(day, eventProv, isSelected: false, isToday: true, isOutside: false),
          outsideBuilder: (ctx, day, focused) => _dayCell(day, eventProv, isSelected: false, isToday: false, isOutside: true),
          dowBuilder: (ctx, day) {
            final text = isDesktop
                ? DateFormat.E().format(day).toUpperCase()
                : DateFormat.E().format(day).substring(0, 1).toUpperCase();
            return Center(child: Text(text, style: t.label()));
          },
        ),
      ),
    );
  }

  Widget _dayCell(DateTime day, EventProvider eventProv, {required bool isSelected, required bool isToday, required bool isOutside}) {
    final events = eventProv.eventsForDay(day);
    return CalendarDayCell(
      day: day,
      isSelected: isSelected,
      isToday: isToday,
      isOutside: isOutside,
      taskCount: events.length,
      hasCompletedAll: false,
    );
  }

  // ───────────────────────── Agenda ─────────────────────────

  Widget _buildAgenda(BuildContext context, EventTones t, CalendarProvider calProv, EventProvider eventProv, TaskProvider taskProv, bool isDesktop) {
    final events = eventProv.selectedDateEvents;
    final isToday = isSameDay(calProv.selectedDay, DateTime.now());
    final title = isDesktop
        ? _formatSelectedDate(calProv.selectedDay)
        : (isToday ? "Today's Schedule" : _formatSelectedDate(calProv.selectedDay));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.headline(18, weight: FontWeight.w600, spacing: -0.2)),
            ),
            if (isDesktop) Text('${events.length} ${events.length == 1 ? 'Event' : 'Events'}', style: t.mono(12)),
          ],
        ),
        const SizedBox(height: 14),
        if (events.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(color: t.low, borderRadius: BorderRadius.circular(20)),
            child: const EmptyStateWidget(
              icon: Icons.event_available_rounded,
              title: 'No events for this day',
              subtitle: 'Tap + to add a new event',
            ),
          )
        else
          for (final event in events)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _EventCard(
                event: event,
                tasks: taskProv.tasksForEvent(event.id).map((x) => _TaskLine(x.title, x.isCompleted)).toList(),
                solid: !isDesktop,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(event: event))),
                onDelete: () => eventProv.deleteEvent(event.id),
              ),
            ),
      ],
    );
  }

  String _formatSelectedDate(DateTime date) {
    final now = DateTime.now();
    if (isSameDay(date, now)) return 'Today';
    if (isSameDay(date, now.add(const Duration(days: 1)))) return 'Tomorrow';
    if (isSameDay(date, now.subtract(const Duration(days: 1)))) return 'Yesterday';
    return DateFormat('EEE, MMM d').format(date);
  }
}

class _TaskLine {
  final String title;
  final bool done;
  const _TaskLine(this.title, this.done);
}

class _EventCard extends StatelessWidget {
  final EventModel event;
  final List<_TaskLine> tasks;
  final bool solid;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _EventCard({required this.event, required this.tasks, required this.solid, required this.onTap, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final t = EventTones.of(context);
    final eventColor = EventTones.parse(event.color);

    return Dismissible(
      key: Key(event.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(solid ? 20 : 16)),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.black),
      ),
      child: solid ? _solidCard(eventColor) : _tonalCard(t, eventColor),
    );
  }

  /// Mobile: full solid event fill, black header, square black indicator and
  /// a nested dark tonal task progress block.
  Widget _solidCard(Color eventColor) {
    final done = tasks.where((x) => x.done).length;
    final total = tasks.length;
    const nested = Color(0xFF141417);
    const nestedTrack = Color(0xFF27272C);
    final desc = event.description;

    return Material(
      color: eventColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(width: 14, height: 14, decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(3))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      event.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.spaceGrotesk(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black, letterSpacing: -0.2),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 20, color: Colors.black),
                ],
              ),
              if (desc != null && desc.isNotEmpty) ...[
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(left: 26),
                  child: Text(desc, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(fontSize: 12, color: Colors.black)),
                ),
              ],
              const SizedBox(height: 12),
              if (total == 0)
                Padding(
                  padding: const EdgeInsets.only(left: 26),
                  child: Text('No tasks linked', style: GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black)),
                )
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: nested, borderRadius: BorderRadius.circular(14)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('$done/$total tasks', style: GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFFF5F5F7))),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                value: total == 0 ? 0 : done / total,
                                minHeight: 6,
                                backgroundColor: nestedTrack,
                                valueColor: AlwaysStoppedAnimation<Color>(eventColor),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      for (final task in tasks.take(3))
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Row(
                            children: [
                              Icon(
                                task.done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                size: 16,
                                color: task.done ? eventColor : const Color(0xFFA1A1AA),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  task.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: task.done ? const Color(0xFFA1A1AA) : const Color(0xFFF5F5F7),
                                    decoration: task.done ? TextDecoration.lineThrough : null,
                                    decorationColor: const Color(0xFFA1A1AA),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (total > 3)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text('+${total - 3} more', style: GoogleFonts.spaceGrotesk(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFFA1A1AA))),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Desktop agenda rail: tonal card with a solid event-colored dot.
  Widget _tonalCard(EventTones t, Color eventColor) {
    final done = tasks.where((x) => x.done).length;
    final total = tasks.length;
    final desc = event.description;

    return Material(
      color: t.container,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        hoverColor: t.high,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(width: 10, height: 10, decoration: BoxDecoration(color: eventColor, shape: BoxShape.circle)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(event.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.headline(15, weight: FontWeight.w600, spacing: -0.1)),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 18, color: t.variant),
                ],
              ),
              if (desc != null && desc.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(desc, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.body(12, color: t.variant)),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Text('$done/$total tasks', style: t.mono(12)),
                  if (total > 0) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: done / total,
                          minHeight: 5,
                          backgroundColor: t.highest,
                          valueColor: AlwaysStoppedAnimation<Color>(eventColor),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
