import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/app.dart';
import 'package:techhub_app/core/config/app_config.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/routing/app_router.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/auth/presentation/screens/account_screen.dart';
import 'package:techhub_app/features/auth/presentation/screens/login_screen.dart';
import 'package:techhub_app/features/auth/presentation/screens/register_screen.dart';
import 'package:techhub_app/features/home/presentation/home_screen.dart';

import '../../core/network/auth_interceptor_test.dart';

ResponseBody _json(Object body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: const {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

Future<void> _pumpRouterApp(
  WidgetTester tester, {
  required InMemoryTokenStorage storage,
  required MockHttpClientAdapter adapter,
  String initialLocation = AppRoutes.home,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  tester.view.physicalSize = const Size(412, 892);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        initialLocationProvider.overrideWithValue(initialLocation),
        appConfigProvider.overrideWithValue(
          const AppConfig(
            environment: AppEnvironment.dev,
            apiBaseUrl: 'http://10.0.2.2:8000/api/v1',
          ),
        ),
        tokenStorageProvider.overrideWithValue(storage),
        httpClientAdapterOverrideProvider.overrideWithValue(adapter),
      ],
      child: const TechHubApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Auth & GoRouter integration tests', () {
    testWidgets('guest users access public routes without forced login', (
      WidgetTester tester,
    ) async {
      final storage = InMemoryTokenStorage();
      final adapter = MockHttpClientAdapter((_, _) async => _json({}, 200));

      await _pumpRouterApp(tester, storage: storage, adapter: adapter);

      expect(find.byType(HomeScreen), findsOneWidget);
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      expect(find.text('Guest User'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets(
      'protected route redirects guest to login and restores intended destination after login',
      (WidgetTester tester) async {
        final storage = InMemoryTokenStorage();
        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path == ApiEndpoints.login) {
            return _json({
              'access_token': 'jwt-access',
              'refresh_token': 'opaque-refresh',
              'token_type': 'bearer',
              'expires_in': 1800,
              'user': {
                'id': 'user-1',
                'email': 'arjun@example.com',
                'full_name': 'Arjun Mehta',
                'role': 'user',
                'is_active': true,
                'is_premium': false,
                'last_login_at': null,
                'created_at': '2026-12-18T10:00:00Z',
              },
            }, 200);
          }
          return _json({}, 200);
        });

        await _pumpRouterApp(
          tester,
          storage: storage,
          adapter: adapter,
          initialLocation: AppRoutes.accountDetails,
        );

        // Redirected to LoginScreen because /profile/account is protected.
        expect(find.byType(LoginScreen), findsOneWidget);

        await tester.enterText(
          find.byType(TextFormField).at(0),
          'arjun@example.com',
        );
        await tester.enterText(
          find.byType(TextFormField).at(1),
          'StrongPassword123!',
        );
        final signInButton = find.byType(TechHubPrimaryButton);
        await tester.ensureVisible(signInButton);
        await tester.pumpAndSettle();
        await tester.tap(signInButton);
        await tester.pumpAndSettle();

        // Restored back to intended protected route AccountScreen.
        expect(find.byType(AccountScreen), findsOneWidget);
        expect(find.text('Arjun Mehta'), findsOneWidget);
        expect(find.text('arjun@example.com'), findsOneWidget);

        // Logout returns safely to HomeScreen in guest mode.
        await tester.tap(find.text('Log Out'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Log Out').last);
        await tester.pumpAndSettle();

        expect(find.byType(HomeScreen), findsOneWidget);
        expect(await storage.hasTokens(), isFalse);
      },
    );

    testWidgets(
      'LoginScreen navigates to RegisterScreen and Continue as Guest',
      (WidgetTester tester) async {
        final storage = InMemoryTokenStorage();
        final adapter = MockHttpClientAdapter((_, _) async => _json({}, 200));

        await _pumpRouterApp(
          tester,
          storage: storage,
          adapter: adapter,
          initialLocation: AppRoutes.login,
        );

        expect(find.byType(LoginScreen), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('New to TechHub+? Create Account'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('New to TechHub+? Create Account'));
        await tester.pumpAndSettle();

        expect(find.byType(RegisterScreen), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Continue as Guest'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Continue as Guest'));
        await tester.pumpAndSettle();

        expect(find.byType(HomeScreen), findsOneWidget);
      },
    );
  });
}
