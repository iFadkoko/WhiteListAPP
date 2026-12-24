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
  static const Color _error = Color(0xFFEF4444);
  static const Color _info = Color(0xFF3B82F6);

  static const List<String> _headlineFallback = [
    'Space Grotesk',
    'Inter',
    'Segoe UI',
    'Roboto',
    'sans-serif',
  ];

  late final TextEditingController _urlController;
  late final TextEditingController _keyController;
  bool _isTesting = false;
  bool _isSaving = false;
  bool _obscureKey = true;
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
    if (_urlController.text.trim().isEmpty ||
        _keyController.text.trim().isEmpty) {
      setState(() {
        _statusMsg = 'Please fill in both Project URL and Anon Key.';
        _testSuccess = false;
      });
      return;
    }
    setState(() {
      _isTesting = true;
      _statusMsg = null;
      _testSuccess = null;
    });

    final success = await context.read<SettingsProvider>().testConnection(
          _urlController.text,
          _keyController.text,
        );

    if (!mounted) return;
    setState(() {
      _isTesting = false;
      _testSuccess = success;
      _statusMsg = success
          ? 'Connection successful! Ready to save.'
          : 'Connection failed. Verify your Project URL and Anon Key.';
    });
  }

  Future<void> _save() async {
    if (_urlController.text.trim().isEmpty ||
        _keyController.text.trim().isEmpty) {
      setState(() {
        _statusMsg = 'Please fill in both Project URL and Anon Key.';
        _testSuccess = false;
      });
      return;
    }
    setState(() => _isSaving = true);

    final success = await context.read<SettingsProvider>().saveConfig(
          _urlController.text,
          _keyController.text,
        );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Supabase configuration saved & connected!')),
      );
      Navigator.pop(context);
    } else {
      setState(() {
        _statusMsg = 'Saved configuration locally, but could not connect.';
        _testSuccess = false;
      });
    }
  }

  Future<void> _clear() async {
    await context.read<SettingsProvider>().clearConfig();
    _urlController.clear();
    _keyController.clear();
    if (!mounted) return;
    setState(() {
      _statusMsg = 'Supabase configuration cleared.';
      _testSuccess = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = context.watch<SettingsProvider>();

    final bgColor = isDark ? _darkBg : _lightBg;
    final surfaceLow = isDark ? _darkSurfaceLow : _lightSurfaceLow;
    final surfaceContainer =
        isDark ? _darkSurfaceContainer : _lightSurfaceContainer;
    final surfaceHigh = isDark ? _darkSurfaceHigh : _lightSurfaceHigh;
    final pillBg = isDark ? _darkSurfaceHighest : _lightSurfaceHigh;
    final onSurface = isDark ? _darkOnSurface : _lightOnSurface;
    final onVariant = isDark ? _darkOnSurfaceVariant : _lightOnSurfaceVariant;

    final isConnected = settings.isConnected;
    final isConfigured = settings.config.isConfigured;

    final Color connColor = isConnected
        ? _success
        : (isConfigured ? _warning : onVariant);
    final IconData connIcon = isConnected
        ? Icons.cloud_done_rounded
        : (isConfigured ? Icons.cloud_queue_rounded : Icons.cloud_off_rounded);
    final String connTitle = isConnected
        ? 'Connected'
        : (isConfigured ? 'Configured' : 'Not Connected');
    final String connSubtitle = isConnected
        ? 'Real-time sync active'
        : (isConfigured
            ? 'Credentials stored · Test or update below'
            : 'Optional cloud backup & cross-device sync');

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 600;

            return Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  isDesktop ? 32 : 20,
                  isDesktop ? 28 : 20,
                  isDesktop ? 32 : 20,
                  40,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 580),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Stitch No-Line Header (matching mobile-supabase-setup.html)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Material(
                            color: surfaceContainer,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              onTap: () => Navigator.maybePop(context),
                              borderRadius: BorderRadius.circular(12),
                              child: SizedBox(
                                width: 38,
                                height: 38,
                                child: Icon(
                                  Icons.arrow_back_rounded,
                                  size: 18,
                                  color: onSurface,
                                ),
                              ),
                            ),
                          ),
                          Text(
                            'Supabase Setup',
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontFamilyFallback: _headlineFallback,
                              fontSize: isDesktop ? 22 : 18,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.2,
                              color: onSurface,
                            ),
                          ),
                          const SizedBox(width: 38),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Live Connection Status Card (matching mobile-supabase-setup.html)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? surfaceLow : surfaceLow,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: surfaceHigh,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                connIcon,
                                size: 22,
                                color: connColor,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    connTitle,
                                    style: TextStyle(
                                      fontFamily: 'Space Grotesk',
                                      fontFamilyFallback: _headlineFallback,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    connSubtitle,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: onVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: pillBg,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: connColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    isConnected ? 'Active' : 'Local',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Tonal Info Card (No-Line, zero same-hue translucent border/fill!)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? surfaceContainer : surfaceLow,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: surfaceHigh,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.info_outline_rounded,
                                color: _info,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Enter your Supabase Project URL and Anon Key. Find both in your Supabase Dashboard under Settings → API.',
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.45,
                                  color: onVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Project URL input
                      _buildFieldLabel('Project URL', onVariant),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _urlController,
                        keyboardType: TextInputType.url,
                        autocorrect: false,
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontFamilyFallback: const ['Consolas', 'monospace'],
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: onSurface,
                        ),
                        decoration: _tonalInputDecoration(
                          hintText: 'https://your-project.supabase.co',
                          fillColor: surfaceContainer,
                          hintColor: onVariant,
                          prefixIcon: Icon(
                            Icons.link_rounded,
                            size: 18,
                            color: onVariant,
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Anon Key input
                      _buildFieldLabel('Anon Key', onVariant),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _keyController,
                        obscureText: _obscureKey,
                        maxLines: _obscureKey ? 1 : 3,
                        minLines: 1,
                        autocorrect: false,
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontFamilyFallback: const ['Consolas', 'monospace'],
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: onSurface,
                        ),
                        decoration: _tonalInputDecoration(
                          hintText: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...',
                          fillColor: surfaceContainer,
                          hintColor: onVariant,
                          prefixIcon: Icon(
                            Icons.key_rounded,
                            size: 18,
                            color: onVariant,
                          ),
                          suffixIcon: IconButton(
                            tooltip: _obscureKey ? 'Show key' : 'Hide key',
                            onPressed: () =>
                                setState(() => _obscureKey = !_obscureKey),
                            icon: Icon(
                              _obscureKey
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 18,
                              color: onVariant,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Status message (Neutral tonal surface + semantic indicator — zero same-hue opacity!)
                      if (_statusMsg != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          margin: const EdgeInsets.only(bottom: 18),
                          decoration: BoxDecoration(
                            color: surfaceHigh,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _testSuccess == true
                                    ? Icons.check_circle_rounded
                                    : (_testSuccess == false
                                        ? Icons.error_rounded
                                        : Icons.info_rounded),
                                size: 18,
                                color: _testSuccess == true
                                    ? _success
                                    : (_testSuccess == false ? _error : _info),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _statusMsg!,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Primary Action Row: Test Connection + Save & Sync
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _isTesting ? null : _testConnection,
                              icon: _isTesting
                                  ? SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: onSurface,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.wifi_tethering_rounded,
                                      size: 18,
                                    ),
                              label: Text(
                                _isTesting ? 'Testing...' : 'Test Connection',
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: surfaceContainer,
                                foregroundColor: onSurface,
                                elevation: 0,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _isSaving ? null : _save,
                              icon: _isSaving
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.check_rounded, size: 18),
                              label: Text(
                                _isSaving ? 'Saving...' : 'Save & Connect',
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: _lightPrimary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Clear Config Button (Neutral tonal surface + error icon, no same-hue translucent fill)
                      SizedBox(
                        width: double.infinity,
                        child: Material(
                          color: isDark ? surfaceLow : surfaceLow,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            onTap: _clear,
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                    color: _error,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Clear Config',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: onSurface,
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
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        color: color,
      ),
    );
  }

  InputDecoration _tonalInputDecoration({
    required String hintText,
    required Color fillColor,
    required Color hintColor,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        fontFamily: 'Space Grotesk',
        fontFamilyFallback: const ['Consolas', 'monospace'],
        fontSize: 13,
        color: hintColor,
      ),
      filled: true,
      fillColor: fillColor,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _brand, width: 2),
      ),
    );
  }
}
