import 'dart:async';

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app/router/app_router.dart';
import 'app/settings/app_settings.dart';
import 'app/theme/advocato_theme.dart';
import 'utils/constants.dart';

void main() {
  runZonedGuarded(
    () {
      WidgetsFlutterBinding.ensureInitialized();
      usePathUrlStrategy();

      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        debugPrint('[FlutterError] ${details.exceptionAsString()}');
      };

      runApp(const ProviderScope(child: AdvocatoApp()));
    },
    (error, stack) {
      debugPrint('[ZoneError] $error\n$stack');
    },
  );
}

class AdvocatoApp extends ConsumerStatefulWidget {
  const AdvocatoApp({super.key});

  @override
  ConsumerState<AdvocatoApp> createState() => _AdvocatoAppState();
}

class _AdvocatoAppState extends ConsumerState<AdvocatoApp> {
  late final ThemeData _lightTheme = buildAdvocatoLightTheme();
  late final ThemeData _darkTheme = buildAdvocatoDarkTheme();

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final router = ref.watch(routerProvider);

    return DynamicColorBuilder(
      builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
        // Material You is opt-in: only adopt wallpaper colours when the user
        // has explicitly enabled it. Otherwise the Advocato navy/gold brand is
        // preserved. Even when enabled, the gold FAB / component theming carries
        // the legal identity so the UI never looks fully random.
        final useDynamic = settings.useDynamicColor;
        final light = (useDynamic && lightDynamic != null)
            ? _lightTheme.copyWith(colorScheme: lightDynamic.harmonized())
            : _lightTheme;
        final dark = (useDynamic && darkDynamic != null)
            ? _darkTheme.copyWith(colorScheme: darkDynamic.harmonized())
            : _darkTheme;

        return MaterialApp.router(
          title: 'Advocato',
          theme: light,
          darkTheme: dark,
          themeMode: settings.themeMode,
          routerConfig: router,
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: settings.largeText
                    ? TextScaler.linear(AppConstants.largeTextScaleFactor)
                    : null,
              ),
              child: child!,
            );
          },
        );
      },
    );
  }
}
