import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/core/localization/locale_controller.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/theme/theme_controller.dart';

Future<ProviderContainer> _createContainer(
  Map<String, Object> initialPrefs,
) async {
  SharedPreferences.setMockInitialValues(initialPrefs);
  final prefs = await SharedPreferences.getInstance();
  return ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
}

void main() {
  group('ThemeController', () {
    test('defaults to ThemeMode.system when no preference is saved', () async {
      final container = await _createContainer({});
      addTearDown(container.dispose);

      expect(container.read(themeControllerProvider), ThemeMode.system);
    });

    test('restores saved ThemeMode values across restarts', () async {
      final containerLight = await _createContainer({
        ThemeController.storageKey: ThemeMode.light.name,
      });
      expect(containerLight.read(themeControllerProvider), ThemeMode.light);
      containerLight.dispose();

      final containerDark = await _createContainer({
        ThemeController.storageKey: ThemeMode.dark.name,
      });
      expect(containerDark.read(themeControllerProvider), ThemeMode.dark);
      containerDark.dispose();
    });

    test(
      'falls back to ThemeMode.system for unrecognized stored values',
      () async {
        final container = await _createContainer({
          ThemeController.storageKey: 'unknown_theme_value',
        });
        addTearDown(container.dispose);

        expect(container.read(themeControllerProvider), ThemeMode.system);
      },
    );

    test('persists updated theme mode to SharedPreferences', () async {
      final container1 = await _createContainer({});
      await container1
          .read(themeControllerProvider.notifier)
          .setThemeMode(ThemeMode.dark);
      expect(container1.read(themeControllerProvider), ThemeMode.dark);

      final prefs = container1.read(sharedPreferencesProvider);
      expect(prefs.getString(ThemeController.storageKey), 'dark');
      container1.dispose();

      // Simulate cold app restart using the same SharedPreferences instance.
      final container2 = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container2.dispose);
      expect(container2.read(themeControllerProvider), ThemeMode.dark);
    });
  });

  group('LocaleController', () {
    test('defaults to English locale when no preference is saved', () async {
      final container = await _createContainer({});
      addTearDown(container.dispose);

      expect(container.read(localeControllerProvider), const Locale('en'));
      expect(LocaleController.supportedLocales, [
        const Locale('en'),
        const Locale('bn'),
        const Locale('hi'),
      ]);
    });

    test(
      'restores saved Bengali and Hindi locales and falls back on invalid values',
      () async {
        final containerBn = await _createContainer({
          LocaleController.storageKey: 'bn',
        });
        expect(containerBn.read(localeControllerProvider), const Locale('bn'));
        containerBn.dispose();

        final containerHi = await _createContainer({
          LocaleController.storageKey: 'hi',
        });
        expect(containerHi.read(localeControllerProvider), const Locale('hi'));
        containerHi.dispose();

        final containerInvalid = await _createContainer({
          LocaleController.storageKey: 'invalid_code',
        });
        expect(
          containerInvalid.read(localeControllerProvider),
          const Locale('en'),
        );
        containerInvalid.dispose();
      },
    );

    test(
      'persists supported locale changes including Hindi and ignores unsupported locales',
      () async {
        final container1 = await _createContainer({});
        await container1
            .read(localeControllerProvider.notifier)
            .setLocale(const Locale('bn'));
        expect(container1.read(localeControllerProvider), const Locale('bn'));

        await container1
            .read(localeControllerProvider.notifier)
            .setLocale(const Locale('hi'));
        expect(container1.read(localeControllerProvider), const Locale('hi'));

        await container1
            .read(localeControllerProvider.notifier)
            .setLocale(const Locale('fr'));
        expect(container1.read(localeControllerProvider), const Locale('hi'));

        final prefs = container1.read(sharedPreferencesProvider);
        expect(prefs.getString(LocaleController.storageKey), 'hi');
        container1.dispose();

        final container2 = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container2.dispose);
        expect(container2.read(localeControllerProvider), const Locale('hi'));
      },
    );
  });
}
