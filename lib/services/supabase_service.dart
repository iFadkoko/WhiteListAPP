import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/supabase_config_model.dart';
import 'local_storage_service.dart';

class SupabaseService {
  final LocalStorageService _localStorage;
  bool _isInitialized = false;
  SupabaseClient? _client;

  SupabaseService(this._localStorage);

  bool get isInitialized => _isInitialized;
  SupabaseClient? get client => _client;

  /// Initialize Supabase with stored config
  Future<bool> initialize() async {
    final config = await _localStorage.getSupabaseConfig();
    if (!config.isConfigured) return false;

    try {
      await Supabase.initialize(
        url: config.url,
        anonKey: config.anonKey,
      );
      _client = Supabase.instance.client;
      _isInitialized = true;
      return true;
    } catch (e) {
      _isInitialized = false;
      _client = null;
      return false;
    }
  }

  /// Test connection with given credentials
  Future<bool> testConnection(SupabaseConfigModel config) async {
    try {
      // Try to make a simple request to test connectivity
      // We create a temporary client for testing
      final tempClient = SupabaseClient(config.url, config.anonKey);
      // Try to query - if it fails, connection is bad
      await tempClient.from('tasks').select().limit(1);
      tempClient.dispose();
      return true;
    } catch (e) {
      // If the error is about the table not existing, connection is still OK
      if (e.toString().contains('relation') ||
          e.toString().contains('does not exist')) {
        return true; // Connected but table doesn't exist yet
      }
      return false;
    }
  }

  /// Reinitialize with new config (e.g., after settings change)
  Future<bool> reinitialize(SupabaseConfigModel config) async {
    try {
      // Dispose existing instance if any
      if (_isInitialized) {
        _client?.dispose();
        _isInitialized = false;
        _client = null;
      }

      await Supabase.initialize(
        url: config.url,
        anonKey: config.anonKey,
      );
      _client = Supabase.instance.client;
      _isInitialized = true;
      return true;
    } catch (e) {
      _isInitialized = false;
      _client = null;
      return false;
    }
  }

  /// Dispose the Supabase client
  void dispose() {
    _client?.dispose();
    _isInitialized = false;
    _client = null;
  }
}
