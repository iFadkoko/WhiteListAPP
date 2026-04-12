import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/supabase_config_model.dart';
import '../models/task_model.dart';
import '../models/event_model.dart';
import '../models/focus_session_model.dart';

class LocalStorageService {
  static const String _supabaseUrlKey = 'supabase_url';
  static const String _supabaseAnonKeyKey = 'supabase_anon_key';
  static const String _eventsKey = 'local_events';
  static const String _tasksKey = 'local_tasks';
  static const String _focusSessionsKey = 'local_focus_sessions';
  static const String _themeKey = 'theme_mode';
  static const String _syncEnabledKey = 'sync_enabled';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ── Supabase Config ──────────────────────────────────────────────

  Future<SupabaseConfigModel> getSupabaseConfig() async {
    final url = _prefs.getString(_supabaseUrlKey) ?? '';
    final anonKey = _prefs.getString(_supabaseAnonKeyKey) ?? '';
    return SupabaseConfigModel(url: url, anonKey: anonKey);
  }

  Future<void> saveSupabaseConfig(SupabaseConfigModel config) async {
    await _prefs.setString(_supabaseUrlKey, config.url);
    await _prefs.setString(_supabaseAnonKeyKey, config.anonKey);
  }

  Future<void> clearSupabaseConfig() async {
    await _prefs.remove(_supabaseUrlKey);
    await _prefs.remove(_supabaseAnonKeyKey);
  }

  // ── Theme ────────────────────────────────────────────────────────

  bool get isDarkMode => _prefs.getBool(_themeKey) ?? true;

  Future<void> setDarkMode(bool value) async {
    await _prefs.setBool(_themeKey, value);
  }

  // ── Sync ─────────────────────────────────────────────────────────

  bool get isSyncEnabled => _prefs.getBool(_syncEnabledKey) ?? false;

  Future<void> setSyncEnabled(bool value) async {
    await _prefs.setBool(_syncEnabledKey, value);
  }

  // ── Events (Local Cache) ─────────────────────────────────────────

  List<EventModel> getEvents() {
    final jsonString = _prefs.getString(_eventsKey);
    if (jsonString == null) return [];
    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((e) => EventModel.fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveEvents(List<EventModel> events) async {
    final jsonString = json.encode(events.map((e) => e.toMap()).toList());
    await _prefs.setString(_eventsKey, jsonString);
  }

  Future<void> addEvent(EventModel event) async {
    final events = getEvents();
    events.add(event);
    await saveEvents(events);
  }

  Future<void> updateEvent(EventModel event) async {
    final events = getEvents();
    final index = events.indexWhere((e) => e.id == event.id);
    if (index != -1) {
      events[index] = event;
      await saveEvents(events);
    }
  }

  Future<void> deleteEvent(String id) async {
    final events = getEvents();
    events.removeWhere((e) => e.id == id);
    await saveEvents(events);
    // Also delete tasks belonging to this event
    final tasks = getTasks();
    tasks.removeWhere((t) => t.eventId == id);
    await saveTasks(tasks);
  }

  // ── Tasks (Local Cache) ──────────────────────────────────────────

  List<TaskModel> getTasks() {
    final jsonString = _prefs.getString(_tasksKey);
    if (jsonString == null) return [];
    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((e) => TaskModel.fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveTasks(List<TaskModel> tasks) async {
    final jsonString = json.encode(tasks.map((t) => t.toMap()).toList());
    await _prefs.setString(_tasksKey, jsonString);
  }

  Future<void> addTask(TaskModel task) async {
    final tasks = getTasks();
    tasks.add(task);
    await saveTasks(tasks);
  }

  Future<void> updateTask(TaskModel task) async {
    final tasks = getTasks();
    final index = tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      tasks[index] = task;
      await saveTasks(tasks);
    }
  }

  Future<void> deleteTask(String id) async {
    final tasks = getTasks();
    tasks.removeWhere((t) => t.id == id);
    await saveTasks(tasks);
  }

  // ── Focus Sessions (Local Cache) ─────────────────────────────────

  List<FocusSessionModel> getFocusSessions() {
    final jsonString = _prefs.getString(_focusSessionsKey);
    if (jsonString == null) return [];
    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList
        .map((e) => FocusSessionModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveFocusSessions(List<FocusSessionModel> sessions) async {
    final jsonString = json.encode(sessions.map((s) => s.toMap()).toList());
    await _prefs.setString(_focusSessionsKey, jsonString);
  }

  Future<void> addFocusSession(FocusSessionModel session) async {
    final sessions = getFocusSessions();
    sessions.add(session);
    await saveFocusSessions(sessions);
  }
}
