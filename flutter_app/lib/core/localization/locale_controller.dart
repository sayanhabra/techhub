import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';

part 'locale_controller.g.dart';

/// Manages and persists the application's active [Locale] (English, Bengali, or Hindi).
@Riverpod(keepAlive: true)
class LocaleController extends _$LocaleController {
  static const String storageKey = 'techhub_locale_code';
  static const Locale defaultLocale = Locale('en');
  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('bn'),
    Locale('hi'),
  ];

  @override
  Locale build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return _resolveOrDefault(prefs.getString(storageKey));
  }

  Future<void> setLocale(Locale locale) async {
    final isSupported = _isSupportedCode(locale.languageCode);
    if (!isSupported) return;

    final normalized = Locale(locale.languageCode);
    if (state == normalized) return;
    state = normalized;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(storageKey, normalized.languageCode);
  }

  static bool _isSupportedCode(String? code) {
    if (code == null) return false;
    return supportedLocales.any((supported) => supported.languageCode == code);
  }

  static Locale _resolveOrDefault(String? code) {
    if (_isSupportedCode(code)) {
      return Locale(code!);
    }
    return defaultLocale;
  }
}
