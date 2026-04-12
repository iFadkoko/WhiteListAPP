import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../services/event_service.dart';

class EventProvider extends ChangeNotifier {
  final EventService _eventService;

  List<EventModel> _allEvents = [];
  List<EventModel> _selectedDateEvents = [];
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  String? _error;

  EventProvider(this._eventService);

  // ── Getters ──────────────────────────────────────────────────────

  List<EventModel> get allEvents => _allEvents;
  List<EventModel> get selectedDateEvents => _selectedDateEvents;
  DateTime get selectedDate => _selectedDate;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Get event count for a given day (used by calendar markers)
  int eventCountForDay(DateTime day) {
    final dateStr = day.toIso8601String().split('T').first;
    return _allEvents
        .where((e) => e.date.toIso8601String().split('T').first == dateStr)
        .length;
  }

  /// Get events for a given day
  List<EventModel> eventsForDay(DateTime day) {
    final dateStr = day.toIso8601String().split('T').first;
    return _allEvents
        .where((e) => e.date.toIso8601String().split('T').first == dateStr)
        .toList();
  }

  // ── Load All Events ─────────────────────────────────────────────

  Future<void> loadAllEvents() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _allEvents = await _eventService.getAllEvents();
      _filterEventsForSelectedDate();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // ── Select Date ──────────────────────────────────────────────────

  void selectDate(DateTime date) {
    _selectedDate = date;
    _filterEventsForSelectedDate();
    notifyListeners();
  }

  void _filterEventsForSelectedDate() {
    final dateStr = _selectedDate.toIso8601String().split('T').first;
    _selectedDateEvents = _allEvents
        .where((e) => e.date.toIso8601String().split('T').first == dateStr)
        .toList();
  }

  // ── Create Event ─────────────────────────────────────────────────

  Future<void> createEvent({
    required String title,
    String? description,
    DateTime? date,
    String color = '#6C63FF',
  }) async {
    final event = EventModel(
      title: title,
      description: description,
      date: date ?? _selectedDate,
      color: color,
    );

    try {
      final created = await _eventService.createEvent(event);
      _allEvents.add(created);
      _filterEventsForSelectedDate();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // ── Update Event ─────────────────────────────────────────────────

  Future<void> updateEvent(EventModel event) async {
    try {
      final updated = await _eventService.updateEvent(event);
      final index = _allEvents.indexWhere((e) => e.id == updated.id);
      if (index != -1) {
        _allEvents[index] = updated;
        _filterEventsForSelectedDate();
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // ── Delete Event ─────────────────────────────────────────────────

  Future<void> deleteEvent(String id) async {
    try {
      await _eventService.deleteEvent(id);
      _allEvents.removeWhere((e) => e.id == id);
      _filterEventsForSelectedDate();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
