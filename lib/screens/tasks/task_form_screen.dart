import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/event_model.dart';
import '../../models/task_model.dart';
import '../../providers/event_provider.dart';
import '../../providers/task_provider.dart';

class TaskFormScreen extends StatefulWidget {
  final String eventId;
  final TaskModel? task;

  const TaskFormScreen({super.key, required this.eventId, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late TaskPriority _selectedPriority;
  late String _selectedEventId;

  // Stitch Pure Obsidian & Luminous tokens
  static const Color _brandPrimary = Color(0xFF4D41DF);
  static const Color _brandAccent = Color(0xFF6C63FF);
  static const Color _priorityHigh = Color(0xFFEF4444);
  static const Color _priorityMedium = Color(0xFFFACC15);
  static const Color _priorityLow = Color(0xFF22C55E);

  static const Color _darkBg = Color(0xFF000000);
  static const Color _darkSurfaceContainer = Color(0xFF141417);
  static const Color _darkSurfaceHigh = Color(0xFF1D1D21);
  static const Color _darkOnSurface = Color(0xFFF5F5F7);
  static const Color _darkOnSurfaceVariant = Color(0xFFA1A1AA);

  static const Color _lightBg = Color(0xFFF8F9FF);
  static const Color _lightSurfaceContainer = Color(0xFFE5EEFF);
  static const Color _lightSurfaceHigh = Color(0xFFDCE8FF);
  static const Color _lightOnSurface = Color(0xFF0B1C30);
  static const Color _lightOnSurfaceVariant = Color(0xFF475569);

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _descController = TextEditingController(
      text: widget.task?.description ?? '',
    );
    _selectedPriority = widget.task?.priority ?? TaskPriority.medium;
    _selectedEventId = widget.task?.eventId ?? widget.eventId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  String _resolveEventId(List<EventModel> events) {
    if (_selectedEventId.isNotEmpty &&
        (events.isEmpty || events.any((e) => e.id == _selectedEventId))) {
      return _selectedEventId;
    }
    if (widget.eventId.isNotEmpty &&
        events.any((e) => e.id == widget.eventId)) {
      return widget.eventId;
    }
    if (events.isNotEmpty) {
      return events.first.id;
    }
    return _selectedEventId;
  }

  void _save(List<EventModel> events) {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a task title')),
      );
      return;
    }

    final targetEventId = _resolveEventId(events);
    if (targetEventId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Create an event in the Calendar tab first'),
        ),
      );
      return;
    }

    final description = _descController.text.trim().isEmpty
        ? null
        : _descController.text.trim();
    final provider = context.read<TaskProvider>();

    if (_isEditing) {
      final updated = widget.task!.copyWith(
        eventId: targetEventId,
        title: title,
        description: description,
        priority: _selectedPriority,
      );
      provider.updateTask(updated);
    } else {
      provider.createTask(
        eventId: targetEventId,
        title: title,
        description: description,
        priority: _selectedPriority,
      );
    }

    Navigator.pop(context);
  }

  void _deleteTask() {
    if (!_isEditing) return;
    context.read<TaskProvider>().deleteTask(widget.task!.id);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final events = context.watch<EventProvider>().allEvents;
    final effectiveEventId = _resolveEventId(events);

    final bgColor = isDark ? _darkBg : _lightBg;
    final containerColor = isDark
        ? _darkSurfaceContainer
        : _lightSurfaceContainer;
    final dropdownPopupColor = isDark ? _darkSurfaceHigh : _lightSurfaceHigh;
    final onSurface = isDark ? _darkOnSurface : _lightOnSurface;
    final onSurfaceVariant = isDark
        ? _darkOnSurfaceVariant
        : _lightOnSurfaceVariant;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Column(
              children: [
                // Stitch Minimalist No-Line Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _HeaderIconButton(
                        icon: Icons.close_rounded,
                        backgroundColor: containerColor,
                        iconColor: onSurface,
                        tooltip: 'Close',
                        onTap: () => Navigator.pop(context),
                      ),
                      Text(
                        _isEditing ? 'Edit Task' : 'New Task',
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
                      if (_isEditing)
                        _HeaderIconButton(
                          icon: Icons.delete_outline_rounded,
                          backgroundColor: containerColor,
                          iconColor: _priorityHigh,
                          tooltip: 'Delete task',
                          onTap: _deleteTask,
                        )
                      else
                        const SizedBox(width: 36, height: 36),
                    ],
                  ),
                ),

                // Form Body
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Task Title
                        _buildFieldLabel('Task Title', onSurfaceVariant),
                        const SizedBox(height: 8),
                        _buildTonalTextField(
                          controller: _titleController,
                          autofocus: !_isEditing,
                          hintText: 'e.g., Audit design contrast',
                          fillColor: containerColor,
                          textColor: onSurface,
                          hintColor: onSurfaceVariant,
                          maxLines: 1,
                        ),

                        // Linked Event selector (when events are available)
                        if (events.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          _buildFieldLabel(
                            _linkedEventSectionLabel(events, effectiveEventId),
                            onSurfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: containerColor,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value:
                                    events.any((e) => e.id == effectiveEventId)
                                    ? effectiveEventId
                                    : events.first.id,
                                isExpanded: true,
                                dropdownColor: dropdownPopupColor,
                                borderRadius: BorderRadius.circular(16),
                                icon: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: onSurfaceVariant,
                                ),
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontFamilyFallback: const [
                                    'Segoe UI',
                                    'Roboto',
                                    'sans-serif',
                                  ],
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: onSurface,
                                ),
                                items: events.map((event) {
                                  final evColor = _parseEventColor(event.color);
                                  return DropdownMenuItem<String>(
                                    value: event.id,
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 10,
                                          height: 10,
                                          decoration: BoxDecoration(
                                            color: evColor,
                                            borderRadius: BorderRadius.circular(
                                              3,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            event.title,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          _formatEventDateTag(event.date),
                                          style: TextStyle(
                                            fontFamily: 'Space Grotesk',
                                            fontFamilyFallback: const [
                                              'Inter',
                                              'sans-serif',
                                            ],
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedEventId = val);
                                  }
                                },
                              ),
                            ),
                          ),
                        ],

                        // Description
                        const SizedBox(height: 20),
                        _buildFieldLabel(
                          'Description (optional)',
                          onSurfaceVariant,
                        ),
                        const SizedBox(height: 8),
                        _buildTonalTextField(
                          controller: _descController,
                          autofocus: false,
                          hintText: 'Add details or acceptance criteria...',
                          fillColor: containerColor,
                          textColor: onSurface,
                          hintColor: onSurfaceVariant,
                          maxLines: 3,
                        ),

                        // Priority Selector (Solid fill when active, Neutral tonal + dot when inactive)
                        const SizedBox(height: 22),
                        _buildFieldLabel('Priority', onSurfaceVariant),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _buildPriorityOption(
                              priority: TaskPriority.low,
                              label: 'Low',
                              priorityColor: _priorityLow,
                              inactiveBg: containerColor,
                              inactiveText: onSurface,
                            ),
                            const SizedBox(width: 8),
                            _buildPriorityOption(
                              priority: TaskPriority.medium,
                              label: 'Medium',
                              priorityColor: _priorityMedium,
                              inactiveBg: containerColor,
                              inactiveText: onSurface,
                            ),
                            const SizedBox(width: 8),
                            _buildPriorityOption(
                              priority: TaskPriority.high,
                              label: 'High',
                              priorityColor: _priorityHigh,
                              inactiveBg: containerColor,
                              inactiveText: onSurface,
                            ),
                          ],
                        ),

                        const SizedBox(height: 28),

                        // Primary Submit Button
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: Material(
                            color: _brandPrimary,
                            borderRadius: BorderRadius.circular(16),
                            child: InkWell(
                              onTap: () => _save(events),
                              borderRadius: BorderRadius.circular(16),
                              child: Center(
                                child: Text(
                                  _isEditing ? 'Save Task' : 'Add Task',
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontFamilyFallback: [
                                      'Segoe UI',
                                      'Roboto',
                                      'sans-serif',
                                    ],
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.4,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'Inter',
        fontFamilyFallback: const ['Segoe UI', 'Roboto', 'sans-serif'],
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: color,
      ),
    );
  }

  Widget _buildTonalTextField({
    required TextEditingController controller,
    required bool autofocus,
    required String hintText,
    required Color fillColor,
    required Color textColor,
    required Color hintColor,
    required int maxLines,
  }) {
    return TextField(
      controller: controller,
      autofocus: autofocus,
      maxLines: maxLines,
      textCapitalization: TextCapitalization.sentences,
      style: TextStyle(
        fontFamily: 'Inter',
        fontFamilyFallback: const ['Segoe UI', 'Roboto', 'sans-serif'],
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: textColor,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          color: hintColor,
        ),
        filled: true,
        fillColor: fillColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _brandAccent, width: 2),
        ),
      ),
    );
  }

  Widget _buildPriorityOption({
    required TaskPriority priority,
    required String label,
    required Color priorityColor,
    required Color inactiveBg,
    required Color inactiveText,
  }) {
    final isSelected = _selectedPriority == priority;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _selectedPriority = priority),
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? priorityColor : inactiveBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.black : priorityColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: const [
                      'Segoe UI',
                      'Roboto',
                      'sans-serif',
                    ],
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                    color: isSelected ? Colors.black : inactiveText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _linkedEventSectionLabel(List<EventModel> events, String selectedId) {
    final idx = events.indexWhere((e) => e.id == selectedId);
    if (idx == -1) return 'Linked Event';
    final tag = _formatEventDateTag(events[idx].date);
    return 'Linked Event ($tag)';
  }

  String _formatEventDateTag(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    if (target == today) return 'Today';
    if (target == today.add(const Duration(days: 1))) return 'Tomorrow';
    return DateFormat('MMM d').format(date);
  }

  Color _parseEventColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return _brandAccent;
    }
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, size: 18, color: iconColor),
          ),
        ),
      ),
    );
  }
}
