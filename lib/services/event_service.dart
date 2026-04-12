import '../models/event_model.dart';
import 'supabase_service.dart';
import 'local_storage_service.dart';

class EventService {
  final SupabaseService _supabaseService;
  final LocalStorageService _localStorage;

  EventService(this._supabaseService, this._localStorage);

  bool get _useSupabase =>
      _supabaseService.isInitialized && _localStorage.isSyncEnabled;

  // ── Get All Events ──────────────────────────────────────────────

  Future<List<EventModel>> getAllEvents() async {
    if (_useSupabase) {
      try {
        final response = await _supabaseService.client!
            .from('events')
            .select()
            .order('date', ascending: true);
        final events =
            (response as List).map((e) => EventModel.fromMap(e)).toList();
        await _localStorage.saveEvents(events);
        return events;
      } catch (e) {
        return _localStorage.getEvents();
      }
    }
    return _localStorage.getEvents();
  }

  // ── Create Event ────────────────────────────────────────────────

  Future<EventModel> createEvent(EventModel event) async {
    await _localStorage.addEvent(event);

    if (_useSupabase) {
      try {
        await _supabaseService.client!.from('events').insert(event.toMap());
      } catch (e) {
        // Saved locally, will sync later
      }
    }
    return event;
  }

  // ── Update Event ────────────────────────────────────────────────

  Future<EventModel> updateEvent(EventModel event) async {
    final updated = event.copyWith(updatedAt: DateTime.now());
    await _localStorage.updateEvent(updated);

    if (_useSupabase) {
      try {
        await _supabaseService.client!
            .from('events')
            .update(updated.toMap())
            .eq('id', updated.id);
      } catch (e) {
        // Saved locally, will sync later
      }
    }
    return updated;
  }

  // ── Delete Event ────────────────────────────────────────────────

  Future<void> deleteEvent(String id) async {
    await _localStorage.deleteEvent(id); // Also deletes child tasks locally

    if (_useSupabase) {
      try {
        await _supabaseService.client!.from('events').delete().eq('id', id);
      } catch (e) {
        // Deleted locally
      }
    }
  }
}
