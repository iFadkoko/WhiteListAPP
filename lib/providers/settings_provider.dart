import 'package:flutter/material.dart';
import '../models/supabase_config_model.dart';
import '../services/local_storage_service.dart';
import '../services/supabase_service.dart';
import '../services/sync_service.dart';

class SettingsProvider extends ChangeNotifier {
  final LocalStorageService _localStorage;
  final SupabaseService _supabaseService;
  final SyncService _syncService;

  bool _isDarkMode = true;
  bool _isSyncEnabled = false;
  bool _isConnected = false;
  bool _isSyncing = false;
  String? _syncMessage;
  SupabaseConfigModel _config = SupabaseConfigModel.empty;

  SettingsProvider(
    this._localStorage,
    this._supabaseService,
    this._syncService,
  );

  // ── Getters ──────────────────────────────────────────────────────

  bool get isDarkMode => _isDarkMode;
  bool get isSyncEnabled => _isSyncEnabled;
  bool get isConnected => _isConnected;
  bool get isSyncing => _isSyncing;
  String? get syncMessage => _syncMessage;
  SupabaseConfigModel get config => _config;

  // ── Init ─────────────────────────────────────────────────────────

  Future<void> init() async {
    _isDarkMode = _localStorage.isDarkMode;
    _isSyncEnabled = _localStorage.isSyncEnabled;
    _config = await _localStorage.getSupabaseConfig();
    _isConnected = _supabaseService.isInitialized;
    notifyListeners();
  }

  // ── Theme ────────────────────────────────────────────────────────

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    await _localStorage.setDarkMode(_isDarkMode);
    notifyListeners();
  }

  // ── Supabase Config ──────────────────────────────────────────────

  Future<bool> saveConfig(String url, String anonKey) async {
    _config = SupabaseConfigModel(url: url.trim(), anonKey: anonKey.trim());
    await _localStorage.saveSupabaseConfig(_config);
    notifyListeners();

    // Try to initialize
    final success = await _supabaseService.reinitialize(_config);
    _isConnected = success;
    notifyListeners();
    return success;
  }

  Future<bool> testConnection(String url, String anonKey) async {
    final testConfig = SupabaseConfigModel(url: url.trim(), anonKey: anonKey.trim());
    return await _supabaseService.testConnection(testConfig);
  }

  Future<void> clearConfig() async {
    await _localStorage.clearSupabaseConfig();
    _config = SupabaseConfigModel.empty;
    _isConnected = false;
    _isSyncEnabled = false;
    await _localStorage.setSyncEnabled(false);
    notifyListeners();
  }

  // ── Sync ─────────────────────────────────────────────────────────

  Future<void> toggleSync() async {
    _isSyncEnabled = !_isSyncEnabled;
    await _localStorage.setSyncEnabled(_isSyncEnabled);
    notifyListeners();
  }

  Future<void> manualSync() async {
    if (!_isConnected || _isSyncing) return;

    _isSyncing = true;
    _syncMessage = null;
    notifyListeners();

    final result = await _syncService.fullSync();
    _syncMessage = result.message;
    _isSyncing = false;
    notifyListeners();
  }
}
