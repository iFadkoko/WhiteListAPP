import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/event_model.dart';
import '../../models/task_model.dart';
import '../../providers/event_provider.dart';
import '../../providers/focus_provider.dart';
import '../../providers/task_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/task_card.dart';
import '../calendar/event_detail_screen.dart';
import 'task_form_screen.dart';

enum _DayFilter { today, tomorrow, week, all, custom }

enum _MobileTaskViewMode { stack, list }

class _EventTaskGroup {
  final EventModel? event;
  final String title;
  final String colorHex;
  final DateTime date;
  final List<TaskModel> tasks;

  const _EventTaskGroup({
    required this.event,
    required this.title,
    required this.colorHex,
    required this.date,
    required this.tasks,
  });
}

class _MobileTaskEntry {
  final TaskModel task;
  final EventModel? event;
  final String eventTitle;
  final String eventColorHex;
  final DateTime eventDate;

  const _MobileTaskEntry({
    required this.task,
    required this.event,
    required this.eventTitle,
    required this.eventColorHex,
    required this.eventDate,
  });
}

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  // Stitch Pure Obsidian & Luminous tokens
  static const Color _brand = Color(0xFF6C63FF);
  static const Color _primaryAction = Color(0xFF4D41DF);
  static const Color _priorityHigh = Color(0xFFEF4444);
  static const Color _priorityMedium = Color(0xFFFACC15);
  static const Color _priorityLow = Color(0xFF22C55E);
  static const Color _totalInfo = Color(0xFF3B82F6);

  static const Color _darkBg = Color(0xFF000000);
  static const Color _darkSurfaceLow = Color(0xFF0D0D0F);
  static const Color _darkSurfaceContainer = Color(0xFF141417);
  static const Color _darkSurfaceHigh = Color(0xFF1D1D21);
  static const Color _darkSurfaceHighest = Color(0xFF27272C);
  static const Color _darkOnSurface = Color(0xFFF5F5F7);
  static const Color _darkOnSurfaceVariant = Color(0xFFA1A1AA);

  static const Color _lightBg = Color(0xFFF8F9FF);
  static const Color _lightSurfaceLow = Color(0xFFEFF4FF);
  static const Color _lightSurfaceContainer = Color(0xFFE5EEFF);
  static const Color _lightSurfaceHigh = Color(0xFFDCE8FF);
  static const Color _lightSurfaceHighest = Color(0xFFD3E4FE);
  static const Color _lightOnSurface = Color(0xFF0B1C30);
  static const Color _lightOnSurfaceVariant = Color(0xFF475569);

  static const double _desktopBreakpoint = 600;

  _DayFilter _dayFilter = _DayFilter.today;
  DateTime _customDate = DateTime.now();
  _MobileTaskViewMode _mobileMode = _MobileTaskViewMode.stack;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Local session queue state for Mobile "Swipe Right -> Pending/Hold"
  final Set<String> _heldTaskIds = <String>{};
  final List<String> _deferredStackIds = <String>[];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  bool _matchesDayFilter(DateTime eventDate) {
    final target = _dateOnly(eventDate);
    final today = _dateOnly(DateTime.now());
    final tomorrow = today.add(const Duration(days: 1));

    switch (_dayFilter) {
      case _DayFilter.today:
        return target == today;
      case _DayFilter.tomorrow:
        return target == tomorrow;
      case _DayFilter.week:
        final weekStart = today.subtract(Duration(days: today.weekday - 1));
        final weekEnd = today.add(const Duration(days: 7));
        return !target.isBefore(weekStart) && !target.isAfter(weekEnd);
      case _DayFilter.all:
        return true;
      case _DayFilter.custom:
        return target == _dateOnly(_customDate);
    }
  }

  bool _matchesSearch(TaskModel task, String eventTitle) {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return true;
    if (task.title.toLowerCase().contains(q)) return true;
    if ((task.description ?? '').toLowerCase().contains(q)) return true;
    if (eventTitle.toLowerCase().contains(q)) return true;
    return false;
  }

  List<_EventTaskGroup> _buildFilteredGroups(
    List<EventModel> allEvents,
    List<TaskModel> allTasks, {
    required bool applySearch,
  }) {
    final sortedEvents = List<EventModel>.from(allEvents)
      ..sort((a, b) => a.date.compareTo(b.date));
    final knownEventIds = sortedEvents.map((e) => e.id).toSet();
    final groups = <_EventTaskGroup>[];

    for (final event in sortedEvents) {
      if (!_matchesDayFilter(event.date)) continue;
      final tasks = allTasks
          .where(
            (t) =>
                t.eventId == event.id &&
                (!applySearch || _matchesSearch(t, event.title)),
          )
          .toList();
      if (tasks.isEmpty) continue;
      groups.add(
        _EventTaskGroup(
          event: event,
          title: event.title,
          colorHex: event.color,
          date: event.date,
          tasks: tasks,
        ),
      );
    }

    // Fallback group for any orphan tasks whose eventId is missing locally
    final orphanTasks = allTasks
        .where(
          (t) =>
              !knownEventIds.contains(t.eventId) &&
              _matchesDayFilter(t.createdAt) &&
              (!applySearch || _matchesSearch(t, 'General Tasks')),
        )
        .toList();

    if (orphanTasks.isNotEmpty) {
      groups.add(
        _EventTaskGroup(
          event: null,
          title: 'General Tasks',
          colorHex: '#6C63FF',
          date: DateTime.now(),
          tasks: orphanTasks,
        ),
      );
    }

    return groups;
  }

  void _openNewTaskForm(List<EventModel> allEvents) {
    if (allEvents.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Create an event in the Calendar tab first to add tasks.',
          ),
        ),
      );
      return;
    }

    final matchingEvent = allEvents.cast<EventModel?>().firstWhere(
      (e) => e != null && _matchesDayFilter(e.date),
      orElse: () => allEvents.first,
    )!;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(eventId: matchingEvent.id),
      ),
    );
  }

  void _openEditTaskForm(TaskModel task) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(eventId: task.eventId, task: task),
      ),
    );
  }

  Future<void> _pickCustomDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dayFilter == _DayFilter.custom ? _customDate : now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null || !mounted) return;

    final today = _dateOnly(now);
    final pickedDay = _dateOnly(picked);
    setState(() {
      _customDate = pickedDay;
      if (pickedDay == today) {
        _dayFilter = _DayFilter.today;
      } else if (pickedDay == today.add(const Duration(days: 1))) {
        _dayFilter = _DayFilter.tomorrow;
      } else {
        _dayFilter = _DayFilter.custom;
      }
    });
  }

  void _handleStartQuickFocus() {
    final focusProv = Provider.of<FocusProvider?>(context, listen: false);
    if (focusProv != null) {
      if (focusProv.state == FocusState.idle) {
        focusProv.setDuration(25);
        focusProv.start();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '25-minute Focus session started. Open Focus tab for full timer.',
            ),
          ),
        );
      } else if (focusProv.state == FocusState.paused) {
        focusProv.resume();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Focus session resumed.')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('A Focus session is already running.')),
        );
      }
    }
  }

  void _holdOrCycleStackTask(String taskId, {required bool fromStack}) {
    setState(() {
      if (fromStack) {
        _heldTaskIds.add(taskId);
        _deferredStackIds.remove(taskId);
        _deferredStackIds.add(taskId);
      } else {
        if (_heldTaskIds.contains(taskId)) {
          _heldTaskIds.remove(taskId);
        } else {
          _heldTaskIds.add(taskId);
        }
      }
    });
  }

  void _releaseHeldTask(String taskId) {
    if (!_heldTaskIds.contains(taskId)) return;
    setState(() {
      _heldTaskIds.remove(taskId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final windowWidth = MediaQuery.sizeOf(context).width;
        final isDesktop =
            windowWidth >= _desktopBreakpoint ||
            constraints.maxWidth >= _desktopBreakpoint;

        if (isDesktop) {
          return _buildDesktopView(context, constraints.maxWidth);
        } else {
          return _buildMobileView(context);
        }
      },
    );
  }

  // ════════════════════════════════════════════════════════════════════
  // DESKTOP VIEW (>= 600px) — Event-Colored Groups + Concentric Rings
  // ════════════════════════════════════════════════════════════════════

  Widget _buildDesktopView(BuildContext context, double paneWidth) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final eventProv = context.watch<EventProvider>();
    final taskProv = context.watch<TaskProvider>();

    final allEvents = eventProv.allEvents;
    final allTasks = taskProv.allTasks;
    final groups = _buildFilteredGroups(allEvents, allTasks, applySearch: true);

    final visibleTasks = groups.expand((g) => g.tasks).toList();
    final completedCount = visibleTasks.where((t) => t.isCompleted).length;
    final totalCount = visibleTasks.length;

    final bgColor = isDark ? _darkBg : _lightBg;
    final surfaceLow = isDark ? _darkSurfaceLow : _lightSurfaceLow;
    final surfaceContainer = isDark
        ? _darkSurfaceContainer
        : _lightSurfaceContainer;
    final surfaceHigh = isDark ? _darkSurfaceHigh : _lightSurfaceHigh;
    final surfaceHighest = isDark ? _darkSurfaceHighest : _lightSurfaceHighest;
    final onSurface = isDark ? _darkOnSurface : _lightOnSurface;
    final onSurfaceVariant = isDark
        ? _darkOnSurfaceVariant
        : _lightOnSurfaceVariant;

    final isWideTwoColumn = paneWidth >= 760;
    final horizontalPad = paneWidth >= 900 ? 32.0 : 20.0;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPad,
            vertical: 28,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Header
              _buildDesktopHeader(
                onSurface: onSurface,
                onSurfaceVariant: onSurfaceVariant,
                surfaceContainer: surfaceContainer,
                surfaceHigh: surfaceHigh,
                completedCount: completedCount,
                totalCount: totalCount,
                allEvents: allEvents,
                compact: paneWidth < 740,
              ),

              const SizedBox(height: 24),

              // Day Filter Bar + Pick Date
              _buildDesktopFilterBar(
                surfaceLow: surfaceLow,
                surfaceContainer: surfaceContainer,
                onSurface: onSurface,
                onSurfaceVariant: onSurfaceVariant,
              ),

              const SizedBox(height: 24),

              // Two-Column Content (8 cols Event-Grouped Checklist + 4 cols Day Progress Rail)
              if (isWideTwoColumn)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 8,
                      child: _buildDesktopGroupsColumn(
                        groups: groups,
                        allEvents: allEvents,
                        allTasks: allTasks,
                        taskProv: taskProv,
                        surfaceLow: surfaceLow,
                        onSurface: onSurface,
                        onSurfaceVariant: onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 4,
                      child: _buildDesktopSummaryRail(
                        tasks: visibleTasks,
                        isDark: isDark,
                        surfaceLow: surfaceLow,
                        surfaceContainer: surfaceContainer,
                        surfaceHigh: surfaceHigh,
                        surfaceHighest: surfaceHighest,
                        onSurface: onSurface,
                        onSurfaceVariant: onSurfaceVariant,
                      ),
                    ),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildDesktopSummaryRail(
                      tasks: visibleTasks,
                      isDark: isDark,
                      surfaceLow: surfaceLow,
                      surfaceContainer: surfaceContainer,
                      surfaceHigh: surfaceHigh,
                      surfaceHighest: surfaceHighest,
                      onSurface: onSurface,
                      onSurfaceVariant: onSurfaceVariant,
                    ),
                    const SizedBox(height: 20),
                    _buildDesktopGroupsColumn(
                      groups: groups,
                      allEvents: allEvents,
                      allTasks: allTasks,
                      taskProv: taskProv,
                      surfaceLow: surfaceLow,
                      onSurface: onSurface,
                      onSurfaceVariant: onSurfaceVariant,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopHeader({
    required Color onSurface,
    required Color onSurfaceVariant,
    required Color surfaceContainer,
    required Color surfaceHigh,
    required int completedCount,
    required int totalCount,
    required List<EventModel> allEvents,
    required bool compact,
  }) {
    final badgeInfo = _activeDateBadgeInfo();

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Text(
              'Tasks',
              style: TextStyle(
                fontFamily: 'Space Grotesk',
                fontFamilyFallback: const ['Inter', 'Segoe UI', 'sans-serif'],
                fontSize: compact ? 32 : 40,
                fontWeight: FontWeight.w700,
                height: 1.15,
                letterSpacing: -1.0,
                color: onSurface,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: surfaceHigh,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: badgeInfo.$2,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    badgeInfo.$1,
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontFamilyFallback: const ['Inter', 'sans-serif'],
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                      color: onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          _desktopSummarySubtitle(completedCount, totalCount),
          style: TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: const ['Segoe UI', 'Roboto', 'sans-serif'],
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: onSurfaceVariant,
          ),
        ),
      ],
    );

    final controlsRow = Wrap(
      spacing: 12,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 224,
          height: 40,
          child: TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _searchQuery = v),
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: onSurface,
            ),
            decoration: InputDecoration(
              hintText: 'Search tasks...',
              hintStyle: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: onSurfaceVariant,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                size: 18,
                color: onSurfaceVariant,
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: onSurfaceVariant,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: surfaceContainer,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 0,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _brand, width: 1.8),
              ),
            ),
          ),
        ),
        Material(
          color: _primaryAction,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: () => _openNewTaskForm(allEvents),
            borderRadius: BorderRadius.circular(14),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_rounded, size: 18, color: Colors.white),
                  SizedBox(width: 6),
                  Text(
                    'New Task',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );

    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [titleBlock, const SizedBox(height: 16), controlsRow],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: titleBlock),
        const SizedBox(width: 16),
        controlsRow,
      ],
    );
  }

  Widget _buildDesktopFilterBar({
    required Color surfaceLow,
    required Color surfaceContainer,
    required Color onSurface,
    required Color onSurfaceVariant,
  }) {
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));
    final displayPickedDate = _dayFilter == _DayFilter.tomorrow
        ? tomorrow
        : (_dayFilter == _DayFilter.custom ? _customDate : now);

    return Wrap(
      spacing: 16,
      runSpacing: 12,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: surfaceLow,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              _buildDesktopFilterTab(
                label: 'Today (${DateFormat('MMM d').format(now)})',
                filter: _DayFilter.today,
                onSurfaceVariant: onSurfaceVariant,
              ),
              _buildDesktopFilterTab(
                label: 'Tomorrow (${DateFormat('MMM d').format(tomorrow)})',
                filter: _DayFilter.tomorrow,
                onSurfaceVariant: onSurfaceVariant,
              ),
              _buildDesktopFilterTab(
                label: 'This Week',
                filter: _DayFilter.week,
                onSurfaceVariant: onSurfaceVariant,
              ),
              _buildDesktopFilterTab(
                label: 'All Days',
                filter: _DayFilter.all,
                onSurfaceVariant: onSurfaceVariant,
              ),
            ],
          ),
        ),
        Material(
          color: surfaceContainer,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: _pickCustomDate,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.date_range_rounded,
                    size: 16,
                    color: _dayFilter == _DayFilter.custom ? _brand : onSurface,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Pick Date:',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    DateFormat('yyyy-MM-dd').format(displayPickedDate),
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopFilterTab({
    required String label,
    required _DayFilter filter,
    required Color onSurfaceVariant,
  }) {
    final isSelected = _dayFilter == filter;
    return Material(
      color: isSelected ? _primaryAction : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: () => setState(() => _dayFilter = filter),
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
              color: isSelected ? Colors.white : onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopGroupsColumn({
    required List<_EventTaskGroup> groups,
    required List<EventModel> allEvents,
    required List<TaskModel> allTasks,
    required TaskProvider taskProv,
    required Color surfaceLow,
    required Color onSurface,
    required Color onSurfaceVariant,
  }) {
    if (allEvents.isEmpty && allTasks.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
        decoration: BoxDecoration(
          color: surfaceLow,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const EmptyStateWidget(
          icon: Icons.event_note_rounded,
          title: 'No events yet',
          subtitle: 'Create an event in the Calendar tab to group your tasks.',
        ),
      );
    }

    if (groups.isEmpty) {
      final hasOtherDayTasks =
          allTasks.isNotEmpty && _dayFilter != _DayFilter.all;
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 24),
        decoration: BoxDecoration(
          color: surfaceLow,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Icon(Icons.task_alt_rounded, size: 42, color: onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              _searchQuery.trim().isNotEmpty
                  ? 'No tasks match "${_searchController.text.trim()}"'
                  : 'No tasks scheduled for ${_activeFilterLabel()}',
              style: TextStyle(
                fontFamily: 'Space Grotesk',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              hasOtherDayTasks
                  ? 'You have ${allTasks.length} tasks across other days.'
                  : 'Add a new task to get your checklist started.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                if (hasOtherDayTasks)
                  Material(
                    color: _primaryAction,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: () => setState(() => _dayFilter = _DayFilter.all),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Text(
                          'View All Days (${allTasks.length})',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (allEvents.isNotEmpty)
                  Material(
                    color: const Color(0xFF1D1D21),
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: () => _openNewTaskForm(allEvents),
                      borderRadius: BorderRadius.circular(12),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Text(
                          '+ Add Task',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < groups.length; i++) ...[
          if (i > 0) const SizedBox(height: 20),
          _buildDesktopEventColoredGroup(groups[i], taskProv),
        ],
      ],
    );
  }

  Widget _buildDesktopEventColoredGroup(
    _EventTaskGroup group,
    TaskProvider taskProv,
  ) {
    final eventColor = _parseColor(group.colorHex);
    final completedInGroup = group.tasks.where((t) => t.isCompleted).length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: eventColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Solid Event-Colored Header (#000000 text + square black indicator + counts)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: group.event == null
                        ? null
                        : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  EventDetailScreen(event: group.event!),
                            ),
                          ),
                    borderRadius: BorderRadius.circular(8),
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            group.title,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontFamilyFallback: [
                                'Inter',
                                'Segoe UI',
                                'sans-serif',
                              ],
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _formatGroupDateLabel(group.date),
                          style: const TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontFamilyFallback: ['Inter', 'sans-serif'],
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$completedInGroup / ${group.tasks.length} done',
                  style: const TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontFamilyFallback: ['Inter', 'sans-serif'],
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                    color: Colors.black,
                  ),
                ),
                if (group.event != null) ...[
                  const SizedBox(width: 8),
                  Tooltip(
                    message: 'Add task to ${group.title}',
                    child: InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              TaskFormScreen(eventId: group.event!.id),
                        ),
                      ),
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.add_rounded,
                          size: 18,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Nested Dark Tonal Checklist Rows (#141417)
          for (int i = 0; i < group.tasks.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            TaskCard(
              task: group.tasks[i],
              embeddedInEventGroup: true,
              margin: EdgeInsets.zero,
              onToggle: () => taskProv.toggleComplete(group.tasks[i]),
              onDelete: () => taskProv.deleteTask(group.tasks[i].id),
              onTap: () => _openEditTaskForm(group.tasks[i]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDesktopSummaryRail({
    required List<TaskModel> tasks,
    required bool isDark,
    required Color surfaceLow,
    required Color surfaceContainer,
    required Color surfaceHigh,
    required Color surfaceHighest,
    required Color onSurface,
    required Color onSurfaceVariant,
  }) {
    final highTasks = tasks
        .where((t) => t.priority == TaskPriority.high)
        .toList();
    final medTasks = tasks
        .where((t) => t.priority == TaskPriority.medium)
        .toList();
    final lowTasks = tasks
        .where((t) => t.priority == TaskPriority.low)
        .toList();

    final highDone = highTasks.where((t) => t.isCompleted).length;
    final medDone = medTasks.where((t) => t.isCompleted).length;
    final lowDone = lowTasks.where((t) => t.isCompleted).length;

    final highProgress = highTasks.isEmpty ? 0.0 : highDone / highTasks.length;
    final medProgress = medTasks.isEmpty ? 0.0 : medDone / medTasks.length;
    final lowProgress = lowTasks.isEmpty ? 0.0 : lowDone / lowTasks.length;

    final totalDone = highDone + medDone + lowDone;
    final totalProgress = tasks.isEmpty ? 0.0 : totalDone / tasks.length;
    final totalPct = (totalProgress * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Day Progress Card: 3 Concentric Layered Rings + Vertical Blue Total Bar
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: surfaceLow,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Day Progress',
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontFamilyFallback: const [
                        'Inter',
                        'Segoe UI',
                        'sans-serif',
                      ],
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                      color: onSurface,
                    ),
                  ),
                  Text(
                    'BY PRIORITY',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.7,
                      color: onSurfaceVariant,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // Concentric Rings + Vertical Blue Total Progress Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 172,
                    height: 172,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          builder: (context, anim, _) {
                            return CustomPaint(
                              size: const Size(172, 172),
                              painter: _ConcentricPriorityRingsPainter(
                                highProgress: highProgress * anim,
                                mediumProgress: medProgress * anim,
                                lowProgress: lowProgress * anim,
                                trackColor: isDark
                                    ? _darkSurfaceHigh
                                    : _lightSurfaceHigh,
                              ),
                            );
                          },
                        ),
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: surfaceContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.task_alt_rounded,
                            size: 25,
                            color: onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Vertical Blue Total Progress Bar (#3B82F6)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$totalPct%',
                          style: const TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontFamilyFallback: ['Inter', 'sans-serif'],
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            fontFeatures: [FontFeature.tabularFigures()],
                            color: _totalInfo,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: 14,
                          height: 126,
                          decoration: BoxDecoration(
                            color: surfaceHighest,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          clipBehavior: Clip.antiAlias,
                          alignment: Alignment.bottomCenter,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
                            width: 14,
                            height: 126 * totalProgress.clamp(0.0, 1.0),
                            decoration: BoxDecoration(
                              color: _totalInfo,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'TOTAL',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                            color: onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // 3-Column Priority Legend
              Row(
                children: [
                  Expanded(
                    child: _buildPriorityLegendTile(
                      label: 'High',
                      dotColor: _priorityHigh,
                      countText: '$highDone/${highTasks.length}',
                      bgColor: surfaceContainer,
                      onSurface: onSurface,
                      onSurfaceVariant: onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildPriorityLegendTile(
                      label: 'Med',
                      dotColor: _priorityMedium,
                      countText: '$medDone/${medTasks.length}',
                      bgColor: surfaceContainer,
                      onSurface: onSurface,
                      onSurfaceVariant: onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildPriorityLegendTile(
                      label: 'Low',
                      dotColor: _priorityLow,
                      countText: '$lowDone/${lowTasks.length}',
                      bgColor: surfaceContainer,
                      onSurface: onSurface,
                      onSurfaceVariant: onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Quick Focus Card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: surfaceLow,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quick Focus',
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontFamilyFallback: const ['Inter', 'Segoe UI', 'sans-serif'],
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                  color: onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Jump straight into a 25-minute Pomodoro for your top priority task.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  height: 1.45,
                  color: onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: Material(
                  color: surfaceHigh,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: _handleStartQuickFocus,
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.play_circle_outline_rounded,
                            size: 18,
                            color: onSurface,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Start 25m Focus Session',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                              color: onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPriorityLegendTile({
    required String label,
    required Color dotColor,
    required String countText,
    required Color bgColor,
    required Color onSurface,
    required Color onSurfaceVariant,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            countText,
            style: TextStyle(
              fontFamily: 'Space Grotesk',
              fontFamilyFallback: const ['Inter', 'sans-serif'],
              fontSize: 18,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: onSurface,
            ),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════
  // MOBILE VIEW (< 600px) — Stack Mode & List Mode 3-Way Swipe Cards
  // ════════════════════════════════════════════════════════════════════

  Widget _buildMobileView(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final eventProv = context.watch<EventProvider>();
    final taskProv = context.watch<TaskProvider>();

    final allEvents = eventProv.allEvents;
    final allTasks = taskProv.allTasks;
    final groups = _buildFilteredGroups(
      allEvents,
      allTasks,
      applySearch: false,
    );

    final bgColor = isDark ? _darkBg : _lightBg;
    final surfaceLow = isDark ? _darkSurfaceLow : _lightSurfaceLow;
    final surfaceContainer = isDark
        ? _darkSurfaceContainer
        : _lightSurfaceContainer;
    final onSurface = isDark ? _darkOnSurface : _lightOnSurface;
    final onSurfaceVariant = isDark
        ? _darkOnSurfaceVariant
        : _lightOnSurfaceVariant;

    // Flatten pending entries for Stack Mode, sorted by priority (High -> Medium -> Low),
    // with any deferred/held cards moved cleanly to the back of the deck.
    final pendingEntries = <_MobileTaskEntry>[];
    for (final g in groups) {
      for (final t in g.tasks) {
        if (!t.isCompleted) {
          pendingEntries.add(
            _MobileTaskEntry(
              task: t,
              event: g.event,
              eventTitle: g.title,
              eventColorHex: g.colorHex,
              eventDate: g.date,
            ),
          );
        }
      }
    }
    pendingEntries.sort((a, b) {
      final aDeferred = _deferredStackIds.indexOf(a.task.id);
      final bDeferred = _deferredStackIds.indexOf(b.task.id);
      final aIsDef = aDeferred != -1;
      final bIsDef = bDeferred != -1;
      if (aIsDef != bIsDef) return aIsDef ? 1 : -1;
      if (aIsDef && bIsDef) return aDeferred.compareTo(bDeferred);
      return _priorityRank(
        b.task.priority,
      ).compareTo(_priorityRank(a.task.priority));
    });

    return Scaffold(
      backgroundColor: bgColor,
      floatingActionButton: FloatingActionButton(
        heroTag: 'tasks_mobile_fab',
        backgroundColor: _primaryAction,
        foregroundColor: Colors.white,
        elevation: 6,
        onPressed: () => _openNewTaskForm(allEvents),
        child: const Icon(Icons.add_rounded, size: 24),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 96),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Mobile Header
              Text(
                'Tasks',
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontFamilyFallback: const ['Inter', 'Segoe UI', 'sans-serif'],
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                  letterSpacing: -0.75,
                  color: onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _mobileHeaderSubtitle(allTasks),
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 16),

              // Day Filter Pills + Stack/List Mode Toggle Pill
              Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildMobileDayPill(
                            label: 'Today',
                            filter: _DayFilter.today,
                            inactiveBg: surfaceContainer,
                            inactiveText: onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          _buildMobileDayPill(
                            label: 'Tomorrow',
                            filter: _DayFilter.tomorrow,
                            inactiveBg: surfaceContainer,
                            inactiveText: onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          _buildMobileDayPill(
                            label: 'All',
                            filter: _DayFilter.all,
                            inactiveBg: surfaceContainer,
                            inactiveText: onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Stack / List Mode Toggle Pill
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: surfaceContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildMobileModeIcon(
                          icon: Icons.layers_rounded,
                          mode: _MobileTaskViewMode.stack,
                          tooltip: 'Stack card mode',
                          inactiveColor: onSurfaceVariant,
                        ),
                        const SizedBox(width: 2),
                        _buildMobileModeIcon(
                          icon: Icons.view_agenda_rounded,
                          mode: _MobileTaskViewMode.list,
                          tooltip: 'List mode',
                          inactiveColor: onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // 3-Way Swipe Gesture Legend
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: surfaceLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildLegendItem(
                      dotColor: _priorityHigh,
                      text: '← Delete',
                      textColor: onSurfaceVariant,
                    ),
                    _buildLegendItem(
                      dotColor: _priorityLow,
                      text: '↑ Done',
                      textColor: onSurfaceVariant,
                    ),
                    _buildLegendItem(
                      dotColor: _priorityMedium,
                      text: '→ Pending',
                      textColor: onSurfaceVariant,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Body: Empty state OR Stack Mode OR List Mode
              if (allEvents.isEmpty && allTasks.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 40,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: surfaceLow,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const EmptyStateWidget(
                    icon: Icons.event_note_rounded,
                    title: 'No events yet',
                    subtitle: 'Create events from the Calendar tab first',
                  ),
                )
              else if (_mobileMode == _MobileTaskViewMode.stack)
                _buildMobileStackView(
                  entries: pendingEntries,
                  allTasks: allTasks,
                  groups: groups,
                  taskProv: taskProv,
                  surfaceLow: surfaceLow,
                  surfaceContainer: surfaceContainer,
                  onSurface: onSurface,
                  onSurfaceVariant: onSurfaceVariant,
                )
              else
                _buildMobileListView(
                  groups: groups,
                  allTasks: allTasks,
                  taskProv: taskProv,
                  isDark: isDark,
                  surfaceLow: surfaceLow,
                  surfaceContainer: surfaceContainer,
                  onSurface: onSurface,
                  onSurfaceVariant: onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileDayPill({
    required String label,
    required _DayFilter filter,
    required Color inactiveBg,
    required Color inactiveText,
  }) {
    final isSelected = _dayFilter == filter;
    return Material(
      color: isSelected ? _primaryAction : inactiveBg,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: () => setState(() => _dayFilter = filter),
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
              color: isSelected ? Colors.white : inactiveText,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileModeIcon({
    required IconData icon,
    required _MobileTaskViewMode mode,
    required String tooltip,
    required Color inactiveColor,
  }) {
    final isSelected = _mobileMode == mode;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: isSelected ? _primaryAction : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: () => setState(() => _mobileMode = mode),
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            width: 34,
            height: 28,
            child: Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : inactiveColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegendItem({
    required Color dotColor,
    required String text,
    required Color textColor,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          text,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: textColor,
          ),
        ),
      ],
    );
  }

  Widget _buildMobileStackView({
    required List<_MobileTaskEntry> entries,
    required List<TaskModel> allTasks,
    required List<_EventTaskGroup> groups,
    required TaskProvider taskProv,
    required Color surfaceLow,
    required Color surfaceContainer,
    required Color onSurface,
    required Color onSurfaceVariant,
  }) {
    final stackHeaderTitle = _dayFilter == _DayFilter.today
        ? "Today's Card Stack"
        : _dayFilter == _DayFilter.tomorrow
        ? "Tomorrow's Card Stack"
        : 'Task Card Stack';

    if (entries.isEmpty) {
      final hasCompletedInFilter = groups.any(
        (g) => g.tasks.any((t) => t.isCompleted),
      );
      final hasOtherDayTasks =
          allTasks.isNotEmpty && _dayFilter != _DayFilter.all;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
        decoration: BoxDecoration(
          color: surfaceLow,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: surfaceContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.task_alt_rounded,
                size: 28,
                color: _priorityLow,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              hasCompletedInFilter
                  ? 'Card Stack Complete!'
                  : 'No active cards for ${_activeFilterLabel()}',
              style: TextStyle(
                fontFamily: 'Space Grotesk',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              hasCompletedInFilter
                  ? 'Switch to List view to review completed tasks.'
                  : hasOtherDayTasks
                  ? 'You have ${allTasks.length} tasks scheduled on other days.'
                  : 'Tap + below to add a new task card.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                if (hasCompletedInFilter)
                  Material(
                    color: _primaryAction,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      onTap: () => setState(
                        () => _mobileMode = _MobileTaskViewMode.list,
                      ),
                      borderRadius: BorderRadius.circular(999),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 9,
                        ),
                        child: Text(
                          'Open List Mode',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (!hasCompletedInFilter && hasOtherDayTasks)
                  Material(
                    color: _primaryAction,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      onTap: () => setState(() => _dayFilter = _DayFilter.all),
                      borderRadius: BorderRadius.circular(999),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 9,
                        ),
                        child: Text(
                          'View All (${allTasks.length})',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    final visibleDeck = entries.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                stackHeaderTitle,
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: onSurface,
                ),
              ),
              Text(
                '1 of ${entries.length}',
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 336,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Render back-to-front so index 0 is on top
              for (int idx = visibleDeck.length - 1; idx >= 0; idx--)
                _buildLayeredStackDeckCard(
                  entry: visibleDeck[idx],
                  stackDepth: idx,
                  totalInStack: entries.length,
                  taskProv: taskProv,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLayeredStackDeckCard({
    required _MobileTaskEntry entry,
    required int stackDepth,
    required int totalInStack,
    required TaskProvider taskProv,
  }) {
    final dyOffset = stackDepth * 16.0;
    final scale = 1.0 - (stackDepth * 0.05);
    final isFront = stackDepth == 0;
    final isHeld = _heldTaskIds.contains(entry.task.id);

    final cardVisual = _PriorityStackCardBody(
      entry: entry,
      cardNumber: stackDepth + 1,
      totalCards: totalInStack,
      isFront: isFront,
      isHeld: isHeld,
    );

    if (!isFront) {
      return Positioned(
        left: 0,
        right: 0,
        top: 0,
        child: IgnorePointer(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            transformAlignment: Alignment.topCenter,
            transform: Matrix4.identity()
              ..translateByDouble(0.0, dyOffset, 0.0, 1.0)
              ..scaleByDouble(scale, scale, 1.0, 1.0),
            child: cardVisual,
          ),
        ),
      );
    }

    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      child: _ThreeWaySwipeDeckCard(
        key: ValueKey('stack_front_${entry.task.id}_$isHeld'),
        onTap: () => _openEditTaskForm(entry.task),
        onSwipeLeftDelete: () => taskProv.deleteTask(entry.task.id),
        onSwipeUpDone: () => taskProv.toggleComplete(entry.task),
        onSwipeRightHold: () =>
            _holdOrCycleStackTask(entry.task.id, fromStack: true),
        child: cardVisual,
      ),
    );
  }

  Widget _buildMobileListView({
    required List<_EventTaskGroup> groups,
    required List<TaskModel> allTasks,
    required TaskProvider taskProv,
    required bool isDark,
    required Color surfaceLow,
    required Color surfaceContainer,
    required Color onSurface,
    required Color onSurfaceVariant,
  }) {
    if (groups.isEmpty) {
      final hasOtherDayTasks =
          allTasks.isNotEmpty && _dayFilter != _DayFilter.all;
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
        decoration: BoxDecoration(
          color: surfaceLow,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            Icon(Icons.checklist_rounded, size: 38, color: onSurfaceVariant),
            const SizedBox(height: 10),
            Text(
              'No tasks for ${_activeFilterLabel()}',
              style: TextStyle(
                fontFamily: 'Space Grotesk',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: onSurface,
              ),
            ),
            if (hasOtherDayTasks) ...[
              const SizedBox(height: 12),
              Material(
                color: _primaryAction,
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  onTap: () => setState(() => _dayFilter = _DayFilter.all),
                  borderRadius: BorderRadius.circular(999),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 9,
                    ),
                    child: Text(
                      'Show All (${allTasks.length})',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int gi = 0; gi < groups.length; gi++) ...[
          if (gi > 0) const SizedBox(height: 20),
          _buildMobileEventGroupSection(
            group: groups[gi],
            taskProv: taskProv,
            isDark: isDark,
            surfaceLow: surfaceLow,
            onSurface: onSurface,
            onSurfaceVariant: onSurfaceVariant,
          ),
        ],
      ],
    );
  }

  Widget _buildMobileEventGroupSection({
    required _EventTaskGroup group,
    required TaskProvider taskProv,
    required bool isDark,
    required Color surfaceLow,
    required Color onSurface,
    required Color onSurfaceVariant,
  }) {
    final eventColor = _parseColor(group.colorHex);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Event Group Header
        InkWell(
          onTap: group.event == null
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EventDetailScreen(event: group.event!),
                  ),
                ),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: eventColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          group.title,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatGroupDateLabel(group.date),
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        // 3-Way Swipeable Priority Cards (or muted tonal row when completed)
        for (int ti = 0; ti < group.tasks.length; ti++) ...[
          if (ti > 0) const SizedBox(height: 12),
          if (group.tasks[ti].isCompleted)
            TaskCard(
              task: group.tasks[ti],
              margin: EdgeInsets.zero,
              onToggle: () => taskProv.toggleComplete(group.tasks[ti]),
              onDelete: () => taskProv.deleteTask(group.tasks[ti].id),
              onTap: () => _openEditTaskForm(group.tasks[ti]),
            )
          else
            _ThreeWaySwipeListSlot(
              key: ValueKey('mobile_list_${group.tasks[ti].id}'),
              task: group.tasks[ti],
              isHeld: _heldTaskIds.contains(group.tasks[ti].id),
              isDark: isDark,
              slotIdleBg: surfaceLow,
              onTap: () => _openEditTaskForm(group.tasks[ti]),
              onReleaseHold: () => _releaseHeldTask(group.tasks[ti].id),
              onSwipeLeftDelete: () => taskProv.deleteTask(group.tasks[ti].id),
              onSwipeUpDone: () => taskProv.toggleComplete(group.tasks[ti]),
              onSwipeRightToggleHold: () =>
                  _holdOrCycleStackTask(group.tasks[ti].id, fromStack: false),
            ),
        ],
      ],
    );
  }

  // ── Formatting & Helpers ────────────────────────────────────────────

  int _priorityRank(TaskPriority p) {
    switch (p) {
      case TaskPriority.high:
        return 3;
      case TaskPriority.medium:
        return 2;
      case TaskPriority.low:
        return 1;
    }
  }

  (String, Color) _activeDateBadgeInfo() {
    final now = DateTime.now();
    switch (_dayFilter) {
      case _DayFilter.today:
        return ('Today · ${DateFormat('MMM d').format(now)}', _brand);
      case _DayFilter.tomorrow:
        final tmr = now.add(const Duration(days: 1));
        return (
          'Tomorrow · ${DateFormat('MMM d').format(tmr)}',
          const Color(0xFFFFB74D),
        );
      case _DayFilter.week:
        return ('This Week', const Color(0xFF00D9A6));
      case _DayFilter.all:
        return ('All Days', _brand);
      case _DayFilter.custom:
        return (DateFormat('EEE · MMM d').format(_customDate), _brand);
    }
  }

  String _activeFilterLabel() {
    switch (_dayFilter) {
      case _DayFilter.today:
        return 'Today';
      case _DayFilter.tomorrow:
        return 'Tomorrow';
      case _DayFilter.week:
        return 'This Week';
      case _DayFilter.all:
        return 'All Days';
      case _DayFilter.custom:
        return DateFormat('MMM d').format(_customDate);
    }
  }

  String _desktopSummarySubtitle(int completedCount, int totalCount) {
    final prefix = switch (_dayFilter) {
      _DayFilter.today => "Showing today's event-grouped checklist.",
      _DayFilter.tomorrow => "Showing tomorrow's scheduled checklist.",
      _DayFilter.week => 'Showing tasks scheduled for this week.',
      _DayFilter.all => 'Showing all event-grouped tasks.',
      _DayFilter.custom =>
        'Showing checklist for ${DateFormat('MMM d, yyyy').format(_customDate)}.',
    };
    return '$prefix $completedCount of $totalCount completed.';
  }

  String _mobileHeaderSubtitle(List<TaskModel> allTasks) {
    final now = DateTime.now();
    switch (_dayFilter) {
      case _DayFilter.today:
        return 'Today · ${DateFormat('MMM d').format(now)} · Swipe cards to act';
      case _DayFilter.tomorrow:
        final tmr = now.add(const Duration(days: 1));
        return 'Tomorrow · ${DateFormat('MMM d').format(tmr)} · Swipe cards to act';
      case _DayFilter.week:
        return 'This Week · Swipe cards to act';
      case _DayFilter.all:
        final pending = allTasks.where((t) => !t.isCompleted).length;
        return 'All scheduled tasks · $pending pending';
      case _DayFilter.custom:
        return '${DateFormat('MMM d').format(_customDate)} · Swipe cards to act';
    }
  }

  String _formatGroupDateLabel(DateTime date) {
    final today = _dateOnly(DateTime.now());
    final target = _dateOnly(date);
    if (target == today) return 'Today · ${DateFormat('MMM d').format(date)}';
    if (target == today.add(const Duration(days: 1))) {
      return 'Tomorrow · ${DateFormat('MMM d').format(date)}';
    }
    return DateFormat('EEE, MMM d').format(date);
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return _brand;
    }
  }
}

// ══════════════════════════════════════════════════════════════════════
// CUSTOM PAINTER: 3-Color Concentric Day Progress Rings
// Outer: High (#EF4444), Middle: Medium (#FACC15), Inner: Low (#22C55E)
// ══════════════════════════════════════════════════════════════════════

class _ConcentricPriorityRingsPainter extends CustomPainter {
  final double highProgress;
  final double mediumProgress;
  final double lowProgress;
  final Color trackColor;

  static const Color _highColor = Color(0xFFEF4444);
  static const Color _mediumColor = Color(0xFFFACC15);
  static const Color _lowColor = Color(0xFF22C55E);

  const _ConcentricPriorityRingsPainter({
    required this.highProgress,
    required this.mediumProgress,
    required this.lowProgress,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = math.min(size.width, size.height) / 200.0;
    final strokeWidth = 11.0 * scale;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..isAntiAlias = true;

    // Matching Stitch viewBox 200x200 radii: Outer r=84, Middle r=66, Inner r=48
    final outerRadius = 84.0 * scale;
    final middleRadius = 66.0 * scale;
    final innerRadius = 48.0 * scale;

    canvas.drawCircle(center, outerRadius, trackPaint);
    canvas.drawCircle(center, middleRadius, trackPaint);
    canvas.drawCircle(center, innerRadius, trackPaint);

    _drawProgressArc(
      canvas: canvas,
      center: center,
      radius: outerRadius,
      progress: highProgress,
      color: _highColor,
      strokeWidth: strokeWidth,
    );
    _drawProgressArc(
      canvas: canvas,
      center: center,
      radius: middleRadius,
      progress: mediumProgress,
      color: _mediumColor,
      strokeWidth: strokeWidth,
    );
    _drawProgressArc(
      canvas: canvas,
      center: center,
      radius: innerRadius,
      progress: lowProgress,
      color: _lowColor,
      strokeWidth: strokeWidth,
    );
  }

  void _drawProgressArc({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double progress,
    required Color color,
    required double strokeWidth,
  }) {
    final clamped = progress.clamp(0.0, 1.0);
    if (clamped <= 0.001) return;

    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * clamped, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _ConcentricPriorityRingsPainter oldDelegate) {
    return oldDelegate.highProgress != highProgress ||
        oldDelegate.mediumProgress != mediumProgress ||
        oldDelegate.lowProgress != lowProgress ||
        oldDelegate.trackColor != trackColor;
  }
}

// ══════════════════════════════════════════════════════════════════════
// MOBILE STACK MODE: Priority-Colored Stacked Card Body + 3-Way Gesture
// ══════════════════════════════════════════════════════════════════════

class _PriorityStackCardBody extends StatelessWidget {
  final _MobileTaskEntry entry;
  final int cardNumber;
  final int totalCards;
  final bool isFront;
  final bool isHeld;

  const _PriorityStackCardBody({
    required this.entry,
    required this.cardNumber,
    required this.totalCards,
    required this.isFront,
    required this.isHeld,
  });

  static const Color _high = Color(0xFFEF4444);
  static const Color _med = Color(0xFFFACC15);
  static const Color _low = Color(0xFF22C55E);

  Color get _cardBg {
    switch (entry.task.priority) {
      case TaskPriority.high:
        return _high;
      case TaskPriority.medium:
        return _med;
      case TaskPriority.low:
        return _low;
    }
  }

  String get _priorityLabel {
    final base = switch (entry.task.priority) {
      TaskPriority.high => 'High',
      TaskPriority.medium => 'Medium',
      TaskPriority.low => 'Low',
    };
    return isHeld ? '$base · Pending' : base;
  }

  @override
  Widget build(BuildContext context) {
    final footerLeft = isFront
        ? 'Swipe ← ↑ →'
        : (cardNumber == 2 ? 'Next up' : 'Queued');

    return Container(
      height: 276,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isFront ? 0.65 : 0.45),
            blurRadius: isFront ? 32 : 20,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Top Row: Neutral Dark Priority Pill + Date Tag
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _cardBg,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _priorityLabel,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                        color: Color(0xFFF5F5F7),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                DateFormat('MMM d').format(entry.eventDate),
                style: const TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ],
          ),

          // Middle: Event Name + Task Title + Description
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.eventTitle.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.7,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                entry.task.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontFamilyFallback: ['Inter', 'Segoe UI', 'sans-serif'],
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                  height: 1.18,
                  letterSpacing: -0.5,
                  color: Colors.black,
                ),
              ),
              if (entry.task.description != null &&
                  entry.task.description!.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  entry.task.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                    color: Colors.black,
                  ),
                ),
              ],
            ],
          ),

          // Bottom Row: Swipe Prompt + Card Counter
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                footerLeft,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              Text(
                'Card $cardNumber/$totalCards',
                style: const TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  fontFeatures: [FontFeature.tabularFigures()],
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThreeWaySwipeDeckCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final VoidCallback onSwipeLeftDelete;
  final VoidCallback onSwipeUpDone;
  final VoidCallback onSwipeRightHold;

  const _ThreeWaySwipeDeckCard({
    super.key,
    required this.child,
    required this.onTap,
    required this.onSwipeLeftDelete,
    required this.onSwipeUpDone,
    required this.onSwipeRightHold,
  });

  @override
  State<_ThreeWaySwipeDeckCard> createState() => _ThreeWaySwipeDeckCardState();
}

class _ThreeWaySwipeDeckCardState extends State<_ThreeWaySwipeDeckCard> {
  Offset _drag = Offset.zero;
  bool _isDragging = false;

  String? get _intentLabel {
    if (!_isDragging) return null;
    if (_drag.dy < -45 && _drag.dy.abs() > _drag.dx.abs()) {
      return '↑ Release to Complete';
    }
    if (_drag.dx < -55) return '← Release to Delete';
    if (_drag.dx > 50) return '→ Release to Hold (Pending)';
    return null;
  }

  void _onPanEnd(DragEndDetails details) {
    final dx = _drag.dx;
    final dy = _drag.dy;
    setState(() => _isDragging = false);

    if (dy < -65 && dy.abs() > dx.abs()) {
      setState(() => _drag = const Offset(0, -340));
      Future.delayed(const Duration(milliseconds: 150), () {
        if (mounted) widget.onSwipeUpDone();
      });
    } else if (dx < -80) {
      setState(() => _drag = const Offset(-400, 0));
      Future.delayed(const Duration(milliseconds: 150), () {
        if (mounted) widget.onSwipeLeftDelete();
      });
    } else if (dx > 65) {
      setState(() => _drag = const Offset(400, 0));
      Future.delayed(const Duration(milliseconds: 150), () {
        if (mounted) widget.onSwipeRightHold();
      });
    } else {
      setState(() => _drag = Offset.zero);
    }
  }

  @override
  Widget build(BuildContext context) {
    final angle = (_drag.dx / 320).clamp(-0.18, 0.18);
    final label = _intentLabel;

    return GestureDetector(
      onTap: widget.onTap,
      onPanStart: (_) => setState(() => _isDragging = true),
      onPanUpdate: (d) {
        setState(() {
          final nextDy = (_drag.dy + d.delta.dy).clamp(-260.0, 40.0);
          _drag = Offset(_drag.dx + d.delta.dx, nextDy);
        });
      },
      onPanEnd: _onPanEnd,
      onPanCancel: () => setState(() {
        _isDragging = false;
        _drag = Offset.zero;
      }),
      child: AnimatedContainer(
        duration: _isDragging
            ? Duration.zero
            : const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        transformAlignment: Alignment.center,
        transform: Matrix4.identity()
          ..translateByDouble(_drag.dx, _drag.dy, 0.0, 1.0)
          ..rotateZ(angle),
        child: Stack(
          children: [
            widget.child,
            if (label != null)
              Positioned(
                top: 16,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════
// MOBILE LIST MODE: 3-Way Swipeable Priority Card Slot
// Swipe Left = Delete (#EF4444), Swipe Up = Done (#22C55E), Swipe Right = Hold (#FACC15)
// ══════════════════════════════════════════════════════════════════════

class _ThreeWaySwipeListSlot extends StatefulWidget {
  final TaskModel task;
  final bool isHeld;
  final bool isDark;
  final Color slotIdleBg;
  final VoidCallback onTap;
  final VoidCallback onReleaseHold;
  final VoidCallback onSwipeLeftDelete;
  final VoidCallback onSwipeUpDone;
  final VoidCallback onSwipeRightToggleHold;

  const _ThreeWaySwipeListSlot({
    super.key,
    required this.task,
    required this.isHeld,
    required this.isDark,
    required this.slotIdleBg,
    required this.onTap,
    required this.onReleaseHold,
    required this.onSwipeLeftDelete,
    required this.onSwipeUpDone,
    required this.onSwipeRightToggleHold,
  });

  @override
  State<_ThreeWaySwipeListSlot> createState() => _ThreeWaySwipeListSlotState();
}

class _ThreeWaySwipeListSlotState extends State<_ThreeWaySwipeListSlot> {
  static const Color _high = Color(0xFFEF4444);
  static const Color _med = Color(0xFFFACC15);
  static const Color _low = Color(0xFF22C55E);
  static const double _heldPinOffset = 76.0;

  double _dx = 0;
  double _dy = 0;
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    _dx = widget.isHeld ? _heldPinOffset : 0;
  }

  @override
  void didUpdateWidget(covariant _ThreeWaySwipeListSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isHeld != widget.isHeld && !_dragging) {
      _dx = widget.isHeld ? _heldPinOffset : 0;
      _dy = 0;
    }
  }

  Color get _priorityColor {
    switch (widget.task.priority) {
      case TaskPriority.high:
        return _high;
      case TaskPriority.medium:
        return _med;
      case TaskPriority.low:
        return _low;
    }
  }

  String get _priorityLabel {
    if (widget.isHeld) return 'Pending';
    switch (widget.task.priority) {
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }

  Color get _slotBackground {
    if (_dy < -24 && _dy.abs() > _dx.abs()) return _low;
    if (_dx < -24) return _high;
    if (_dx > 20 || widget.isHeld) return _med;
    return widget.slotIdleBg;
  }

  void _handlePanEnd(DragEndDetails details) {
    final dx = _dx;
    final dy = _dy;
    setState(() => _dragging = false);

    if (dy < -55 && dy.abs() > dx.abs()) {
      widget.onSwipeUpDone();
      setState(() {
        _dx = widget.isHeld ? _heldPinOffset : 0;
        _dy = 0;
      });
    } else if (dx < -75) {
      widget.onSwipeLeftDelete();
    } else if (dx > 55) {
      if (!widget.isHeld) {
        widget.onSwipeRightToggleHold();
      }
      setState(() {
        _dx = _heldPinOffset;
        _dy = 0;
      });
    } else {
      if (widget.isHeld && dx < 32) {
        widget.onReleaseHold();
        setState(() {
          _dx = 0;
          _dy = 0;
        });
      } else {
        setState(() {
          _dx = widget.isHeld ? _heldPinOffset : 0;
          _dy = 0;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSwipingUp = _dy < -24 && _dy.abs() > _dx.abs();

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        color: _slotBackground,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Background Action Indicators
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: widget.isHeld ? widget.onReleaseHold : null,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.push_pin_rounded,
                            size: 16,
                            color: Colors.black,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.isHeld ? 'HELD' : 'Pending',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isSwipingUp)
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.task_alt_rounded,
                            size: 17,
                            color: Colors.black,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Done',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      )
                    else
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Delete',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.delete_outline_rounded,
                            size: 17,
                            color: Colors.black,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),

            // Foreground Priority-Colored Swipe Card
            GestureDetector(
              onTap: widget.isHeld ? widget.onReleaseHold : widget.onTap,
              onPanStart: (_) => setState(() => _dragging = true),
              onPanUpdate: (d) {
                setState(() {
                  if (d.delta.dy.abs() > d.delta.dx.abs() &&
                      (_dy + d.delta.dy) < -6) {
                    _dy = (_dy + d.delta.dy).clamp(-140.0, 0.0);
                  } else {
                    _dx = (_dx + d.delta.dx).clamp(-220.0, 160.0);
                  }
                });
              },
              onPanEnd: _handlePanEnd,
              onPanCancel: () => setState(() {
                _dragging = false;
                _dx = widget.isHeld ? _heldPinOffset : 0;
                _dy = 0;
              }),
              child: AnimatedContainer(
                duration: _dragging
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                transform: Matrix4.identity()
                  ..translateByDouble(_dx, _dy, 0.0, 1.0),
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _priorityColor,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Neutral Dark Priority Pill + Colored Dot
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.isHeld)
                                const Icon(
                                  Icons.schedule_rounded,
                                  size: 13,
                                  color: Color(0xFFF5F5F7),
                                )
                              else
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: _priorityColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              const SizedBox(width: 6),
                              Text(
                                _priorityLabel,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.3,
                                  color: Color(0xFFF5F5F7),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.isHeld ? 'Pinned right' : 'Swipe ← ↑ →',
                              style: const TextStyle(
                                fontFamily: 'Space Grotesk',
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            if (widget.isHeld) ...[
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: widget.onTap,
                                child: const Icon(
                                  Icons.edit_outlined,
                                  size: 15,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.task.title,
                      style: const TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontFamilyFallback: ['Inter', 'Segoe UI', 'sans-serif'],
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        color: Colors.black,
                      ),
                    ),
                    if (widget.task.description != null &&
                        widget.task.description!.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        widget.task.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
