import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import 'supabase_setup_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            const SizedBox(height: 16),
            Text('Settings', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 24),

            // Appearance
            _Section(title: 'Appearance'),
            _Card(
              child: Row(
                children: [
                  Icon(isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded, color: AppColors.primary),
                  const SizedBox(width: 14),
                  const Expanded(child: Text('Dark Mode', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
                  Switch(value: settings.isDarkMode, onChanged: (_) => settings.toggleTheme(), activeThumbColor: AppColors.primary),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Supabase
            _Section(title: 'Supabase Connection'),
            _Card(
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: settings.isConnected ? AppColors.success.withValues(alpha: 0.15) : AppColors.darkElevated,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          settings.isConnected ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
                          color: settings.isConnected ? AppColors.success : AppColors.darkTextHint, size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          settings.config.isConfigured ? 'Connected' : 'Not Configured',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SupabaseSetupScreen())),
                      child: Text(settings.config.isConfigured ? 'Edit Config' : 'Setup Supabase'),
                    ),
                  ),
                ],
              ),
            ),

            // Sync
            if (settings.config.isConfigured) ...[
              const SizedBox(height: 24),
              _Section(title: 'Sync'),
              _Card(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.sync_rounded, color: AppColors.primary),
                        const SizedBox(width: 14),
                        const Expanded(child: Text('Auto Sync', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
                        Switch(value: settings.isSyncEnabled, onChanged: (_) => settings.toggleSync(), activeThumbColor: AppColors.primary),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: settings.isSyncing ? null : () => settings.manualSync(),
                        icon: settings.isSyncing ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.sync_rounded, size: 18),
                        label: Text(settings.isSyncing ? 'Syncing...' : 'Sync Now'),
                        style: OutlinedButton.styleFrom(side: BorderSide(color: isDark ? AppColors.darkElevated : Colors.grey.shade300), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      ),
                    ),
                    if (settings.syncMessage != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(settings.syncMessage!, style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary))),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),
            _Section(title: 'About'),
            _Card(
              child: Column(children: [
                _InfoRow(label: 'App', value: 'WhiteList'),
                const Divider(height: 20),
                _InfoRow(label: 'Version', value: '1.0.0'),
              ]),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  const _Section({required this.title});
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary, letterSpacing: 0.5)),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: isDark ? AppColors.darkCard : AppColors.lightCard, borderRadius: BorderRadius.circular(16), border: isDark ? null : Border.all(color: Colors.grey.shade200)),
      child: child,
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(children: [
      Text(label, style: TextStyle(fontSize: 14, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
      const Spacer(),
      Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
    ]);
  }
}
