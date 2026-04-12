import '../models/task_model.dart';
import 'supabase_service.dart';
import 'local_storage_service.dart';

class TaskService {
  final SupabaseService _supabaseService;
  final LocalStorageService _localStorage;

  TaskService(this._supabaseService, this._localStorage);

  bool get _useSupabase =>
      _supabaseService.isInitialized && _localStorage.isSyncEnabled;

  // ── Get All Tasks ────────────────────────────────────────────────

  Future<List<TaskModel>> getAllTasks() async {
    if (_useSupabase) {
      try {
        final response = await _supabaseService.client!
            .from('tasks')
            .select()
            .order('created_at', ascending: true);
        final tasks =
            (response as List).map((e) => TaskModel.fromMap(e)).toList();
        await _localStorage.saveTasks(tasks);
        return tasks;
      } catch (e) {
        return _localStorage.getTasks();
      }
    }
    return _localStorage.getTasks();
  }

  // ── Get Tasks By Event ──────────────────────────────────────────

  Future<List<TaskModel>> getTasksByEventId(String eventId) async {
    if (_useSupabase) {
      try {
        final response = await _supabaseService.client!
            .from('tasks')
            .select()
            .eq('event_id', eventId)
            .order('created_at', ascending: true);
        return (response as List).map((e) => TaskModel.fromMap(e)).toList();
      } catch (e) {
        final allTasks = _localStorage.getTasks();
        return allTasks.where((t) => t.eventId == eventId).toList();
      }
    }
    final allTasks = _localStorage.getTasks();
    return allTasks.where((t) => t.eventId == eventId).toList();
  }

  // ── Create Task ──────────────────────────────────────────────────

  Future<TaskModel> createTask(TaskModel task) async {
    await _localStorage.addTask(task);

    if (_useSupabase) {
      try {
        await _supabaseService.client!.from('tasks').insert(task.toMap());
      } catch (e) {
        // Saved locally, will sync later
      }
    }
    return task;
  }

  // ── Update Task ──────────────────────────────────────────────────

  Future<TaskModel> updateTask(TaskModel task) async {
    final updated = task.copyWith(updatedAt: DateTime.now());
    await _localStorage.updateTask(updated);

    if (_useSupabase) {
      try {
        await _supabaseService.client!
            .from('tasks')
            .update(updated.toMap())
            .eq('id', updated.id);
      } catch (e) {
        // Saved locally, will sync later
      }
    }
    return updated;
  }

  // ── Delete Task ──────────────────────────────────────────────────

  Future<void> deleteTask(String id) async {
    await _localStorage.deleteTask(id);

    if (_useSupabase) {
      try {
        await _supabaseService.client!.from('tasks').delete().eq('id', id);
      } catch (e) {
        // Deleted locally
      }
    }
  }

  // ── Toggle Complete ──────────────────────────────────────────────

  Future<TaskModel> toggleComplete(TaskModel task) async {
    return updateTask(task.copyWith(isCompleted: !task.isCompleted));
  }
}
