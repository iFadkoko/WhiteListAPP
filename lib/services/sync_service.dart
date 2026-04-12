import '../models/task_model.dart';
import '../models/event_model.dart';
import '../models/focus_session_model.dart';
import 'supabase_service.dart';
import 'local_storage_service.dart';

class SyncService {
  final SupabaseService _supabaseService;
  final LocalStorageService _localStorage;

  SyncService(this._supabaseService, this._localStorage);

  bool get canSync =>
      _supabaseService.isInitialized && _localStorage.isSyncEnabled;

  /// Sync all local data to Supabase (upload local → remote)
  Future<SyncResult> syncToRemote() async {
    if (!canSync) return SyncResult(success: false, message: 'Sync not available');

    int eventsSynced = 0;
    int tasksSynced = 0;
    int sessionsSynced = 0;

    try {
      // Sync events
      final localEvents = _localStorage.getEvents();
      for (final event in localEvents) {
        try {
          await _supabaseService.client!
              .from('events')
              .upsert(event.toMap(), onConflict: 'id');
          eventsSynced++;
        } catch (e) {
          // Skip individual failures
        }
      }

      // Sync tasks
      final localTasks = _localStorage.getTasks();
      for (final task in localTasks) {
        try {
          await _supabaseService.client!
              .from('tasks')
              .upsert(task.toMap(), onConflict: 'id');
          tasksSynced++;
        } catch (e) {
          // Skip individual failures
        }
      }

      // Sync focus sessions
      final localSessions = _localStorage.getFocusSessions();
      for (final session in localSessions) {
        try {
          await _supabaseService.client!
              .from('focus_sessions')
              .upsert(session.toMap(), onConflict: 'id');
          sessionsSynced++;
        } catch (e) {
          // Skip individual failures
        }
      }

      return SyncResult(
        success: true,
        message: 'Synced $eventsSynced events, $tasksSynced tasks, $sessionsSynced sessions',
      );
    } catch (e) {
      return SyncResult(success: false, message: 'Sync failed: $e');
    }
  }

  /// Sync all remote data from Supabase (download remote → local)
  Future<SyncResult> syncFromRemote() async {
    if (!canSync) return SyncResult(success: false, message: 'Sync not available');

    try {
      // Download events
      final eventsResponse = await _supabaseService.client!
          .from('events')
          .select()
          .order('date', ascending: true);
      final remoteEvents =
          (eventsResponse as List).map((e) => EventModel.fromMap(e)).toList();
      await _localStorage.saveEvents(remoteEvents);

      // Download tasks
      final tasksResponse = await _supabaseService.client!
          .from('tasks')
          .select()
          .order('created_at', ascending: true);
      final remoteTasks =
          (tasksResponse as List).map((e) => TaskModel.fromMap(e)).toList();
      await _localStorage.saveTasks(remoteTasks);

      // Download focus sessions
      final sessionsResponse = await _supabaseService.client!
          .from('focus_sessions')
          .select()
          .order('started_at', ascending: false);
      final remoteSessions = (sessionsResponse as List)
          .map((e) => FocusSessionModel.fromMap(e))
          .toList();
      await _localStorage.saveFocusSessions(remoteSessions);

      return SyncResult(
        success: true,
        message: 'Downloaded ${remoteEvents.length} events, ${remoteTasks.length} tasks, ${remoteSessions.length} sessions',
      );
    } catch (e) {
      return SyncResult(success: false, message: 'Sync failed: $e');
    }
  }

  /// Full two-way sync (upload then download)
  Future<SyncResult> fullSync() async {
    final uploadResult = await syncToRemote();
    if (!uploadResult.success) return uploadResult;

    final downloadResult = await syncFromRemote();
    return SyncResult(
      success: downloadResult.success,
      message: '${uploadResult.message} | ${downloadResult.message}',
    );
  }
}

class SyncResult {
  final bool success;
  final String message;

  SyncResult({required this.success, required this.message});
}
