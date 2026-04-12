import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';

class TaskProvider extends ChangeNotifier {
  final TaskService _taskService;

  List<TaskModel> _allTasks = [];
  List<TaskModel> _eventTasks = [];
  String? _currentEventId;
  bool _isLoading = false;
  String? _error;

  TaskProvider(this._taskService);

  // ── Getters ──────────────────────────────────────────────────────

  List<TaskModel> get allTasks => _allTasks;
  List<TaskModel> get eventTasks => _eventTasks;
  String? get currentEventId => _currentEventId;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get completedCount =>
      _eventTasks.where((t) => t.isCompleted).length;
  int get pendingCount =>
      _eventTasks.where((t) => !t.isCompleted).length;

  /// Get tasks for a given event
  List<TaskModel> tasksForEvent(String eventId) {
    return _allTasks.where((t) => t.eventId == eventId).toList();
  }

  /// Get completed task count for a given event
  int completedCountForEvent(String eventId) {
    final tasks = tasksForEvent(eventId);
    if (tasks.isEmpty) return 0;
    return tasks.where((t) => t.isCompleted).length;
  }

  /// Get total task count for a given event
  int taskCountForEvent(String eventId) {
    return tasksForEvent(eventId).length;
  }

  // ── Load All Tasks ───────────────────────────────────────────────

  Future<void> loadAllTasks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _allTasks = await _taskService.getAllTasks();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // ── Load Tasks For Event ─────────────────────────────────────────

  Future<void> loadTasksForEvent(String eventId) async {
    _currentEventId = eventId;
    _isLoading = true;
    notifyListeners();

    try {
      _eventTasks = await _taskService.getTasksByEventId(eventId);
    } catch (e) {
      _error = e.toString();
      _eventTasks = _allTasks.where((t) => t.eventId == eventId).toList();
    }

    _isLoading = false;
    notifyListeners();
  }

  // ── Create Task ──────────────────────────────────────────────────

  Future<void> createTask({
    required String eventId,
    required String title,
    String? description,
    TaskPriority priority = TaskPriority.medium,
  }) async {
    final task = TaskModel(
      eventId: eventId,
      title: title,
      description: description,
      priority: priority,
    );

    try {
      final created = await _taskService.createTask(task);
      _allTasks.add(created);
      if (_currentEventId == eventId) {
        _eventTasks.add(created);
      }
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // ── Update Task ──────────────────────────────────────────────────

  Future<void> updateTask(TaskModel task) async {
    try {
      final updated = await _taskService.updateTask(task);
      final index = _allTasks.indexWhere((t) => t.id == updated.id);
      if (index != -1) _allTasks[index] = updated;
      final eventIndex = _eventTasks.indexWhere((t) => t.id == updated.id);
      if (eventIndex != -1) _eventTasks[eventIndex] = updated;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // ── Toggle Complete ──────────────────────────────────────────────

  Future<void> toggleComplete(TaskModel task) async {
    try {
      final updated = await _taskService.toggleComplete(task);
      final index = _allTasks.indexWhere((t) => t.id == updated.id);
      if (index != -1) _allTasks[index] = updated;
      final eventIndex = _eventTasks.indexWhere((t) => t.id == updated.id);
      if (eventIndex != -1) _eventTasks[eventIndex] = updated;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // ── Delete Task ──────────────────────────────────────────────────

  Future<void> deleteTask(String id) async {
    try {
      await _taskService.deleteTask(id);
      _allTasks.removeWhere((t) => t.id == id);
      _eventTasks.removeWhere((t) => t.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
