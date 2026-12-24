import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/companions/companion_manager.dart';
import 'calendar/calendar_screen.dart';
import 'focus/focus_screen.dart';
import 'settings/settings_screen.dart';
import 'tasks/task_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late final PageController _pageController;
  late final CompanionController _companionController;

  static const double _desktopBreakpoint = 600;

  static const List<String> _headlineFallback = [
    'Space Grotesk',
    'Inter',
    'Segoe UI',
    'Roboto',
    'sans-serif',
  ];

  final List<Widget> _screens = const [
    CalendarScreen(),
    TaskListScreen(),
    FocusScreen(),
    SettingsScreen(),
  ];

  static const List<_NavItem> _navItems = [
    _NavItem(icon: Icons.calendar_month_rounded, label: 'Calendar'),
    _NavItem(icon: Icons.task_alt_rounded, label: 'Tasks'),
    _NavItem(icon: Icons.timer_rounded, label: 'Focus'),
    _NavItem(icon: Icons.settings_rounded, label: 'Settings'),
  ];

  static const List<_CompanionItem> _companionItems = [
    _CompanionItem(
      type: CompanionType.focus,
      label: 'Focus',
      subtitle: 'Live Pomodoro & break ring',
      icon: Icons.timelapse_rounded,
      dotColor: AppColors.brand,
    ),
    _CompanionItem(
      type: CompanionType.tasks,
      label: 'Tasks',
      subtitle: 'Swipeable Stack & List deck',
      icon: Icons.layers_rounded,
      dotColor: AppColors.error,
    ),
    _CompanionItem(
      type: CompanionType.schedule,
      label: 'Schedule',
      subtitle: "Today's active & upcoming events",
      icon: Icons.event_note_rounded,
      dotColor: AppColors.eventTeal,
    ),
    _CompanionItem(
      type: CompanionType.quickCapture,
      label: 'Quick Capture',
      subtitle: 'Rapid task capture anywhere',
      icon: Icons.bolt_rounded,
      dotColor: AppColors.accent,
      shortcutBadge: '⌃⇧K',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _companionController = CompanionController();
  }

  @override
  void dispose() {
    _companionController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _navigateTo(int index) {
    if (index < 0 || index >= _screens.length) return;
    if (index == _currentIndex) return;
    setState(() {
      _currentIndex = index;
    });
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _toggleQuickCapture() {
    _companionController.toggle(CompanionType.quickCapture);
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(
          LogicalKeyboardKey.keyK,
          control: true,
          shift: true,
        ): _toggleQuickCapture,
        const SingleActivator(
          LogicalKeyboardKey.keyK,
          meta: true,
          shift: true,
        ): _toggleQuickCapture,
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= _desktopBreakpoint;
            if (isDesktop) {
              return _buildDesktopLayout(context);
            }
            return _buildMobileLayout(context);
          },
        ),
      ),
    );
  }

  Widget _buildPageView() {
    return PageView(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(),
      children: _screens,
    );
  }

  // ── Desktop (>= 600px): No-Line Tonal #0D0D0F Sidebar + Companion Host ──

  Widget _buildDesktopLayout(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = context.watch<SettingsProvider>();

    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final sidebarColor =
        isDark ? AppColors.darkSurfaceLow : AppColors.lightSurfaceLow;
    final footerColor = isDark
        ? AppColors.darkSurfaceContainer
        : AppColors.lightSurfaceContainer;
    final onSurface =
        isDark ? AppColors.darkOnSurface : AppColors.lightOnSurface;
    final onVariant = isDark
        ? AppColors.darkOnSurfaceVariant
        : AppColors.lightOnSurfaceVariant;

    return Scaffold(
      backgroundColor: bgColor,
      body: Row(
        children: [
          // No-Line Tonal Left Sidebar (#0D0D0F in dark, #EFF4FF in light — zero 1px border)
          Container(
            width: 232,
            color: sidebarColor,
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Brand Logo Mark + WhiteList Title
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      const _WhiteListLogoMark(size: 36),
                      const SizedBox(width: 12),
                      Text(
                        'WhiteList',
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontFamilyFallback: _headlineFallback,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: onSurface,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // Scrollable middle area so main nav + Companions never overflow short windows
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 4 Main Navigation Items
                        ...List.generate(_navItems.length, (index) {
                          final item = _navItems[index];
                          final isActive = _currentIndex == index;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: _DesktopNavTile(
                              item: item,
                              isActive: isActive,
                              isDark: isDark,
                              onTap: () => _navigateTo(index),
                            ),
                          );
                        }),

                        const SizedBox(height: 24),

                        // Sleek Companions Quick-Launch Section
                        ListenableBuilder(
                          listenable: _companionController,
                          builder: (context, _) {
                            final anyOpen = _companionController.anyOpen;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        'COMPANIONS',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.9,
                                          color: onVariant,
                                        ),
                                      ),
                                      const Spacer(),
                                      if (anyOpen)
                                        InkWell(
                                          onTap: _companionController.closeAll,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            child: Text(
                                              'Clear',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: onSurface,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ..._companionItems.map((comp) {
                                  final isOpen =
                                      _companionController.isOpen(comp.type);
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: _DesktopCompanionTile(
                                      item: comp,
                                      isOpen: isOpen,
                                      isDark: isDark,
                                      onTap: () => _companionController
                                          .toggle(comp.type),
                                    ),
                                  );
                                }),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Footer Version & Sync Status Pill (matching Stitch sidebar footer)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: footerColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'v1.0.0',
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontFamilyFallback: const ['Consolas', 'monospace'],
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: onVariant,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: settings.isConnected
                                  ? AppColors.success
                                  : onVariant,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            settings.isConnected ? 'Synced' : 'Local',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: onSurface,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Main Content Area wrapped in CompanionOverlayHost
          Expanded(
            child: CompanionOverlayHost(
              controller: _companionController,
              onNavigateTab: _navigateTo,
              child: _buildPageView(),
            ),
          ),
        ],
      ),
    );
  }

  // ── Mobile (< 600px): Companion Host + Collision-Free Launcher + No-Line Bottom Nav ──

  Widget _buildMobileLayout(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final navBarColor =
        isDark ? AppColors.darkSurfaceLow : AppColors.lightSurfaceLow;

    return Scaffold(
      backgroundColor: bgColor,
      body: CompanionOverlayHost(
        controller: _companionController,
        onNavigateTab: _navigateTo,
        child: Stack(
          children: [
            Positioned.fill(child: _buildPageView()),
            // Compact floating Companion launcher pill at bottom-left
            // (Page FABs on Calendar & Tasks sit at bottom-right, so zero collision!)
            Positioned(
              left: 16,
              bottom: 14,
              child: ListenableBuilder(
                listenable: _companionController,
                builder: (context, _) {
                  final openCount = _companionController.openCompanions.length;
                  return _MobileCompanionLauncherPill(
                    openCount: openCount,
                    isDark: isDark,
                    onTap: () => _showMobileCompanionSheet(context),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      // No-Line Tonal Bottom Navigation Bar (#0D0D0F dark / #EFF4FF light — zero 1px border)
      bottomNavigationBar: Container(
        color: navBarColor,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 72,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: List.generate(_navItems.length, (index) {
                  final item = _navItems[index];
                  final isActive = _currentIndex == index;
                  return Expanded(
                    child: _MobileNavTab(
                      item: item,
                      isActive: isActive,
                      isDark: isDark,
                      onTap: () => _navigateTo(index),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showMobileCompanionSheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg =
        isDark ? AppColors.darkSurfaceLow : AppColors.lightSurfaceLowest;
    final tileBg =
        isDark ? AppColors.darkSurfaceContainer : AppColors.lightSurfaceLow;
    final activeTileBg =
        isDark ? AppColors.darkSurfaceHigh : AppColors.lightSurfaceHigh;
    final pillBg =
        isDark ? AppColors.darkSurfaceHighest : AppColors.lightSurfaceHighest;
    final onSurface =
        isDark ? AppColors.darkOnSurface : AppColors.lightOnSurface;
    final onVariant = isDark
        ? AppColors.darkOnSurfaceVariant
        : AppColors.lightOnSurfaceVariant;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: sheetBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: ListenableBuilder(
              listenable: _companionController,
              builder: (context, _) {
                final anyOpen = _companionController.anyOpen;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: pillBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(
                          Icons.picture_in_picture_alt_rounded,
                          size: 20,
                          color: isDark
                              ? AppColors.darkPrimary
                              : AppColors.lightPrimary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Floating Companions',
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontFamilyFallback: _headlineFallback,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: onSurface,
                            ),
                          ),
                        ),
                        if (anyOpen)
                          TextButton(
                            onPressed: _companionController.closeAll,
                            child: Text(
                              'Close All',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: onVariant,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ..._companionItems.map((comp) {
                      final isOpen = _companionController.isOpen(comp.type);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Material(
                          color: isOpen ? activeTileBg : tileBg,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            onTap: () {
                              _companionController.toggle(comp.type);
                              Navigator.pop(sheetContext);
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: pillBg,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      comp.icon,
                                      size: 18,
                                      color: comp.dotColor,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          comp.label,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: onSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          comp.subtitle,
                                          style: TextStyle(
                                            fontSize: 12,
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
                                      color: isOpen
                                          ? AppColors.lightPrimary
                                          : pillBg,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      isOpen ? 'Open' : 'Launch',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color:
                                            isOpen ? Colors.white : onSurface,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _WhiteListLogoMark extends StatelessWidget {
  final double size;
  const _WhiteListLogoMark({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.brand, AppColors.brandSoft],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Icon(
            Icons.check_rounded,
            color: Colors.white,
            size: 20,
          ),
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DesktopNavTile extends StatelessWidget {
  final _NavItem item;
  final bool isActive;
  final bool isDark;
  final VoidCallback onTap;

  const _DesktopNavTile({
    required this.item,
    required this.isActive,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeBg =
        isDark ? AppColors.darkSurfaceHigh : AppColors.lightSurfaceHigh;
    final activeColor =
        isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final inactiveColor = isDark
        ? AppColors.darkOnSurfaceVariant
        : AppColors.lightOnSurfaceVariant;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: isActive ? activeBg : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                item.icon,
                size: 20,
                color: isActive ? activeColor : inactiveColor,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                    color: isActive ? activeColor : inactiveColor,
                  ),
                ),
              ),
              if (isActive)
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.brand,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopCompanionTile extends StatelessWidget {
  final _CompanionItem item;
  final bool isOpen;
  final bool isDark;
  final VoidCallback onTap;

  const _DesktopCompanionTile({
    required this.item,
    required this.isOpen,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final openBg =
        isDark ? AppColors.darkSurfaceHigh : AppColors.lightSurfaceHigh;
    final chipBg =
        isDark ? AppColors.darkSurfaceHighest : AppColors.lightSurfaceHighest;
    final onSurface =
        isDark ? AppColors.darkOnSurface : AppColors.lightOnSurface;
    final onVariant = isDark
        ? AppColors.darkOnSurfaceVariant
        : AppColors.lightOnSurfaceVariant;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: isOpen ? openBg : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(
                item.icon,
                size: 17,
                color: isOpen ? item.dotColor : onVariant,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isOpen ? FontWeight.w600 : FontWeight.w500,
                    color: isOpen ? onSurface : onVariant,
                  ),
                ),
              ),
              if (item.shortcutBadge != null && !isOpen)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: chipBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    item.shortcutBadge!,
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontFamilyFallback: const ['Consolas', 'monospace'],
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: onVariant,
                    ),
                  ),
                )
              else
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: isOpen
                        ? item.dotColor
                        : onVariant.withValues(alpha: 0.35),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileCompanionLauncherPill extends StatelessWidget {
  final int openCount;
  final bool isDark;
  final VoidCallback onTap;

  const _MobileCompanionLauncherPill({
    required this.openCount,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isDark
        ? AppColors.darkSurfaceHigh
        : AppColors.lightSurfaceContainer;
    final badgeBg =
        isDark ? AppColors.darkSurfaceHighest : AppColors.lightPrimary;
    final onSurface =
        isDark ? AppColors.darkOnSurface : AppColors.lightOnSurface;

    return Material(
      color: bg,
      elevation: 6,
      shadowColor: Colors.black.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.picture_in_picture_alt_rounded,
                size: 16,
                color: openCount > 0 ? AppColors.brand : onSurface,
              ),
              const SizedBox(width: 6),
              Text(
                'PiP',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                  color: onSurface,
                ),
              ),
              if (openCount > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: const BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$openCount',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: isDark ? onSurface : Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileNavTab extends StatelessWidget {
  final _NavItem item;
  final bool isActive;
  final bool isDark;
  final VoidCallback onTap;

  const _MobileNavTab({
    required this.item,
    required this.isActive,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor =
        isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final inactiveColor = isDark
        ? AppColors.darkOnSurfaceVariant
        : AppColors.lightOnSurfaceVariant;
    final pillColor =
        isDark ? AppColors.darkSurfaceHigh : AppColors.lightSurfaceHigh;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: isActive ? pillColor : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Icon(
                item.icon,
                size: 22,
                color: isActive ? activeColor : inactiveColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                letterSpacing: 0.3,
                color: isActive ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

class _CompanionItem {
  final CompanionType type;
  final String label;
  final String subtitle;
  final IconData icon;
  final Color dotColor;
  final String? shortcutBadge;

  const _CompanionItem({
    required this.type,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.dotColor,
    this.shortcutBadge,
  });
}
