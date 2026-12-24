import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/event_model.dart';
import '../../providers/event_provider.dart';
import '../../theme/app_colors.dart';

/// Shared "Pure Obsidian / Luminous" tonal surface scale used by the
/// Calendar, Event Detail and Event Form screens (No-Line rule: hierarchy
/// comes from tonal shifts, never from 1px borders).
class EventTones {
  final bool isDark;
  const EventTones._(this.isDark);

  factory EventTones.of(BuildContext context) =>
      EventTones._(Theme.of(context).brightness == Brightness.dark);

  /// Solid filled primary action (Stitch `bg-light-primary`).
  static const Color action = Color(0xFF4D41DF);
  static const Color onAction = Color(0xFFFFFFFF);

  Color get bg => isDark ? const Color(0xFF000000) : const Color(0xFFF8F9FF);
  Color get low => isDark ? const Color(0xFF0D0D0F) : const Color(0xFFEFF4FF);
  Color get container => isDark ? const Color(0xFF141417) : const Color(0xFFE5EEFF);
  Color get high => isDark ? const Color(0xFF1D1D21) : const Color(0xFFDCE8FF);
  Color get highest => isDark ? const Color(0xFF27272C) : const Color(0xFFD3E4FE);
  Color get onSurface => isDark ? const Color(0xFFF5F5F7) : const Color(0xFF0B1C30);
  Color get variant => isDark ? const Color(0xFFA1A1AA) : const Color(0xFF475569);

  TextStyle headline(double size, {FontWeight weight = FontWeight.w700, Color? color, double spacing = -0.3}) =>
      GoogleFonts.spaceGrotesk(fontSize: size, fontWeight: weight, color: color ?? onSurface, letterSpacing: spacing);

  TextStyle mono(double size, {FontWeight weight = FontWeight.w600, Color? color}) =>
      GoogleFonts.spaceGrotesk(fontSize: size, fontWeight: weight, color: color ?? variant, letterSpacing: 0.2);

  TextStyle body(double size, {FontWeight weight = FontWeight.w400, Color? color}) =>
      GoogleFonts.inter(fontSize: size, fontWeight: weight, color: color ?? onSurface);

  TextStyle label({Color? color}) =>
      GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: color ?? variant);

  static Color parse(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppColors.primary;
    }
  }
}

/// Small tonal square icon button used in page headers.
class EventIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  const EventIconButton({super.key, required this.icon, required this.onTap, this.tooltip});

  @override
  Widget build(BuildContext context) {
    final t = EventTones.of(context);
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: t.container,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(width: 40, height: 40, child: Icon(icon, size: 18, color: t.onSurface)),
        ),
      ),
    );
  }
}

/// Solid primary rounded-rect button (optionally with leading icon).
class EventPrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final bool expand;
  const EventPrimaryButton({super.key, required this.label, required this.onTap, this.icon, this.expand = false});

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: EventTones.onAction),
          const SizedBox(width: 8),
        ],
        Text(label, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.3, color: EventTones.onAction)),
      ],
    );
    return Material(
      color: EventTones.action,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13), child: child),
      ),
    );
  }
}

class EventFormScreen extends StatefulWidget {
  final EventModel? event;
  final DateTime? initialDate;

  const EventFormScreen({super.key, this.event, this.initialDate});

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late DateTime _selectedDate;
  late String _selectedColor;

  bool get _isEditing => widget.event != null;

  static const _colorOptions = [
    '#6C63FF', '#FF6B6B', '#00D9A6', '#FFB74D',
    '#448AFF', '#E040FB', '#FF5252', '#69F0AE',
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.event?.title ?? '');
    _descController = TextEditingController(text: widget.event?.description ?? '');
    _selectedDate = widget.event?.date ?? widget.initialDate ?? DateTime.now();
    _selectedColor = widget.event?.color ?? '#6C63FF';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final t = EventTones.of(context);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: AppColors.primary, surface: t.container),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _save() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter an event title')));
      return;
    }

    final provider = context.read<EventProvider>();

    if (_isEditing) {
      final updated = widget.event!.copyWith(
        title: _titleController.text.trim(),
        description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
        date: _selectedDate,
        color: _selectedColor,
      );
      provider.updateEvent(updated);
    } else {
      provider.createEvent(
        title: _titleController.text.trim(),
        description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
        date: _selectedDate,
        color: _selectedColor,
      );
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = EventTones.of(context);

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 600;
            final form = _buildForm(t);
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 32 : 20, vertical: isDesktop ? 32 : 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isDesktop ? 560 : double.infinity),
                  child: isDesktop
                      ? Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(color: t.low, borderRadius: BorderRadius.circular(24)),
                          child: form,
                        )
                      : form,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildForm(EventTones t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            EventIconButton(icon: Icons.close_rounded, tooltip: 'Close', onTap: () => Navigator.pop(context)),
            Expanded(
              child: Text(
                _isEditing ? 'Edit Event' : 'New Event',
                textAlign: TextAlign.center,
                style: t.headline(18, weight: FontWeight.w600, spacing: -0.2),
              ),
            ),
            const SizedBox(width: 40),
          ],
        ),
        const SizedBox(height: 28),

        _label(t, 'Event Title'),
        const SizedBox(height: 6),
        TextField(
          controller: _titleController,
          autofocus: !_isEditing,
          textCapitalization: TextCapitalization.sentences,
          style: t.body(16),
          decoration: _inputDecoration(t, 'e.g., Deep Work Sprint'),
        ),

        const SizedBox(height: 18),
        _label(t, 'Description (optional)'),
        const SizedBox(height: 6),
        TextField(
          controller: _descController,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          style: t.body(14),
          decoration: _inputDecoration(t, 'Add details...'),
        ),

        const SizedBox(height: 18),
        _label(t, 'Date'),
        const SizedBox(height: 6),
        Material(
          color: t.container,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(Icons.calendar_today_rounded, size: 18, color: t.variant),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(DateFormat('EEEE, d MMMM yyyy').format(_selectedDate), style: t.mono(14, color: t.onSurface)),
                  ),
                  Icon(Icons.expand_more_rounded, size: 20, color: t.variant),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 18),
        _label(t, 'Event Color'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: _colorOptions.map((hex) {
            final color = EventTones.parse(hex);
            final isSelected = _selectedColor.toUpperCase() == hex;
            return Semantics(
              button: true,
              selected: isSelected,
              label: 'Event color $hex',
              child: GestureDetector(
                onTap: () => setState(() => _selectedColor = hex),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  curve: Curves.easeOut,
                  width: 36,
                  height: 36,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: isSelected ? t.onSurface : Colors.transparent, width: 2),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                    child: isSelected ? const Icon(Icons.check_rounded, size: 16, color: Colors.black) : null,
                  ),
                ),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 28),
        EventPrimaryButton(
          label: _isEditing ? 'Save Changes' : 'Save Event',
          onTap: _save,
          expand: true,
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(EventTones t, String hint) {
    const radius = BorderRadius.all(Radius.circular(12));
    return InputDecoration(
      hintText: hint,
      hintStyle: t.body(14, color: t.variant),
      filled: true,
      fillColor: t.container,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: const OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none),
      enabledBorder: const OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none),
      focusedBorder: const OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: AppColors.primary, width: 2)),
    );
  }

  Widget _label(EventTones t, String text) => Text(text, style: t.label());
}
