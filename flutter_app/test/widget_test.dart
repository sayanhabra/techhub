import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/app.dart';
import 'package:techhub_app/features/home/presentation/home_screen.dart';
import 'package:techhub_app/features/splash/splash_screen.dart';

import 'core/network/auth_interceptor_test.dart';

MockHttpClientAdapter _emptyCatalogAdapter() {
  return MockHttpClientAdapter(
    (_, _) async => ResponseBody.fromString(
      jsonEncode({
        'categories': <dynamic>[],
        'tools': <dynamic>[],
        'feature_flags': <String, dynamic>{},
        'theme_palette': <String, String>{},
      }),
      200,
      headers: const {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    ),
  );
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    FlutterSecureStorage.setMockInitialValues({});
  });

  testWidgets(
    'TechHubBootstrapApp displays SplashScreen then mounts HomeScreen',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final completer = Completer<SharedPreferences>();

      await tester.pumpWidget(
        TechHubBootstrapApp(
          loader: () => completer.future,
          httpClientAdapter: _emptyCatalogAdapter(),
        ),
      );
      await tester.pump();

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.text('Preparing your toolkit...'), findsOneWidget);

      completer.complete(await SharedPreferences.getInstance());
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
    },
  );

  testWidgets(
    'TechHubBootstrapApp recovers gracefully on initialization error',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      var shouldFail = true;

      await tester.pumpWidget(
        TechHubBootstrapApp(
          loader: () async {
            if (shouldFail) {
              throw Exception('Storage unavailable');
            }
            return SharedPreferences.getInstance();
          },
          httpClientAdapter: _emptyCatalogAdapter(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(BootstrapErrorScreen), findsOneWidget);
      expect(find.text('Could not start TechHub+'), findsOneWidget);

      shouldFail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
    },
  );
}
