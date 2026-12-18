import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/core/config/app_config.dart';
import 'package:techhub_app/core/localization/locale_controller.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/routing/app_router.dart';
import 'package:techhub_app/core/theme/app_theme.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/auth/presentation/screens/login_screen.dart';
import 'package:techhub_app/features/auth/presentation/screens/register_screen.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

import '../../core/network/auth_interceptor_test.dart';

Future<void> _pumpAuthScreen(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  MockHttpClientAdapter? adapter,
}) async {
  SharedPreferences.setMockInitialValues({
    LocaleController.storageKey: locale.languageCode,
  });
  final prefs = await SharedPreferences.getInstance();

  tester.view.physicalSize = const Size(412, 892);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appConfigProvider.overrideWithValue(
          const AppConfig(
            environment: AppEnvironment.dev,
            apiBaseUrl: 'http://10.0.2.2:8000/api/v1',
          ),
        ),
        tokenStorageProvider.overrideWithValue(InMemoryTokenStorage()),
        httpClientAdapterOverrideProvider.overrideWithValue(
          adapter ??
              MockHttpClientAdapter(
                (_, _) async => ResponseBody.fromString(jsonEncode({}), 200),
              ),
        ),
      ],
      child: MaterialApp(
        themeMode: themeMode,
        theme: AppTheme.light(locale),
        darkTheme: AppTheme.dark(locale),
        locale: locale,
        supportedLocales: LocaleController.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('LoginScreen & RegisterScreen widget tests', () {
    testWidgets('LoginScreen validates empty and invalid inputs', (
      WidgetTester tester,
    ) async {
      await _pumpAuthScreen(tester, const LoginScreen());

      final submitButton = find.byType(TechHubPrimaryButton);
      await tester.ensureVisible(submitButton);
      await tester.pumpAndSettle();
      await tester.tap(submitButton);
      await tester.pump();

      expect(find.text('Please enter your email address.'), findsOneWidget);
      expect(find.text('Please enter your password.'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, 'not-an-email');
      await tester.ensureVisible(submitButton);
      await tester.pumpAndSettle();
      await tester.tap(submitButton);
      await tester.pump();

      expect(find.text('Please enter a valid email address.'), findsOneWidget);
    });

    testWidgets(
      'LoginScreen toggles password visibility and shows loading state',
      (WidgetTester tester) async {
        final completer = Completer<ResponseBody>();
        final adapter = MockHttpClientAdapter((_, _) => completer.future);

        await _pumpAuthScreen(tester, const LoginScreen(), adapter: adapter);

        expect(
          tester
              .widget<EditableText>(find.byType(EditableText).at(1))
              .obscureText,
          isTrue,
        );

        await tester.tap(find.byIcon(Icons.visibility_outlined));
        await tester.pump();
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText).at(1))
              .obscureText,
          isFalse,
        );

        await tester.enterText(
          find.byType(TextFormField).at(0),
          'arjun@example.com',
        );
        await tester.enterText(
          find.byType(TextFormField).at(1),
          'StrongPassword123!',
        );
        final submitButton = find.byType(TechHubPrimaryButton);
        await tester.ensureVisible(submitButton);
        await tester.pumpAndSettle();
        await tester.tap(submitButton);
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        completer.complete(
          ResponseBody.fromString(
            jsonEncode({
              'error': {
                'code': 'UNAUTHORIZED',
                'message': 'Invalid email or password',
                'details': null,
              },
            }),
            401,
            headers: const {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Invalid email or password.'), findsOneWidget);
      },
    );

    testWidgets(
      'RegisterScreen validates name, email, password, confirm, and terms',
      (WidgetTester tester) async {
        await _pumpAuthScreen(tester, const RegisterScreen());

        final registerButton = find.byType(TechHubPrimaryButton);
        await tester.ensureVisible(registerButton);
        await tester.pumpAndSettle();
        await tester.tap(registerButton);
        await tester.pump();

        expect(find.text('Please enter your full name.'), findsOneWidget);
        expect(find.text('Please enter your email address.'), findsOneWidget);
        expect(find.text('Please enter your password.'), findsWidgets);
        expect(
          find.text('Please accept the Terms & Conditions and Privacy Policy.'),
          findsOneWidget,
        );

        await tester.enterText(find.byType(TextFormField).at(0), 'Arjun Mehta');
        await tester.enterText(
          find.byType(TextFormField).at(1),
          'arjun@example.com',
        );
        await tester.enterText(find.byType(TextFormField).at(2), 'short');
        await tester.enterText(find.byType(TextFormField).at(3), 'different');

        await tester.ensureVisible(registerButton);
        await tester.pumpAndSettle();
        await tester.tap(registerButton);
        await tester.pump();

        expect(
          find.text('Password must be at least 8 characters.'),
          findsOneWidget,
        );
        expect(find.text('Passwords do not match.'), findsOneWidget);
      },
    );

    testWidgets(
      'Renders Bengali, Hindi, Light, and Dark themes on LoginScreen',
      (WidgetTester tester) async {
        await _pumpAuthScreen(
          tester,
          const LoginScreen(),
          locale: const Locale('bn'),
          themeMode: ThemeMode.dark,
        );

        expect(find.text('TechHub+-এ সাইন ইন করুন'), findsOneWidget);
        expect(find.text('গেস্ট হিসেবে চালিয়ে যান'), findsOneWidget);
        expect(
          Theme.of(tester.element(find.byType(Scaffold))).brightness,
          Brightness.dark,
        );

        await _pumpAuthScreen(
          tester,
          const LoginScreen(),
          locale: const Locale('hi'),
          themeMode: ThemeMode.light,
        );

        expect(find.text('TechHub+ में साइन इन करें'), findsOneWidget);
        expect(find.text('अतिथि के रूप में जारी रखें'), findsOneWidget);
        expect(
          Theme.of(tester.element(find.byType(Scaffold))).brightness,
          Brightness.light,
        );
      },
    );

    testWidgets('sanitizeRedirectTarget prevents unsafe external redirects', (
      WidgetTester tester,
    ) async {
      expect(sanitizeRedirectTarget('/profile/account'), '/profile/account');
      expect(sanitizeRedirectTarget('/tools/merge-pdf'), '/tools/merge-pdf');
      expect(sanitizeRedirectTarget('https://evil.example'), isNull);
      expect(sanitizeRedirectTarget('//evil.example'), isNull);
      expect(sanitizeRedirectTarget('/login'), isNull);
      expect(sanitizeRedirectTarget('/register'), isNull);
    });
  });
}
