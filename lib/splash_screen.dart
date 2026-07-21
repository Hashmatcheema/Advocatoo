import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import 'database/app_database.dart';
import 'services/court_sync_service.dart';
import 'services/database_seeder.dart';
import 'services/notification_service.dart';
import 'services/theme_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onComplete});

  final void Function(
    ThemeMode themeMode,
    bool largeText,
    bool remindersEnabled,
  )
  onComplete;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _minDisplayDuration = Duration(milliseconds: 900);
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );
    _fadeController.forward();
    _init();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    final stopwatch = Stopwatch()..start();

    await AppDatabase.init();
    await DatabaseSeeder.seedIfEmpty();
    try {
      await NotificationService.instance.init();
    } catch (_) {}

    final themeMode = await ThemeService.instance.getThemeMode();
    final largeText = await ThemeService.instance.getLargeTextEnabled();
    final remindersEnabled = await ThemeService.instance
        .getNotificationsEnabled();

    try {
      if (remindersEnabled) {
        await NotificationService.instance.requestPermission();
        await NotificationService.instance.scheduleDailyReminders();
      } else {
        await NotificationService.instance.cancelAll();
      }
    } catch (_) {}

    // Refresh court data in the background when the last sync is stale, so
    // "court moved your hearing" alerts arrive without a manual sync. Browser
    // builds skip this (court sites block cross-origin requests).
    if (!kIsWeb) {
      unawaited(CourtSyncService.instance.maybeAutoSync());
    }

    final elapsed = stopwatch.elapsed;
    if (elapsed < _minDisplayDuration) {
      await Future.delayed(_minDisplayDuration - elapsed);
    }

    if (mounted) {
      await _fadeController.reverse();
      if (mounted) {
        widget.onComplete(themeMode, largeText, remindersEnabled);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Scaffold(
        body: Container(
          color: colorScheme.surface,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: Lottie.asset(
                    'assets/lottie/splash.json',
                    fit: BoxFit.contain,
                    repeat: true,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Advocato',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.primary,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Legal Practice Manager',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
