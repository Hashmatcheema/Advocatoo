import 'package:advocatoo/app/settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ---------------------------------------------------------------------------
// Fake notifier: injects a preset *initial* state via build(). The production
// mutators (setThemeMode / setLargeText) are intentionally NOT overridden, so
// the tests exercise the real notifier logic — those mutators persist through
// ThemeService, which is backed by the mocked SharedPreferences below.
//
// In Riverpod 3 a Notifier's `state` can only be used once the framework has
// initialised it, so every test drives the notifier through a ProviderContainer
// rather than newing it directly.
// ---------------------------------------------------------------------------

class _FakeSettingsNotifier extends AppSettingsNotifier {
  _FakeSettingsNotifier(this.initial);

  final AppSettings initial;

  @override
  AppSettings build() => initial;
}

void main() {
  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  /// Creates a [ProviderContainer] with the settings provider overridden to a
  /// notifier seeded with [initial]. Riverpod owns the lifecycle, so reading
  /// `state` is valid (unlike instantiating a Notifier by hand).
  ProviderContainer makeContainer([AppSettings initial = const AppSettings()]) {
    final container = ProviderContainer(
      overrides: [
        appSettingsProvider.overrideWith(() => _FakeSettingsNotifier(initial)),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('AppSettings provider — theme mode toggles', () {
    test('default theme mode is system', () {
      const settings = AppSettings();
      expect(settings.themeMode, ThemeMode.system);
    });

    test('setThemeMode(dark) updates state to dark', () async {
      final container = makeContainer();
      final notifier = container.read(appSettingsProvider.notifier);
      await notifier.setThemeMode(ThemeMode.dark);
      expect(container.read(appSettingsProvider).themeMode, ThemeMode.dark);
    });

    test('setThemeMode(light) updates state to light', () async {
      final container = makeContainer(
        const AppSettings(themeMode: ThemeMode.dark),
      );
      final notifier = container.read(appSettingsProvider.notifier);
      await notifier.setThemeMode(ThemeMode.light);
      expect(container.read(appSettingsProvider).themeMode, ThemeMode.light);
    });

    test('setThemeMode(system) resets to system', () async {
      final container = makeContainer(
        const AppSettings(themeMode: ThemeMode.dark),
      );
      final notifier = container.read(appSettingsProvider.notifier);
      await notifier.setThemeMode(ThemeMode.system);
      expect(container.read(appSettingsProvider).themeMode, ThemeMode.system);
    });
  });

  group('AppSettings provider — largeText toggle', () {
    test('default largeText is false', () {
      expect(const AppSettings().largeText, false);
    });

    test('setLargeText(true) updates state', () async {
      final container = makeContainer();
      final notifier = container.read(appSettingsProvider.notifier);
      await notifier.setLargeText(true);
      expect(container.read(appSettingsProvider).largeText, true);
    });

    test('setLargeText(false) from true resets state', () async {
      final container = makeContainer(const AppSettings(largeText: true));
      final notifier = container.read(appSettingsProvider.notifier);
      await notifier.setLargeText(false);
      expect(container.read(appSettingsProvider).largeText, false);
    });
  });

  group('AppSettings widget reflects provider state', () {
    testWidgets('default state shows system theme and largeText false', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appSettingsProvider.overrideWith(
              () => _FakeSettingsNotifier(const AppSettings()),
            ),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              final settings = ref.watch(appSettingsProvider);
              return MaterialApp(
                home: Scaffold(
                  body: Column(
                    children: [
                      Text('themeMode:${settings.themeMode.name}'),
                      Text('largeText:${settings.largeText}'),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pump();

      expect(find.text('themeMode:system'), findsOneWidget);
      expect(find.text('largeText:false'), findsOneWidget);
    });

    testWidgets('dark + largeText=true reflects in widget', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appSettingsProvider.overrideWith(
              () => _FakeSettingsNotifier(
                const AppSettings(themeMode: ThemeMode.dark, largeText: true),
              ),
            ),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              final settings = ref.watch(appSettingsProvider);
              return MaterialApp(
                home: Scaffold(
                  body: Column(
                    children: [
                      Text('themeMode:${settings.themeMode.name}'),
                      Text('largeText:${settings.largeText}'),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pump();

      expect(find.text('themeMode:dark'), findsOneWidget);
      expect(find.text('largeText:true'), findsOneWidget);
    });
  });
}
