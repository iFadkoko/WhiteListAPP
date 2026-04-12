import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';

class SupabaseSetupScreen extends StatefulWidget {
  const SupabaseSetupScreen({super.key});

  @override
  State<SupabaseSetupScreen> createState() => _SupabaseSetupScreenState();
}

class _SupabaseSetupScreenState extends State<SupabaseSetupScreen> {
  late final TextEditingController _urlController;
  late final TextEditingController _keyController;
  bool _isTesting = false;
  bool _isSaving = false;
  String? _statusMsg;
  bool? _testSuccess;

  @override
  void initState() {
    super.initState();
    final config = context.read<SettingsProvider>().config;
    _urlController = TextEditingController(text: config.url);
    _keyController = TextEditingController(text: config.anonKey);
  }

  @override
  void dispose() {
    _urlController.dispose();
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    if (_urlController.text.trim().isEmpty || _keyController.text.trim().isEmpty) {
      setState(() { _statusMsg = 'Please fill in both fields'; _testSuccess = false; });
      return;
    }
    setState(() { _isTesting = true; _statusMsg = null; _testSuccess = null; });

    final success = await context.read<SettingsProvider>().testConnection(_urlController.text, _keyController.text);

    setState(() {
      _isTesting = false;
      _testSuccess = success;
      _statusMsg = success ? 'Connection successful!' : 'Connection failed. Check your URL and Key.';
    });
  }

  Future<void> _save() async {
    if (_urlController.text.trim().isEmpty || _keyController.text.trim().isEmpty) {
      setState(() { _statusMsg = 'Please fill in both fields'; _testSuccess = false; });
      return;
    }
    setState(() => _isSaving = true);

    final success = await context.read<SettingsProvider>().saveConfig(_urlController.text, _keyController.text);

    setState(() => _isSaving = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Supabase config saved!')));
      Navigator.pop(context);
    } else if (mounted) {
      setState(() { _statusMsg = 'Saved config but could not connect.'; _testSuccess = false; });
    }
  }

  Future<void> _clear() async {
    await context.read<SettingsProvider>().clearConfig();
    _urlController.clear();
    _keyController.clear();
    setState(() { _statusMsg = 'Config cleared'; _testSuccess = null; });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Supabase Setup')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.info, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Enter your Supabase project URL and Anon Key. You can find them in your Supabase dashboard under Settings > API.',
                      style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            _label('Project URL', isDark),
            const SizedBox(height: 8),
            TextField(controller: _urlController, decoration: const InputDecoration(hintText: 'https://your-project.supabase.co'), style: const TextStyle(fontSize: 14)),

            const SizedBox(height: 20),
            _label('Anon Key', isDark),
            const SizedBox(height: 8),
            TextField(controller: _keyController, maxLines: 2, decoration: const InputDecoration(hintText: 'eyJhbGciOiJIUzI1NiIs...'), style: const TextStyle(fontSize: 14)),

            const SizedBox(height: 24),

            // Status message
            if (_statusMsg != null)
              Container(
                width: double.infinity, padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: (_testSuccess == true ? AppColors.success : AppColors.error).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(_testSuccess == true ? Icons.check_circle : Icons.error_outline, size: 18, color: _testSuccess == true ? AppColors.success : AppColors.error),
                    const SizedBox(width: 10),
                    Expanded(child: Text(_statusMsg!, style: TextStyle(fontSize: 13, color: _testSuccess == true ? AppColors.success : AppColors.error))),
                  ],
                ),
              ),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isTesting ? null : _testConnection,
                    style: OutlinedButton.styleFrom(side: BorderSide(color: isDark ? AppColors.darkElevated : Colors.grey.shade300), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 14)),
                    child: _isTesting ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Test Connection'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    child: _isSaving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Save'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Clear button
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: _clear,
                child: const Text('Clear Config', style: TextStyle(color: AppColors.error)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text, bool isDark) => Text(text, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary));
}
