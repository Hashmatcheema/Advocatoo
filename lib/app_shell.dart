import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import 'utils/constants.dart';
import 'features/menu/quadrant_menu.dart';
import 'widgets/animated_add_case_fab.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool _menuOpen = false;

  void _onTabTapped(int index) {
    if (index == 3) {
      _openQuadrantMenu();
      return;
    }
    widget.navigationShell.goBranch(index, initialLocation: true);
  }

  void _openQuadrantMenu() {
    setState(() => _menuOpen = true);

    showMenuPanel(
      context: context,
      child: Builder(
        builder: (dialogContext) {
          return MenuPanelContent(
            onClose: () => Navigator.of(dialogContext).pop(),
            onProfile: () => Navigator.of(dialogContext).pop('/profile'),
            onCourtsManager: () => Navigator.of(dialogContext).pop('/courts'),
            onSettings: () => Navigator.of(dialogContext).pop('/settings'),
            onFaqs: () => Navigator.of(dialogContext).pop('/faqs'),
            onAbout: () => Navigator.of(dialogContext).pop('/about'),
            onSendFeedback: () => Navigator.of(dialogContext).pop('/feedback'),
            onCourtSync: () => Navigator.of(dialogContext).pop('/court-sync'),
            appVersion: '1.0.0',
          );
        },
      ),
    ).then((routePath) {
      if (mounted) {
        setState(() {
          _menuOpen = false;
        });
        if (routePath != null && routePath.isNotEmpty) {
          Future.microtask(() {
            if (mounted) context.push(routePath);
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;

    final statusBarStyle = isDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: statusBarStyle.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: colorScheme.surface,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
      child: Scaffold(
        // Content slides beneath the frosted navigation bar (glass effect);
        // scrollables on each tab add MediaQuery bottom padding so nothing
        // ends up permanently hidden.
        extendBody: true,
        body: widget.navigationShell,
        floatingActionButton: widget.navigationShell.currentIndex == 0
            ? AnimatedAddCaseFab(onPressed: () => context.push('/add-case'))
            : null,
        bottomNavigationBar: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.35),
                    width: 0.5,
                  ),
                ),
              ),
              child: NavigationBar(
                selectedIndex: _menuOpen
                    ? 3
                    : widget.navigationShell.currentIndex,
                onDestinationSelected: _onTabTapped,
                labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                destinations: [
                  NavigationDestination(
                    icon: Icon(
                      Icons.home_outlined,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    selectedIcon: _buildAnimatedIcon(
                      context,
                      Icons.home_rounded,
                      colorScheme,
                    ),
                    label: 'Home',
                  ),
                  NavigationDestination(
                    icon: Icon(
                      Icons.calendar_month_outlined,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    selectedIcon: _buildAnimatedIcon(
                      context,
                      Icons.calendar_month_rounded,
                      colorScheme,
                    ),
                    label: 'Hearings',
                  ),
                  NavigationDestination(
                    icon: Icon(
                      Icons.notifications_outlined,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    selectedIcon: _buildAnimatedIcon(
                      context,
                      Icons.notifications_rounded,
                      colorScheme,
                    ),
                    label: 'Activity',
                  ),
                  NavigationDestination(
                    icon: Icon(
                      Icons.menu_rounded,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    selectedIcon: _buildAnimatedIcon(
                      context,
                      Icons.menu_rounded,
                      colorScheme,
                    ),
                    label: 'Menu',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedIcon(
    BuildContext context,
    IconData icon,
    ColorScheme colorScheme,
  ) {
    return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          decoration: BoxDecoration(
            color: colorScheme.secondaryContainer.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
          ),
          child: Icon(icon, color: colorScheme.primary),
        )
        .animate()
        .scale(
          duration: 400.ms,
          curve: Curves.easeOutBack,
          begin: const Offset(0.5, 0.5),
        )
        .fade(duration: 250.ms);
  }
}
