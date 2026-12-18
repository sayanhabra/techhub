import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/app.dart';
import 'package:techhub_app/core/localization/locale_controller.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/theme/app_theme.dart';
import 'package:techhub_app/core/theme/theme_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

Set<String> _translationKeys(String relativePath) {
  final raw = File(relativePath).readAsStringSync();
  final decoded = jsonDecode(raw) as Map<String, dynamic>;
  return decoded.keys.where((k) => !k.startsWith('@')).toSet();
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('AppLocalizations generates en, bn, and hi with 100% key parity',
      () async {
    expect(
      AppLocalizations.supportedLocales,
      containsAll([
        const Locale('en'),
        const Locale('bn'),
        const Locale('hi'),
      ]),
    );

    final enKeys = _translationKeys('lib/l10n/app_en.arb');
    final bnKeys = _translationKeys('lib/l10n/app_bn.arb');
    final hiKeys = _translationKeys('lib/l10n/app_hi.arb');

    expect(bnKeys, equals(enKeys));
    expect(hiKeys, equals(enKeys));

    final hiJson = jsonDecode(File('lib/l10n/app_hi.arb').readAsStringSync())
        as Map<String, dynamic>;
    for (final key in enKeys) {
      expect((hiJson[key] as String).trim(), isNotEmpty);
    }

    final en = await AppLocalizations.delegate.load(const Locale('en'));
    final bn = await AppLocalizations.delegate.load(const Locale('bn'));
    final hi = await AppLocalizations.delegate.load(const Locale('hi'));

    expect(en.appName, 'TechHub+');
    expect(en.home, 'Home');
    expect(en.save, 'Save');

    expect(bn.appName, 'TechHub+');
    expect(bn.home, 'হোম');
    expect(bn.save, 'সংরক্ষণ');

    expect(hi.appName, 'TechHub+');
    expect(hi.home, 'होम');
    expect(hi.save, 'सहेजें');
    expect(hi.hindi, 'हिन्दी');
  });

  test('AppTheme selects Inter, Noto Sans Bengali, and Noto Sans Devanagari',
      () {
    final enTheme = AppTheme.light(const Locale('en'));
    final bnTheme = AppTheme.light(const Locale('bn'));
    final hiTheme = AppTheme.light(const Locale('hi'));

    expect(enTheme.textTheme.bodyLarge?.fontFamily, contains('Inter'));
    expect(bnTheme.textTheme.bodyLarge?.fontFamily, contains('NotoSansBengali'));
    expect(
      hiTheme.textTheme.headlineSmall?.fontFamily,
      contains('NotoSansDevanagari'),
    );
    expect(
      hiTheme.textTheme.bodyLarge?.fontFamily,
      contains('NotoSansDevanagari'),
    );
    expect(
      hiTheme.textTheme.labelLarge?.fontFamily,
      contains('NotoSansDevanagari'),
    );
  });

  testWidgets('TechHubApp switches en, bn, hi localization and theme dynamically',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const TechHubApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Your Private Mobile Toolbox'), findsOneWidget);

    final element = tester.element(find.byType(Scaffold).first);
    final container = ProviderScope.containerOf(element);

    await container
        .read(localeControllerProvider.notifier)
        .setLocale(const Locale('bn'));
    await tester.pumpAndSettle();

    expect(find.text('স্বাগতম'), findsOneWidget);
    expect(find.text('আপনার ব্যক্তিগত মোবাইল টুলবক্স'), findsOneWidget);

    await container
        .read(localeControllerProvider.notifier)
        .setLocale(const Locale('hi'));
    await tester.pumpAndSettle();

    expect(find.text('वापसी पर स्वागत है'), findsOneWidget);
    expect(find.text('आपका निजी मोबाइल टूलबॉक्स'), findsOneWidget);

    await container
        .read(themeControllerProvider.notifier)
        .setThemeMode(ThemeMode.dark);
    await tester.pumpAndSettle();

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
      Brightness.dark,
    );
  });
}
