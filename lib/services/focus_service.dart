import '../models/focus_session_model.dart';
import 'supabase_service.dart';
import 'local_storage_service.dart';

class FocusService {
  final SupabaseService _supabaseService;
  final LocalStorageService _localStorage;

  FocusService(this._supabaseService, this._localStorage);

  bool get _useSupabase =>
      _supabaseService.isInitialized && _localStorage.isSyncEnabled;

  // ── Get Sessions ─────────────────────────────────────────────────

  Future<List<FocusSessionModel>> getSessions() async {
    if (_useSupabase) {
      try {
        final response = await _supabaseService.client!
            .from('focus_sessions')
            .select()
            .order('started_at', ascending: false);
        final sessions = (response as List)
            .map((e) => FocusSessionModel.fromMap(e))
            .toList();
        await _localStorage.saveFocusSessions(sessions);
        return sessions;
      } catch (e) {
        return _localStorage.getFocusSessions();
      }
    }
    return _localStorage.getFocusSessions();
  }

  // ── Get Today's Sessions ─────────────────────────────────────────

  Future<List<FocusSessionModel>> getTodaySessions() async {
    final today = DateTime.now();
    final sessions = await getSessions();
    return sessions.where((s) {
      return s.startedAt.year == today.year &&
          s.startedAt.month == today.month &&
          s.startedAt.day == today.day;
    }).toList();
  }

  // ── Save Session ─────────────────────────────────────────────────

  Future<FocusSessionModel> saveSession(FocusSessionModel session) async {
    await _localStorage.addFocusSession(session);

    if (_useSupabase) {
      try {
        await _supabaseService.client!
            .from('focus_sessions')
            .insert(session.toMap());
      } catch (e) {
        // Saved locally
      }
    }
    return session;
  }
}
