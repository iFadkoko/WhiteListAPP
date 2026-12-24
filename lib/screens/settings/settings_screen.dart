import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import 'supabase_setup_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // Stitch "Pure Obsidian & Luminous" tonal tokens (No-Line Rule)
  static const Color _darkBg = Color(0xFF000000);
  static const Color _darkSurfaceLow = Color(0xFF0D0D0F);
  static const Color _darkSurfaceContainer = Color(0xFF141417);
  static const Color _darkSurfaceHigh = Color(0xFF1D1D21);
  static const Color _darkSurfaceHighest = Color(0xFF27272C);
  static const Color _darkOnSurface = Color(0xFFF5F5F7);
  static const Color _darkOnSurfaceVariant = Color(0xFFA1A1AA);

  static const Color _lightBg = Color(0xFFF8F9FF);
  static const Color _lightSurfaceLow = Color(0xFFEFF4FF);
  static const Color _lightSurfaceContainer = Color(0xFFE5EEFF);
  static const Color _lightSurfaceHigh = Color(0xFFDCE8FF);
  static const Color _lightOnSurface = Color(0xFF0B1C30);
  static const Color _lightOnSurfaceVariant = Color(0xFF475569);
  static const Color _lightPrimary = Color(0xFF4D41DF);

  static const Color _brand = AppColors.primary; // #6C63FF
  static const Color _success = Color(0xFF22C55E);
  static const Color _warning = Color(0xFFFACC15);
  static const Color _info = Color(0xFF3B82F6);

  static const List<String> _headlineFallback = [
    'Space Grotesk',
    'Inter',
    'Segoe UI',
    'Roboto',
    'sans-serif',
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      backgroundColor: isDark ? _darkBg : _lightBg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 600;

            return Align(
              alignment: Alignment.topLeft,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  isDesktop ? 32 : 20,
                  isDesktop ? 32 : 20,
                  isDesktop ? 32 : 20,
                  40,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 896),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(isDark: isDark, isDesktop: isDesktop),
                      SizedBox(height: isDesktop ? 28 : 20),

                      // 1. Appearance / Theme Mode
                      _buildAppearanceCard(
                        settings: settings,
                        isDark: isDark,
                        isDesktop: isDesktop,
                      ),
                      SizedBox(height: isDesktop ? 20 : 16),

                      // 2. Supabase Connection Status Card
                      _buildSupabaseCard(
                        context: context,
                        settings: settings,
                        isDark: isDark,
                        isDesktop: isDesktop,
                      ),
                      SizedBox(height: isDesktop ? 20 : 16),

                      // 3. Sync Section
                      _buildSyncCard(
                        settings: settings,
                        isDark: isDark,
                        isDesktop: isDesktop,
                      ),
                      SizedBox(height: isDesktop ? 20 : 16),

                      // 4. About Section
                      _buildAboutCard(
                        isDark: isDark,
                        isDesktop: isDesktop,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader({required bool isDark, required bool isDesktop}) {
    final onSurface = isDark ? _darkOnSurface : _lightOnSurface;
    final onVariant = isDark ? _darkOnSurfaceVariant : _lightOnSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Settings',
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontFamilyFallback: _headlineFallback,
            fontSize: isDesktop ? 40 : 30,
            fontWeight: FontWeight.w700,
            height: isDesktop ? 46 / 40 : 36 / 30,
            letterSpacing: isDesktop ? -1.0 : -0.75,
            color: onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          isDesktop
              ? 'Manage theme appearance and optional Supabase cloud synchronization.'
              : 'Appearance & cloud sync',
          style: TextStyle(
            fontSize: isDesktop ? 14 : 12,
            fontWeight: isDesktop ? FontWeight.w400 : FontWeight.w500,
            color: onVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildAppearanceCard({
    required SettingsProvider settings,
    required bool isDark,
    required bool isDesktop,
  }) {
    final cardColor = isDark ? _darkSurfaceContainer : _lightSurfaceLow;
    final iconBoxColor = isDark ? _darkSurfaceHigh : _lightSurfaceHigh;
    final segmentTrack = isDark ? _darkSurfaceHigh : _lightSurfaceContainer;
    final onSurface = isDark ? _darkOnSurface : _lightOnSurface;
    final onVariant = isDark ? _darkOnSurfaceVariant : _lightOnSurfaceVariant;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isDesktop ? 24 : 16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: isDesktop ? 44 : 38,
            height: isDesktop ? 44 : 38,
            decoration: BoxDecoration(
              color: iconBoxColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              size: 22,
              color: isDark ? Colors.white : _lightPrimary,
            ),
          ),
          SizedBox(width: isDesktop ? 16 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Theme Mode',
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontFamilyFallback: _headlineFallback,
                    fontSize: isDesktop ? 18 : 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                    color: onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isDesktop
                      ? 'Absolute Black Mode is default; Light Mode uses Luminous surfaces.'
                      : (settings.isDarkMode ? 'Absolute Black' : 'Luminous Light'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: onVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Segmented Dark / Light Stitch toggle
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: segmentTrack,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ThemeSegmentButton(
                  label: 'Dark',
                  isActive: settings.isDarkMode,
                  isDesktop: isDesktop,
                  isDark: isDark,
                  onTap: () {
                    if (!settings.isDarkMode) {
                      settings.toggleTheme();
                    }
                  },
                ),
                const SizedBox(width: 4),
                _ThemeSegmentButton(
                  label: 'Light',
                  isActive: !settings.isDarkMode,
                  isDesktop: isDesktop,
                  isDark: isDark,
                  onTap: () {
                    if (settings.isDarkMode) {
                      settings.toggleTheme();
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupabaseCard({
    required BuildContext context,
    required SettingsProvider settings,
    required bool isDark,
    required bool isDesktop,
  }) {
    final isConfigured = settings.config.isConfigured;
    final isConnected = settings.isConnected;

    final cardColor = isDark ? _darkSurfaceContainer : _lightSurfaceLow;
    final iconBoxColor = isDark ? _darkSurfaceHigh : _lightSurfaceHigh;
    final pillColor = isDark ? _darkSurfaceHighest : _lightSurfaceHigh;
    final fieldPreviewColor = isDark ? _darkSurfaceHigh : _lightSurfaceContainer;
    final onSurface = isDark ? _darkOnSurface : _lightOnSurface;
    final onVariant = isDark ? _darkOnSurfaceVariant : _lightOnSurfaceVariant;

    final Color statusColor = isConnected
        ? _success
        : (isConfigured ? _warning : onVariant);
    final IconData statusIcon = isConnected
        ? Icons.cloud_done_rounded
        : (isConfigured ? Icons.cloud_queue_rounded : Icons.cloud_off_rounded);
    final String statusLabel = isConnected
        ? 'Connected'
        : (isConfigured ? 'Configured' : 'Not Configured');
    final String subtitleText = isConnected
        ? (settings.isSyncEnabled
            ? 'Connected · Auto-sync on'
            : 'Connected · Manual sync ready')
        : (isConfigured
            ? 'Credentials saved · Tap to verify connection'
            : 'Connect optional Supabase project for cloud sync');

    void openSetup() {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SupabaseSetupScreen()),
      );
    }

    if (!isDesktop) {
      // Mobile Stitch card + button
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: openSetup,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: iconBoxColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(statusIcon, size: 22, color: statusColor),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Supabase Cloud Sync',
                              style: TextStyle(
                                fontFamily: 'Space Grotesk',
                                fontFamilyFallback: _headlineFallback,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitleText,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: onVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Neutral tonal status pill with indicator dot (No Same-Hue Opacity!)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: pillColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: statusColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              statusLabel,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: onVariant,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: openSetup,
                      style: FilledButton.styleFrom(
                        backgroundColor: _lightPrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        isConfigured ? 'Edit Config' : 'Setup Supabase',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Desktop Stitch layout matching desktop-settings.html
    final maskedKey = isConfigured && settings.config.anonKey.isNotEmpty
        ? _maskAnonKey(settings.config.anonKey)
        : 'Not configured — click Setup Supabase';
    final urlPreview = isConfigured && settings.config.url.isNotEmpty
        ? settings.config.url
        : 'https://your-project.supabase.co';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBoxColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(statusIcon, size: 22, color: statusColor),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Supabase Cloud Sync',
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontFamilyFallback: _headlineFallback,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.2,
                              color: onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Neutral tonal status pill (strictly no same-hue opacity)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: pillColor,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: statusColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                statusLabel,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isConnected
                          ? 'Connected · Real-time sync ready across Desktop & Mobile'
                          : subtitleText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: onVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              FilledButton.icon(
                onPressed: openSetup,
                icon: Icon(
                  isConfigured ? Icons.tune_rounded : Icons.cloud_upload_rounded,
                  size: 16,
                ),
                label: Text(isConfigured ? 'Edit Config' : 'Setup Supabase'),
                style: FilledButton.styleFrom(
                  backgroundColor: _lightPrimary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // 2-column tonal credential preview tiles matching desktop-settings.html
          Row(
            children: [
              Expanded(
                child: _CredentialPreviewTile(
                  label: 'Supabase Project URL',
                  value: urlPreview,
                  isConfigured: isConfigured,
                  fillColor: fieldPreviewColor,
                  onSurface: onSurface,
                  onVariant: onVariant,
                  onTap: openSetup,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _CredentialPreviewTile(
                  label: 'Anon Public Key',
                  value: maskedKey,
                  isConfigured: isConfigured,
                  fillColor: fieldPreviewColor,
                  onSurface: onSurface,
                  onVariant: onVariant,
                  onTap: openSetup,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSyncCard({
    required SettingsProvider settings,
    required bool isDark,
    required bool isDesktop,
  }) {
    final isConfigured = settings.config.isConfigured;
    final canSyncNow = settings.isConnected && !settings.isSyncing;

    final cardColor = isDark ? _darkSurfaceContainer : _lightSurfaceLow;
    final iconBoxColor = isDark ? _darkSurfaceHigh : _lightSurfaceHigh;
    final actionBg = isDark ? _darkSurfaceHigh : _lightSurfaceContainer;
    final onSurface = isDark ? _darkOnSurface : _lightOnSurface;
    final onVariant = isDark ? _darkOnSurfaceVariant : _lightOnSurfaceVariant;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isDesktop ? 24 : 16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: isDesktop ? 44 : 38,
                height: isDesktop ? 44 : 38,
                decoration: BoxDecoration(
                  color: iconBoxColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.sync_rounded,
                  size: 22,
                  color: isConfigured ? _brand : onVariant,
                ),
              ),
              SizedBox(width: isDesktop ? 16 : 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cloud Sync Controls',
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontFamilyFallback: _headlineFallback,
                        fontSize: isDesktop ? 18 : 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        color: onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isConfigured
                          ? (settings.isSyncEnabled
                              ? 'Automatic background synchronization active'
                              : 'Enable Auto Sync or trigger a manual sync')
                          : 'Configure Supabase above to unlock cloud synchronization',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: onVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Switch(
                value: isConfigured && settings.isSyncEnabled,
                onChanged: isConfigured ? (_) => settings.toggleSync() : null,
                activeThumbColor: Colors.white,
                activeTrackColor: _brand,
                inactiveThumbColor: onVariant,
                inactiveTrackColor: actionBg,
                trackOutlineColor: const WidgetStatePropertyAll(
                  Colors.transparent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Material(
                  color: canSyncNow ? _lightPrimary : actionBg,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: canSyncNow ? () => settings.manualSync() : null,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (settings.isSyncing)
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: canSyncNow ? Colors.white : onSurface,
                              ),
                            )
                          else
                            Icon(
                              Icons.cloud_sync_rounded,
                              size: 18,
                              color: canSyncNow ? Colors.white : onVariant,
                            ),
                          const SizedBox(width: 8),
                          Text(
                            settings.isSyncing ? 'Syncing...' : 'Sync Now',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: canSyncNow ? Colors.white : onVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (settings.syncMessage != null) ...[
            const SizedBox(height: 12),
            // Neutral tonal feedback row (no same-hue translucent fill!)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isDark ? _darkSurfaceLow : _lightSurfaceContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: _info,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      settings.syncMessage!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAboutCard({
    required bool isDark,
    required bool isDesktop,
  }) {
    final cardColor = isDark ? _darkSurfaceContainer : _lightSurfaceLow;
    final tileColor = isDark ? _darkSurfaceHigh : _lightSurfaceContainer;
    final onSurface = isDark ? _darkOnSurface : _lightOnSurface;
    final onVariant = isDark ? _darkOnSurfaceVariant : _lightOnSurfaceVariant;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isDesktop ? 24 : 16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: isDesktop ? 40 : 36,
                height: isDesktop ? 40 : 36,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF8B85FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'About WhiteList',
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontFamilyFallback: _headlineFallback,
                        fontSize: isDesktop ? 18 : 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        color: onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Calendar scheduling, event-grouped tasks & Pomodoro focus',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: onVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Tonal No-Line metadata rows (zero 1px dividers)
          _AboutTonalRow(
            label: 'Application',
            value: 'WhiteList',
            tileColor: tileColor,
            onSurface: onSurface,
            onVariant: onVariant,
          ),
          const SizedBox(height: 8),
          _AboutTonalRow(
            label: 'Version',
            value: 'WhiteList v1.0.0',
            tileColor: tileColor,
            onSurface: onSurface,
            onVariant: onVariant,
          ),
        ],
      ),
    );
  }

  String _maskAnonKey(String key) {
    if (key.length <= 16) return '••••••••••••';
    return '${key.substring(0, 14)}••••••••••••••••';
  }
}

class _ThemeSegmentButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final bool isDesktop;
  final bool isDark;
  final VoidCallback onTap;

  const _ThemeSegmentButton({
    required this.label,
    required this.isActive,
    required this.isDesktop,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const activeBg = Color(0xFF4D41DF);
    final inactiveText =
        isDark ? const Color(0xFFA1A1AA) : const Color(0xFF475569);

    return Material(
      color: isActive ? activeBg : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 16 : 12,
            vertical: isDesktop ? 7 : 6,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
              color: isActive ? Colors.white : inactiveText,
            ),
          ),
        ),
      ),
    );
  }
}

class _CredentialPreviewTile extends StatelessWidget {
  final String label;
  final String value;
  final bool isConfigured;
  final Color fillColor;
  final Color onSurface;
  final Color onVariant;
  final VoidCallback onTap;

  const _CredentialPreviewTile({
    required this.label,
    required this.value,
    required this.isConfigured,
    required this.fillColor,
    required this.onSurface,
    required this.onVariant,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
            color: onVariant,
          ),
        ),
        const SizedBox(height: 6),
        Material(
          color: fillColor,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 11,
              ),
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontFamilyFallback: const ['Consolas', 'monospace'],
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isConfigured ? onSurface : onVariant,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AboutTonalRow extends StatelessWidget {
  final String label;
  final String value;
  final Color tileColor;
  final Color onSurface;
  final Color onVariant;

  const _AboutTonalRow({
    required this.label,
    required this.value,
    required this.tileColor,
    required this.onSurface,
    required this.onVariant,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: tileColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: onVariant,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Space Grotesk',
              fontFamilyFallback: const ['Inter', 'sans-serif'],
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
