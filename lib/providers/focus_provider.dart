import 'dart:async';
import 'package:flutter/material.dart';
import '../models/focus_session_model.dart';
import '../services/focus_service.dart';

enum FocusState { idle, running, paused, breakTime, completed }

class FocusProvider extends ChangeNotifier {
  final FocusService _focusService;

  FocusState _state = FocusState.idle;
  int _selectedDuration = 25; // minutes
  int _remainingSeconds = 25 * 60;
  final int _breakDuration = 5; // minutes
  Timer? _timer;
  List<FocusSessionModel> _todaySessions = [];
  DateTime? _sessionStartTime;

  // Preset durations
  static const List<int> presetDurations = [15, 25, 45, 60, 90];

  FocusProvider(this._focusService);

  // ── Getters ──────────────────────────────────────────────────────

  FocusState get state => _state;
  int get selectedDuration => _selectedDuration;
  int get remainingSeconds => _remainingSeconds;
  int get breakDuration => _breakDuration;
  List<FocusSessionModel> get todaySessions => _todaySessions;

  int get minutes => _remainingSeconds ~/ 60;
  int get seconds => _remainingSeconds % 60;

  double get progress {
    final total = _state == FocusState.breakTime
        ? _breakDuration * 60
        : _selectedDuration * 60;
    return 1.0 - (_remainingSeconds / total);
  }

  int get totalFocusMinutesToday {
    return _todaySessions
        .where((s) => s.completed)
        .fold(0, (sum, s) => sum + s.durationMinutes);
  }

  // ── Load Sessions ────────────────────────────────────────────────

  Future<void> loadTodaySessions() async {
    _todaySessions = await _focusService.getTodaySessions();
    notifyListeners();
  }

  // ── Set Duration ─────────────────────────────────────────────────

  void setDuration(int minutes) {
    if (_state != FocusState.idle) return;
    _selectedDuration = minutes;
    _remainingSeconds = minutes * 60;
    notifyListeners();
  }

  // ── Start ────────────────────────────────────────────────────────

  void start() {
    if (_state == FocusState.running) return;
    _state = FocusState.running;
    _sessionStartTime = DateTime.now();
    _startTimer();
    notifyListeners();
  }

  // ── Pause ────────────────────────────────────────────────────────

  void pause() {
    if (_state != FocusState.running) return;
    _state = FocusState.paused;
    _timer?.cancel();
    notifyListeners();
  }

  // ── Resume ───────────────────────────────────────────────────────

  void resume() {
    if (_state != FocusState.paused) return;
    _state = FocusState.running;
    _startTimer();
    notifyListeners();
  }

  // ── Reset ────────────────────────────────────────────────────────

  void reset() {
    _timer?.cancel();
    _state = FocusState.idle;
    _remainingSeconds = _selectedDuration * 60;
    _sessionStartTime = null;
    notifyListeners();
  }

  // ── Start Break ──────────────────────────────────────────────────

  void startBreak() {
    _state = FocusState.breakTime;
    _remainingSeconds = _breakDuration * 60;
    _startTimer();
    notifyListeners();
  }

  // ── Timer Logic ──────────────────────────────────────────────────

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        timer.cancel();
        _onTimerComplete();
      }
    });
  }

  Future<void> _onTimerComplete() async {
    if (_state == FocusState.running) {
      // Focus session completed
      _state = FocusState.completed;

      final session = FocusSessionModel(
        durationMinutes: _selectedDuration,
        startedAt: _sessionStartTime ?? DateTime.now(),
        endedAt: DateTime.now(),
        completed: true,
      );

      await _focusService.saveSession(session);
      _todaySessions.insert(0, session);
      notifyListeners();
    } else if (_state == FocusState.breakTime) {
      // Break completed, reset to idle
      _state = FocusState.idle;
      _remainingSeconds = _selectedDuration * 60;
      notifyListeners();
    }
  }

  // ── Dispose ──────────────────────────────────────────────────────

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
