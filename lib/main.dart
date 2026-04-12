import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'services/local_storage_service.dart';
import 'services/supabase_service.dart';
import 'services/event_service.dart';
import 'services/task_service.dart';
import 'services/focus_service.dart';
import 'services/sync_service.dart';
import 'providers/event_provider.dart';
import 'providers/task_provider.dart';
import 'providers/calendar_provider.dart';
import 'providers/focus_provider.dart';
import 'providers/settings_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Prevent Google Fonts from crashing when there's no internet.
  GoogleFonts.config.allowRuntimeFetching = false;

  try {
    // Initialize local storage
    final localStorage = LocalStorageService();
    await localStorage.init();

    // Initialize Supabase service
    final supabaseService = SupabaseService(localStorage);

    // Try to auto-connect if config exists
    final config = await localStorage.getSupabaseConfig();
    if (config.isConfigured) {
      try {
        await supabaseService.initialize();
      } catch (e) {
        debugPrint('Supabase init failed: $e');
      }
    }

    // Create services
    final eventService = EventService(supabaseService, localStorage);
    final taskService = TaskService(supabaseService, localStorage);
    final focusService = FocusService(supabaseService, localStorage);
    final syncService = SyncService(supabaseService, localStorage);

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => SettingsProvider(localStorage, supabaseService, syncService)..init(),
          ),
          ChangeNotifierProvider(
            create: (_) => EventProvider(eventService)..loadAllEvents(),
          ),
          ChangeNotifierProvider(
            create: (_) => TaskProvider(taskService)..loadAllTasks(),
          ),
          ChangeNotifierProvider(
            create: (_) => CalendarProvider(),
          ),
          ChangeNotifierProvider(
            create: (_) => FocusProvider(focusService)..loadTodaySessions(),
          ),
        ],
        child: const WhiteListApp(),
      ),
    );
  } catch (e, stack) {
    debugPrint('FATAL ERROR during app startup: $e');
    debugPrint('$stack');
    runApp(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.red.shade900,
          body: Center(
            child: Text('Startup Error:\n$e', style: const TextStyle(color: Colors.white, fontSize: 14), textAlign: TextAlign.center),
          ),
        ),
      ),
    );
  }
}
